#import "LSLabs.h"
#import "LSEnvironment.h"

typedef NS_ENUM(int, LSShadowType) { Directional, PointLight, Cascaded };
@interface LSShadowRenderer : NSObject
@end
@implementation LSShadowRenderer {
    LSShadowType _type;
    GLuint _depth, _lit, _map[2], _fbo;
    LSMesh _box, _floor;
}

- (instancetype)initWithView:(LSLabView *)view type:(LSShadowType)type {
    if ((self = [super init])) {
        _type = type;
        glEnable(GL_DEPTH_TEST);
        _depth = [view shader:@"Solid" fragment:@"Depth"];
        _lit = [view shader:@"Solid" fragment:@"Shadow"];
        _box = LSBoxMesh();
        _floor = LSFloorMesh();
        glGenFramebuffers(1, &_fbo);
        glBindFramebuffer(GL_FRAMEBUFFER, _fbo);
        GLenum none = GL_NONE;
        glDrawBuffers(1, &none);
        glReadBuffer(GL_NONE);
        GLenum target = type == PointLight ? GL_TEXTURE_CUBE_MAP : GL_TEXTURE_2D;
        int count = type == Cascaded ? 2 : 1;
        glGenTextures(count, _map);
        for (int i = 0; i < count; i++) {
            glBindTexture(target, _map[i]);
            glTexStorage2D(target, 1, GL_DEPTH_COMPONENT24, 512, 512);
            LSTextureParameters(target, GL_NEAREST);
        }
    }
    return self;
}

- (void)scene:(GLuint)p {
    LSDraw(_floor, p, GLKMatrix4Identity, V(.71, .76, .82));
    LSDraw(_box, p, LSTransform(V(0, .85, 0), V(.62, .85, .62), .38), V(.17, .65, .76));
    LSDraw(_box, p, LSTransform(V(-1.35, .39, .95), V(.39, .39, .39), -.25), V(.98, .51, .22));
    LSDraw(_box, p, LSTransform(V(1.4, .53, -1.2), V(.46, .53, .46), .6), V(.99, .75, .27));
    if (_type == Cascaded)
        for (int i = -2; i <= 2; i++) {
            LSDraw(_box, p, LSTransform(V(1.25 * i, .62, -3.3), V(.32, .62, .32), 0), V(.9, .5, .33));
        }
}

- (void)draw:(LSLabView *)view time:(float)t {
    GLKVector3 light = V(-2.3 * cosf(t), 3, -2.3 * sinf(t));
    GLKMatrix4 lightVP[2];
    int passes = _type == PointLight ? 6 : _type == Cascaded ? 2 : 1;
    glBindFramebuffer(GL_FRAMEBUFFER, _fbo);
    glViewport(0, 0, 512, 512);
    glUseProgram(_depth);
    vector(_depth, "light", light);
    scalar(_depth, "radial", _type == PointLight);
    for (int i = 0; i < passes; i++) {
        GLKMatrix4 vp;
        if (_type == PointLight) {
            GLKVector3 center = GLKVector3Add(light, LSDirection(i, 0, 0));
            GLKVector3 up = i == 2 ? V(0, 0, 1) : i == 3 ? V(0, 0, -1) : V(0, -1, 0);
            GLKMatrix4 look = GLKMatrix4MakeLookAt(light.x, light.y, light.z, center.x, center.y, center.z,
                                                   up.x, up.y, up.z);
            vp = GLKMatrix4Multiply(GLKMatrix4MakePerspective(M_PI_2, 1, .05, 16), look);
            glFramebufferTexture2D(GL_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, GL_TEXTURE_CUBE_MAP_POSITIVE_X + i,
                                   _map[0], 0);
        } else {
            float radius = i ? 9 : 4.7;
            GLKMatrix4 look = GLKMatrix4MakeLookAt(light.x * 3, light.y * 3, light.z * 3, 0, 0, 0, 0, 1, 0);
            vp = GLKMatrix4Multiply(GLKMatrix4MakeOrtho(-radius, radius, -radius, radius, .1, 24), look);
            lightVP[i] = vp;
            glFramebufferTexture2D(GL_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, GL_TEXTURE_2D, _map[i], 0);
        }
        if (![view checkTarget])
            return;
        glClear(GL_DEPTH_BUFFER_BIT);
        matrix(_depth, "vp", vp);
        [self scene:_depth];
    }
    [view bindDrawable];
    LSBackground(.05, .11, .18);
    glUseProgram(_lit);
    GLKVector3 eye = _type == Cascaded ? V(.8, 3.4, 5.6) : V(2.4, 3.8, 5.4);
    GLKVector3 aim = V(0, .55, 0);
    matrix(_lit, "vp", LSCamera(eye, aim));
    vector(_lit, "eye", eye);
    vector(_lit, "forward", GLKVector3Normalize(GLKVector3Subtract(aim, eye)));
    vector(_lit, "light", light);
    scalar(_lit, "mode", _type);
    if (_type != PointLight)
        matrix(_lit, "nearVP", lightVP[0]);
    if (_type == Cascaded)
        matrix(_lit, "farVP", lightVP[1]);
    LSBind(_lit, "nearMap", 0, GL_TEXTURE_2D, _type == PointLight ? 0 : _map[0]);
    LSBind(_lit, "farMap", 1, GL_TEXTURE_2D, _map[1]);
    LSBind(_lit, "radialMap", 2, GL_TEXTURE_CUBE_MAP, _type == PointLight ? _map[0] : 0);
    [self scene:_lit];
}

@end
@implementation LSShadowView {
    LSShadowRenderer *_shadows;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    _shadows = [[LSShadowRenderer alloc] initWithView:self type:Directional];
}

- (void)drawAtTime:(NSTimeInterval)t {
    [_shadows draw:self time:t];
}

@end
@implementation LSPointShadowView {
    LSShadowRenderer *_shadows;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    _shadows = [[LSShadowRenderer alloc] initWithView:self type:PointLight];
}

- (void)drawAtTime:(NSTimeInterval)t {
    [_shadows draw:self time:t];
}

@end
@implementation LSCascadeView {
    LSShadowRenderer *_shadows;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    _shadows = [[LSShadowRenderer alloc] initWithView:self type:Cascaded];
}

- (void)drawAtTime:(NSTimeInterval)t {
    [_shadows draw:self time:t];
}

@end
