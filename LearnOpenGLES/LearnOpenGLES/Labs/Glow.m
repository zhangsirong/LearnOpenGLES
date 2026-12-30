#import "LSLabs.h"
// 48 只做色调映射，49 和 81 复用同一 HDR 场景，便于比较两种滤波核。
typedef NS_ENUM(int, LSBloom) { ToneOnly, Gaussian, Pyramid };
@interface LSGlow : NSObject
@end
@implementation LSGlow {
    LSTarget _scene, _levels[5];
    GLuint _lights, _filter, _compose;
    LSBloom _mode;
}

- (instancetype)initWithView:(LSLabView *)view mode:(LSBloom)mode {
    if ((self = [super init])) {
        _mode = mode;
        _scene = [view target:320 colors:1 format:GL_RGBA16F depth:NO];
        _lights = [view screenShader:@"Neon"];
        _compose = [view screenShader:@"Tone"];
        if (mode != ToneOnly) {
            _filter = [view screenShader:@"Blur"];
            for (int i = 0; i < (mode == Pyramid ? 5 : 2); i++) {
                int size = mode == Pyramid ? 160 >> i : 112;
                _levels[i] = [view target:size colors:1 format:GL_RGBA16F depth:NO];
            }
        }
    }
    return self;
}

- (void)filter:(GLuint)input into:(int)i axis:(GLKVector3)axis {
    LSUseTarget(_levels[i]);
    glUseProgram(_filter);
    LSBind(_filter, "source", 0, GL_TEXTURE_2D, input);
    vector(_filter, "axis", axis);
    LSQuad();
}

- (void)draw:(LSLabView *)view time:(float)t {
    LSUseTarget(_scene);
    glUseProgram(_lights);
    scalar(_lights, "time", t);
    LSQuad();
    if (_mode == Gaussian) {
        [self filter:_scene.color[0] into:0 axis:V(1, 0, 1)];
        [self filter:_levels[0].color[0] into:1 axis:V(0, 1, 0)];
    } else if (_mode == Pyramid) {
        for (int i = 0; i < 5; i++)
            [self filter:i ? _levels[i - 1].color[0] : _scene.color[0] into:i axis:V(1, 1, i == 0)];
        glEnable(GL_BLEND);
        glBlendFunc(GL_ONE, GL_ONE);
        for (int i = 3; i >= 0; i--)
            [self filter:_levels[i + 1].color[0] into:i axis:V(1, 1, 0)];
        glDisable(GL_BLEND);
    }
    [view bindDrawable];
    glUseProgram(_compose);
    LSBind(_compose, "scene", 0, GL_TEXTURE_2D, _scene.color[0]);
    LSBind(_compose, "glow", 1, GL_TEXTURE_2D, _levels[_mode == Gaussian].color[0]);
    scalar(_compose, "mode", _mode);
    LSQuad();
}

@end
@implementation LSHDRView {
    LSGlow *_renderer;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    _renderer = [[LSGlow alloc] initWithView:self mode:ToneOnly];
}

- (void)drawAtTime:(NSTimeInterval)t {
    [_renderer draw:self time:t];
}

@end
@implementation LSBloomView {
    LSGlow *_renderer;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    _renderer = [[LSGlow alloc] initWithView:self mode:Gaussian];
}

- (void)drawAtTime:(NSTimeInterval)t {
    [_renderer draw:self time:t];
}

@end
@implementation LSPyramidView {
    LSGlow *_renderer;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    _renderer = [[LSGlow alloc] initWithView:self mode:Pyramid];
}

- (void)drawAtTime:(NSTimeInterval)t {
    [_renderer draw:self time:t];
}

@end
