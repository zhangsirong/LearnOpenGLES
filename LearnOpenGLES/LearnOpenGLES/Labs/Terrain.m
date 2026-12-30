#import "LSLabs.h"

enum { LSMapSize = 65 };

typedef struct {
    float height[LSMapSize][LSMapSize];
} LSField;

static LSField field(void) {
    LSField map = {0};
    for (int j = 0; j < LSMapSize; j++)
        for (int i = 0; i < LSMapSize; i++) {
            float x = (i - 32) * .08, z = (j - 32) * .08;
            float ridge = expf(-.86f * (x * x + z * z));
            float side = expf(-1.8f * ((x - 1.25) * (x - 1.25) + (z + .38) * (z + .38)));
            float waves = .24 * cosf(5 * x + 2 * z) + .21 * sinf(4 * z - 3 * x) + .064 * cosf(13 * x + 6 * z);
            map.height[j][i] = fmaxf(0, (1.76 + waves) * ridge + 1.03 * side - .12);
        }
    return map;
}

static LSVertex sampleVertex(const LSField *map, int i, int j) {
    float h = map->height[j][i];
    float dx = map->height[j][MAX(i - 1, 0)] - map->height[j][MIN(i + 1, 64)];
    float dz = map->height[MAX(j - 1, 0)][i] - map->height[MIN(j + 1, 64)][i];
    GLKVector3 tint = h == 0     ? V(.09, .45, .66)
                      : h < .09  ? V(.93, .77, .47)
                      : h < .87  ? V(.24, .73, .47)
                      : h < 1.48 ? V(.57, .49, .39)
                                 : V(.97, .98, 1);
    return (LSVertex){V((i - 32) * .08, h, (j - 32) * .08), GLKVector3Normalize(V(dx, .16, dz)), tint};
}

static LSMesh regularMesh(void) {
    LSField map = field();
    LSVertex *v = malloc(sizeof(*v) * LSMapSize * LSMapSize);
    GLuint *idx = malloc(sizeof(*idx) * 64 * 64 * 6);
    int count = 0;
    for (int j = 0; j < LSMapSize; j++)
        for (int i = 0; i < LSMapSize; i++) {
            GLuint n = j * LSMapSize + i;
            v[n] = sampleVertex(&map, i, j);
            if (i == 64 || j == 64)
                continue;
            GLuint cell[] = {n, n + LSMapSize, n + 1, n + 1, n + LSMapSize, n + LSMapSize + 1};
            memcpy(idx + count, cell, sizeof(cell));
            count += 6;
        }
    LSMesh mesh = LSUpload(v, LSMapSize * LSMapSize, idx, count);
    free(idx);
    free(v);
    return mesh;
}

// 相邻小块在公共边使用同一套端点高度判据，避免多出悬空顶点。
// 片元着色器用每个三角形的重心坐标标出边缘。
static LSMesh adaptiveMesh(void) {
    LSField map = field();
    NSMutableData *vertices = [NSMutableData data], *indices = [NSMutableData data];
    const int dx[] = {0, 0, 4, 4, 0}, dz[] = {0, 4, 4, 0, 0};
    for (int j = 0; j < 64; j += 4)
        for (int i = 0; i < 64; i += 4) {
            LSVertex center = sampleVertex(&map, i + 2, j + 2);
            for (int k = 0; k < 4; k++) {
                int x = i + dx[k], z = j + dz[k], x2 = i + dx[k + 1], z2 = j + dz[k + 1];
                float change = fabsf(map.height[z][x] - map.height[z2][x2]);
                int segments = change > .26 ? 4 : change > .045 ? 2 : 1;
                for (int s = 0; s < segments; s++) {
                    LSVertex triangle[3] = {center};
                    for (int a = 0; a < 2; a++)
                        triangle[a + 1] = sampleVertex(&map, x + (x2 - x) * (s + a) / segments,
                                                       z + (z2 - z) * (s + a) / segments);
                    GLuint n = (GLuint)(vertices.length / sizeof(LSVertex));
                    GLuint order[] = {n, n + 1, n + 2};
                    [indices appendBytes:order length:sizeof(order)];
                    [vertices appendBytes:triangle length:sizeof(triangle)];
                }
            }
        }
    return LSUpload(vertices.bytes, vertices.length / sizeof(LSVertex), indices.bytes,
                    indices.length / sizeof(GLuint));
}

static void terrain(GLuint p, LSMesh mesh, float angle, BOOL wire) {
    LSBackground(.046, .084, .16);
    glUseProgram(p);
    matrix(p, "vp", LSCamera(V(2.1, 4.4, 6.7), V(0, .42, 0)));
    scalar(p, "wire", wire);
    LSDraw(mesh, p, GLKMatrix4MakeYRotation(angle), V(1, 1, 1));
}

@implementation LSHeightView {
    GLuint _p;
    LSMesh _surface;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    glEnable(GL_DEPTH_TEST);
    _p = [self shader:@"Terrain" fragment:@"Terrain"];
    _surface = regularMesh();
}

- (void)drawAtTime:(NSTimeInterval)t {
    terrain(_p, _surface, t * .23, NO);
}

@end
@implementation LSTessView {
    GLuint _p;
    LSMesh _surface;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    glEnable(GL_DEPTH_TEST);
    _p = [self shader:@"Terrain" fragment:@"Terrain"];
    _surface = adaptiveMesh();
}

- (void)drawAtTime:(NSTimeInterval)t {
    terrain(_p, _surface, t * .23, YES);
}

@end
