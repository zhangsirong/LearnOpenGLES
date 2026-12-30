#import "LSLabs.h"
#import "LSEnvironment.h"

static void compareBoxes(GLuint p, LSMesh box) {
    LSDraw(box, p, LSTransform(V(.05, -.29, .33), V(.72, .53, .48), .43), V(1, .38, .22));
    LSDraw(box, p, LSTransform(V(-.09, .35, -.37), V(.87, .63, .32), -.43), V(.23, .69, 1));
}

@implementation LSDepthView {
    GLuint _p;
    LSMesh _box;
}

- (void)prepareGL {
    glEnable(GL_DEPTH_TEST);
    _p = [self shader:@"Solid" fragment:@"Solid"];
    _box = LSBoxMesh();
}

- (void)drawAtTime:(NSTimeInterval)t {
    LSBackground(.05, .11, .18);
    glUseProgram(_p);
    matrix(_p, "vp", LSCamera(V(.4, .72, 3.9), V(0, 0, 0)));
    // 先在整个视口按深度保留最近的片元，右侧保留这次绘制的结果。
    glEnable(GL_DEPTH_TEST);
    glDepthFunc(GL_LESS);
    compareBoxes(_p, _box);

    // 只覆盖左半屏。关闭深度测试，保持相同的绘制顺序，远处的蓝箱子最后写入。
    GLint viewport[4];
    glGetIntegerv(GL_VIEWPORT, viewport);
    glEnable(GL_SCISSOR_TEST);
    glScissor(viewport[0], viewport[1], viewport[2] / 2, viewport[3]);
    glDisable(GL_DEPTH_TEST);
    compareBoxes(_p, _box);
    glDisable(GL_SCISSOR_TEST);
    glEnable(GL_DEPTH_TEST);
}

@end
@implementation LSStencilView {
    GLuint _p;
    LSMesh _box;
}

- (BOOL)needsStencil {
    return YES;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    glEnable(GL_DEPTH_TEST);
    _p = [self shader:@"Solid" fragment:@"Solid"];
    _box = LSBoxMesh();
}

- (void)drawAtTime:(NSTimeInterval)t {
    LSBackground(.06, .09, .2);
    glUseProgram(_p);
    matrix(_p, "vp", LSCamera(V(2, 1.8, 4.5), V(0, 0, 0)));
    glEnable(GL_STENCIL_TEST);
    glStencilMask(0xff);
    glClear(GL_STENCIL_BUFFER_BIT);
    glStencilFunc(GL_ALWAYS, 1, 0xff);
    glStencilOp(GL_KEEP, GL_KEEP, GL_REPLACE);
    scalar(_p, "flatMix", 0);
    LSDraw(_box, _p, LSTransform(V(0, 0, 0), V(.91, .91, .91), -t * .6), V(.21, .77, .82));
    glStencilFunc(GL_NOTEQUAL, 1, 0xff);
    glStencilMask(0);
    glDisable(GL_DEPTH_TEST);
    scalar(_p, "flatMix", 1);
    LSDraw(_box, _p, LSTransform(V(0, 0, 0), V(.99, .99, .99), -t * .6), V(1, .73, .24));
    glStencilMask(0xff);
    glDisable(GL_STENCIL_TEST);
    glEnable(GL_DEPTH_TEST);
}

@end
@implementation LSBlendView {
    GLuint _p;
    LSMesh _box;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    glEnable(GL_DEPTH_TEST);
    _p = [self shader:@"Solid" fragment:@"Solid"];
    _box = LSBoxMesh();
}

- (void)drawAtTime:(NSTimeInterval)t {
    LSBackground(.04, .09, .17);
    glUseProgram(_p);
    matrix(_p, "vp", LSCamera(V(0, .42, 4.1), V(0, 0, 0)));
    glEnable(GL_CULL_FACE);
    scalar(_p, "opacity", 0);
    LSDraw(_box, _p, LSTransform(V(0, 0, 0), V(.46, .46, .46), t), V(1, .82, .35));
    GLKVector3 center[3], color[] = {V(1, .2, .38), V(.18, .8, 1), V(.27, 1, .56)};
    int order[] = {0, 1, 2};
    for (int i = 0; i < 3; i++) {
        float a = t + i * 2 * M_PI / 3;
        center[i] = V(.61 * cos(a), .46 * sin(a), .84 * sin(a));
    }
    for (int i = 0; i < 3; i++)
        for (int j = i + 1; j < 3; j++) {
            if (center[order[i]].z > center[order[j]].z) {
                int tmp = order[i];
                order[i] = order[j];
                order[j] = tmp;
            }
        }
    glEnable(GL_BLEND);
    glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
    glDepthMask(GL_FALSE);
    scalar(_p, "opacity", .48);
    for (int j = 0; j < 3; j++) {
        int i = order[j];
        LSDraw(_box, _p, LSTransform(center[i], V(.67, .62, .012), .12), color[i]);
    }
    glDisable(GL_BLEND);
    glDepthMask(GL_TRUE);
}

@end
@implementation LSCullView {
    GLuint _p;
    LSMesh _box;
}

- (void)prepareGL {
    _p = [self shader:@"Solid" fragment:@"Faces"];
    _box = LSBoxMesh();
}

- (void)drawAtTime:(NSTimeInterval)t {
    LSBackground(.045, .10, .17);
    glUseProgram(_p);
    matrix(_p, "vp", LSCamera(V(2, 1.9, 4.5), V(0, 0, 0)));
    GLint viewport[4];
    glGetIntegerv(GL_VIEWPORT, viewport);
    scalar(_p, "center", viewport[0] + viewport[2] / 2);
    glFrontFace(GL_CCW);
    glEnable(GL_CULL_FACE);
    for (int i = 0; i < 2; i++) {
        glCullFace(i ? GL_FRONT : GL_BACK);
        scalar(_p, "rightSide", i);
        LSDraw(_box, _p, GLKMatrix4Identity, V(.1, .68, .96));
    }
    glDisable(GL_CULL_FACE);
}

@end
@implementation LSFrameView {
    GLuint _p, _post;
    LSMesh _box;
    LSTarget _scene;
}

- (void)prepareGL {
    _p = [self shader:@"Solid" fragment:@"Solid"];
    _post = [self screenShader:@"Edges"];
    _box = LSBoxMesh();
    _scene = [self target:320 colors:1 format:GL_RGBA8 depth:YES];
}

- (void)drawAtTime:(NSTimeInterval)t {
    LSUseTarget(_scene);
    glEnable(GL_DEPTH_TEST);
    LSBackground(.05, .11, .18);
    glUseProgram(_p);
    matrix(_p, "vp", LSCamera(V(1.1, 1, 3.7), V(0, 0, 0)));
    compareBoxes(_p, _box);
    [self bindDrawable];
    glDisable(GL_DEPTH_TEST);
    glUseProgram(_post);
    LSBind(_post, "picture", 0, GL_TEXTURE_2D, _scene.color[0]);
    LSQuad();
}

@end
@implementation LSSkyView {
    GLuint _p, _sky;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    _p = [self screenShader:@"Sky"];
    _sky = LSEnvironment();
}

- (void)drawAtTime:(NSTimeInterval)t {
    glUseProgram(_p);
    LSBind(_p, "sky", 0, GL_TEXTURE_CUBE_MAP, _sky);
    scalar(_p, "time", t);
    LSQuad();
}

@end
