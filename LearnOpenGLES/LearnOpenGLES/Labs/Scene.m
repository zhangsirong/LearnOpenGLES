#import "LSLabs.h"
#import "LSFrustum.h"

static LSMesh sphereMesh(void) {
    LSVertex vertices[17 * 33];
    GLuint indices[16 * 32 * 6];
    int count = 0;
    for (int j = 0; j <= 16; j++)
        for (int i = 0; i <= 32; i++) {
            float lat = (j - 8) * M_PI / 16, lon = i * M_PI / 16;
            int n = j * 33 + i;
            GLKVector3 point = V(cosf(lat) * cosf(lon), sinf(lat), cosf(lat) * sinf(lon));
            float band = .89 + .11 * sinf(lat * 14 + cosf(lon * 4));
            vertices[n] = (LSVertex){point, point, V(band, band, band)};
            if (i < 32 && j < 16) {
                GLuint cell[] = {n, n + 33, n + 1, n + 1, n + 33, n + 34};
                memcpy(indices + count, cell, sizeof(cell));
                count += 6;
            }
        }
    return LSUpload(vertices, 17 * 33, indices, count);
}

typedef struct LSBody {
    float distance, radius, rate, phase;
    GLKVector3 tint;
    int count;
    struct LSBody *children;
} LSBody;

static void visit(const LSBody *body, GLKMatrix4 parent, float t, GLuint p, LSMesh sphere) {
    GLKMatrix4 orbit = GLKMatrix4RotateY(parent, body->rate * t + body->phase);
    GLKMatrix4 origin = GLKMatrix4Translate(orbit, body->distance, 0, 0);
    GLKMatrix4 spin = GLKMatrix4RotateY(origin, t * 1.6);
    float r = body->radius;
    scalar(p, "flatMix", body->distance == 0 ? .86 : .26);
    LSDraw(sphere, p, GLKMatrix4Scale(spin, r, r, r), body->tint);
    for (int i = 0; i < body->count; i++)
        visit(&body->children[i], origin, t, p, sphere);
}

@implementation LSGraphView {
    GLuint _p;
    LSMesh _sphere;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    glEnable(GL_DEPTH_TEST);
    _p = [self shader:@"Solid" fragment:@"Solid"];
    _sphere = sphereMesh();
}

- (void)drawAtTime:(NSTimeInterval)t {
    LSBackground(.028, .059, .13);
    glUseProgram(_p);
    matrix(_p, "vp", LSCamera(V(0, 6, 4), V(0, 0, 0)));
    LSBody moon = {.63, .14, 2.4, .5, V(.82, .92, 1), 0, NULL};
    LSBody planets[] = {{1.85, .37, .6, -.67, V(.17, .79, 1), 1, &moon},
                        {2.24, .42, .43, 2.4, V(1, .39, .19), 0, NULL},
                        {1.21, .2, -1.1, 1.94, V(.29, .89, .63), 0, NULL}};
    LSBody sun = {0, .7, 0, 0, V(1, .73, .21), 3, planets};
    visit(&sun, GLKMatrix4Identity, t, _p, _sphere);
}

@end

// 裁剪条件 -w ≤ x,y,z ≤ w。行 3 ± 行 i 给出六个面，距离比较前计入法线长度。
BOOL LSSphereVisible(GLKMatrix4 vp, GLKVector3 center, float radius) {
    GLKVector4 w = GLKMatrix4GetRow(vp, 3);
    for (int i = 0; i < 3; i++)
        for (int sign = -1; sign <= 1; sign += 2) {
            GLKVector4 plane = GLKVector4Add(w, GLKVector4MultiplyScalar(GLKMatrix4GetRow(vp, i), sign));
            GLKVector3 n = V(plane.x, plane.y, plane.z);
            if (GLKVector3DotProduct(n, center) + plane.w < -radius * GLKVector3Length(n))
                return NO;
        }
    return YES;
}

@implementation LSFrustumView {
    GLuint _p, _map;
    LSMesh _box;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    glEnable(GL_DEPTH_TEST);
    _p = [self shader:@"Solid" fragment:@"Solid"];
    _map = [self screenShader:@"Frustum"];
    _box = LSBoxMesh();
}

- (void)drawAtTime:(NSTimeInterval)t {
    LSBackground(.046, .085, .15);
    GLint vp[4];
    glGetIntegerv(GL_VIEWPORT, vp);
    float x = 1.55 * sinf(t);
    GLKMatrix4 projection = GLKMatrix4MakePerspective(M_PI / 3, .5, 1, 9);
    GLKMatrix4 camera = GLKMatrix4MakeLookAt(x, 1.15, 5, x, 1.15, 0, 0, 1, 0);
    GLKMatrix4 clip = GLKMatrix4Multiply(projection, camera);
    GLKMatrix4 map = GLKMatrix4Multiply(GLKMatrix4MakeOrtho(-3, 3, -6, 6, .1, 25),
                                        GLKMatrix4MakeLookAt(0, 12, 0, 0, 0, 0, 0, 0, -1));
    for (int side = 0; side < 2; side++) {
        glViewport(vp[0] + side * vp[2] / 2, vp[1], vp[2] / 2, vp[3]);
        if (side == 0) {
            glDisable(GL_DEPTH_TEST);
            glUseProgram(_map);
            scalar(_map, "eyeX", x);
            LSQuad();
            glEnable(GL_DEPTH_TEST);
        }
        glUseProgram(_p);
        matrix(_p, "vp", side ? clip : map);
        scalar(_p, "flatMix", side ? 0 : .8);
        for (int i = -3; i <= 3; i++)
            for (int j = -5; j <= 5; j++) {
                float h = .28 + .13 * cosf(i * 4 + j);
                GLKVector3 center = V(.8 * i, h, .94 * j), size = V(.14, h, .14);
                BOOL visible = LSSphereVisible(clip, center, GLKVector3Length(size));
                if (side && !visible)
                    continue;
                GLKVector3 tint =
                    visible ? ((i + j) % 2 ? V(.09, .79, .88) : V(1, .63, .24)) : V(.2, .3, .45);
                LSDraw(_box, _p, LSTransform(center, size, .2), tint);
            }
    }
    [self bindDrawable];
}

@end
