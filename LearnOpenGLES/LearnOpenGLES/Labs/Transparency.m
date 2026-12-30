#import "LSLabs.h"

// 左右半屏用相反的图元提交顺序。pass=0 常规混合，1 累积颜色，2 累积透射率。
static void layers(GLuint p, int pass) {
    glUseProgram(p);
    scalar(p, "pass", pass);
    glEnable(GL_BLEND);
    if (pass == 0)
        glBlendFuncSeparate(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA, GL_ONE, GL_ONE_MINUS_SRC_ALPHA);
    if (pass == 1)
        glBlendFunc(GL_ONE, GL_ONE);
    if (pass == 2)
        glBlendFunc(GL_ZERO, GL_ONE_MINUS_SRC_ALPHA);
    for (int i = 0; i < 3; i++) {
        scalar(p, "index", i);
        LSQuad();
    }
    glDisable(GL_BLEND);
}

@implementation LSOrderView {
    GLuint _p;
}

- (void)prepareGL {
    _p = [self screenShader:@"Layers"];
}

- (void)drawAtTime:(NSTimeInterval)t {
    LSBackground(.041, .07, .14);
    layers(_p, 0);
}

@end
@implementation LSWeightedView {
    GLuint _p, _composite;
    LSTarget _accum, _reveal;
}

- (void)prepareGL {
    _p = [self screenShader:@"Layers"];
    _composite = [self screenShader:@"Composite"];
    _accum = [self target:320 colors:1 format:GL_RGBA16F depth:NO];
    _reveal = [self target:320 colors:1 format:GL_RGBA8 depth:NO];
}

- (void)drawAtTime:(NSTimeInterval)t {
    LSUseTarget(_accum);
    glClearColor(0, 0, 0, 0);
    glClear(GL_COLOR_BUFFER_BIT);
    layers(_p, 1);
    LSUseTarget(_reveal);
    LSBackground(1, 1, 1);
    layers(_p, 2);
    [self bindDrawable];
    glUseProgram(_composite);
    LSBind(_composite, "weighted", 0, GL_TEXTURE_2D, _accum.color[0]);
    LSBind(_composite, "reveal", 1, GL_TEXTURE_2D, _reveal.color[0]);
    LSQuad();
}

@end
