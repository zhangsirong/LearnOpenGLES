#import "LSLabs.h"

@interface LSGeometryPass : NSObject
@end
@implementation LSGeometryPass {
    LSTarget _gbuffer;
    LSMesh _box, _floor;
    GLuint _geometry, _light;
}

- (instancetype)initWithView:(LSLabView *)view occlusion:(BOOL)ao {
    if ((self = [super init])) {
        _gbuffer = [view target:320 colors:3 format:GL_RGBA16F depth:YES];
        _box = LSBoxMesh();
        _floor = LSFloorMesh();
        _geometry = [view shader:@"Solid" fragment:@"GBuffer"];
        _light = [view screenShader:ao ? @"Occlusion" : @"Deferred"];
    }
    return self;
}

- (void)draw:(LSLabView *)view time:(float)t {
    GLKMatrix4 projection = GLKMatrix4MakePerspective(M_PI_4, 1, .1, 40);
    GLKMatrix4 camera = GLKMatrix4MakeLookAt(3, 4, 6, 0, .45, 0, 0, 1, 0);
    LSUseTarget(_gbuffer);
    glEnable(GL_DEPTH_TEST);
    LSBackground(0, 0, 0);
    glUseProgram(_geometry);
    matrix(_geometry, "vp", GLKMatrix4Multiply(projection, camera));
    matrix(_geometry, "view", camera);
    LSDraw(_floor, _geometry, GLKMatrix4Identity, V(.66, .73, .8));
    for (int i = -2; i <= 2; i++)
        for (int j = -2; j <= 2; j++) {
            float h = .16 + .58 * powf(cosf(1.63 * i + 2 * j), 2);
            GLKVector3 tint = (i + j) % 2 ? V(.94, .48, .19) : V(.22, .66, .71);
            LSDraw(_box, _geometry, LSTransform(V(i * 1.12, h, j * 1.12), V(.39, h, .39), .22 * j), tint);
        }
    glDisable(GL_DEPTH_TEST);
    [view bindDrawable];
    glUseProgram(_light);
    LSBind(_light, "colors", 0, GL_TEXTURE_2D, _gbuffer.color[0]);
    LSBind(_light, "normals", 1, GL_TEXTURE_2D, _gbuffer.color[1]);
    LSBind(_light, "positions", 2, GL_TEXTURE_2D, _gbuffer.color[2]);
    scalar(_light, "time", t);
    matrix(_light, "projection", projection);
    matrix(_light, "view", camera);
    LSQuad();
}

@end
@implementation LSDeferredView {
    LSGeometryPass *_pass;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    _pass = [[LSGeometryPass alloc] initWithView:self occlusion:NO];
}

- (void)drawAtTime:(NSTimeInterval)t {
    [_pass draw:self time:t];
}

@end
@implementation LSSSAOView {
    LSGeometryPass *_pass;
}

- (void)prepareGL {
    _pass = [[LSGeometryPass alloc] initWithView:self occlusion:YES];
}

- (void)drawAtTime:(NSTimeInterval)t {
    [_pass draw:self time:t];
}

@end
