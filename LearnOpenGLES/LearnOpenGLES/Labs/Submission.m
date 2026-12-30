#import "LSLabs.h"

static GLuint newBuffer(GLsizeiptr length, const void *bytes) {
    GLuint vbo;
    glGenBuffers(1, &vbo);
    glBindBuffer(GL_ARRAY_BUFFER, vbo);
    glBufferData(GL_ARRAY_BUFFER, length, bytes, GL_DYNAMIC_DRAW);
    return vbo;
}

@implementation LSBufferView {
    GLuint _p, _vbo;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    _p = [self shader:@"Flat" fragment:@"Flat"];
    GLfloat colors[256][3];
    for (int i = 0; i < 256; i++) {
        colors[i][0] = i / 255.f;
        colors[i][1] = .83;
        colors[i][2] = 1 - i / 320.f;
    }
    GLsizeiptr offset = 256 * 2 * sizeof(float);
    _vbo = newBuffer(offset + sizeof(colors), NULL);
    glBufferSubData(GL_ARRAY_BUFFER, offset, sizeof(colors), colors);
    glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 0, 0);
    glVertexAttribPointer(1, 3, GL_FLOAT, GL_FALSE, 0, (void *)offset);
    glEnableVertexAttribArray(0);
    glEnableVertexAttribArray(1);
}

- (void)drawAtTime:(NSTimeInterval)t {
    glUseProgram(_p);
    LSBackground(.04, .08, .18);
    glBindBuffer(GL_ARRAY_BUFFER, _vbo);
    GLKVector2 *dst = glMapBufferRange(GL_ARRAY_BUFFER, 0, 256 * sizeof(*dst),
                                       GL_MAP_WRITE_BIT | GL_MAP_INVALIDATE_RANGE_BIT);
    if (!dst) {
        [self fail:@"无法映射顶点区间"];
        return;
    }
    for (int i = 0; i < 128; i++) {
        float x = i / 127.f * 1.8 - .9;
        float y = .29 * sin(x * 9 + t * 3) + .17 * cos(x * 5 - t * 4);
        dst[2 * i] = GLKVector2Make(x, y + .13);
        dst[2 * i + 1] = GLKVector2Make(x, y - .13);
    }
    if (!glUnmapBuffer(GL_ARRAY_BUFFER)) {
        [self fail:@"映射内容丢失"];
        return;
    }
    glDrawArrays(GL_TRIANGLE_STRIP, 0, 256);
}

@end

@implementation LSUniformView {
    GLuint _programs[2], _ubo;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    _programs[0] = [self shader:@"Block" fragment:@"Flat"];
    _programs[1] = [self shader:@"Block" fragment:@"Bands"];
    glGenBuffers(1, &_ubo);
    glBindBuffer(GL_UNIFORM_BUFFER, _ubo);
    glBufferData(GL_UNIFORM_BUFFER, sizeof(GLKMatrix4), NULL, GL_DYNAMIC_DRAW);
    glBindBufferBase(GL_UNIFORM_BUFFER, 0, _ubo);
    for (int i = 0; i < 2; i++) {
        GLuint p = _programs[i];
        GLuint block = glGetUniformBlockIndex(p, "Transform");
        glUniformBlockBinding(p, block, 0);
    }
}

- (void)drawAtTime:(NSTimeInterval)t {
    LSBackground(.06, .11, .21);
    GLKMatrix4 m = GLKMatrix4MakeZRotation(t);
    glBindBuffer(GL_UNIFORM_BUFFER, _ubo);
    glBufferSubData(GL_UNIFORM_BUFFER, 0, sizeof(m), m.m);
    for (int i = 0; i < 2; i++) {
        glUseProgram(_programs[i]);
        glUniform2f(glGetUniformLocation(_programs[i], "offset"), i - .5, 0);
        LSQuad();
    }
}

@end

typedef struct {
    float x, y, r, g, b;
} Corner;

static void corners(Corner *v, int count) {
    newBuffer(count * sizeof(Corner), v);
    glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, sizeof(Corner), 0);
    glVertexAttribPointer(1, 3, GL_FLOAT, GL_FALSE, sizeof(Corner), (void *)(2 * sizeof(float)));
    glEnableVertexAttribArray(0);
    glEnableVertexAttribArray(1);
}

@implementation LSGeometryView {
    GLuint _p;
}

- (void)prepareGL {
    _p = [self shader:@"Flat" fragment:@"Flat"];
    Corner houses[9 * 9];
    // 几何阶段的替代路径：每个锚点发射三组三角形。
    const float local[][2] = {{-1, -1}, {1, -1},    {1, .4},   {1, .4}, {-1, .4},
                              {-1, -1}, {-1.2, .4}, {1.2, .4}, {0, 1.4}};
    for (int i = 0; i < 9; i++)
        for (int j = 0; j < 9; j++) {
            float x = .62 * (i % 3 - 1), y = .59 * (i / 3 - 1);
            GLKVector3 c = j >= 6 ? V(1, .38 + .045 * i, .24) : V(.12 + i * .07, .75, .86);
            houses[i * 9 + j] = (Corner){x + .19 * local[j][0], y + .19 * local[j][1], c.x, c.y, c.z};
        }
    corners(houses, 81);
}

- (void)drawAtTime:(NSTimeInterval)t {
    LSBackground(.05, .1, .2);
    glUseProgram(_p);
    glDrawArrays(GL_TRIANGLES, 0, 81);
}

@end
@implementation LSInstanceView {
    GLuint _p;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    _p = [self shader:@"Instance" fragment:@"Flat"];
    GLKVector2 blades[12];
    for (int i = 0; i < 4; i++) {
        float a = i * M_PI_2;
        blades[i * 3] = GLKVector2Make(0, 0);
        blades[i * 3 + 1] = GLKVector2Make(cos(a), sin(a));
        blades[i * 3 + 2] = GLKVector2Make(.68 * cos(a) - .45 * sin(a), .68 * sin(a) + .45 * cos(a));
    }
    newBuffer(sizeof(blades), blades);
    glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 0, 0);
    glEnableVertexAttribArray(0);
    GLKVector4 instances[81];
    for (int i = 0; i < 81; i++)
        instances[i] = GLKVector4Make((i % 9 - 4) * .215, (i / 9 - 4) * .215, .085 + .014 * cos(i),
                                      (.5 + .5 * sin(i * .36)));
    newBuffer(sizeof(instances), instances);
    glVertexAttribPointer(1, 4, GL_FLOAT, GL_FALSE, 0, 0);
    glEnableVertexAttribArray(1);
    glVertexAttribDivisor(1, 1);
}

- (void)drawAtTime:(NSTimeInterval)t {
    LSBackground(.04, .075, .14);
    glUseProgram(_p);
    scalar(_p, "time", t);
    glDrawArraysInstanced(GL_TRIANGLES, 0, 12, 81);
}

@end
@implementation LSMSAAView {
    GLuint _p, _copy, _multi, _vao;
    LSTarget _resolved;
}

- (void)prepareGL {
    _p = [self shader:@"Flat" fragment:@"Flat"];
    _copy = [self screenShader:@"Copy"];
    _resolved = [self target:320 colors:1 format:GL_RGBA8 depth:NO];
    GLuint color;
    glGenRenderbuffers(1, &color);
    glBindRenderbuffer(GL_RENDERBUFFER, color);
    glRenderbufferStorageMultisample(GL_RENDERBUFFER, 4, GL_RGBA8, 320, 320);
    glGenFramebuffers(1, &_multi);
    glBindFramebuffer(GL_FRAMEBUFFER, _multi);
    glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_RENDERBUFFER, color);
    [self checkTarget];
    Corner rays[72];
    for (int i = 0; i < 24; i++) {
        float a = i * M_PI / 12;
        rays[3 * i] = (Corner){.13 * cos(a), .13 * sin(a), 1, .48, .18};
        rays[3 * i + 1] = (Corner){.88 * cos(a + .016), .88 * sin(a + .016), .25, 1, .91};
        rays[3 * i + 2] = (Corner){.88 * cos(a - .016), .88 * sin(a - .016), .25, 1, .91};
    }
    glGenVertexArrays(1, &_vao);
    glBindVertexArray(_vao);
    corners(rays, 72);
}

- (void)drawAtTime:(NSTimeInterval)t {
    glUseProgram(_p);
    glBindVertexArray(_vao);
    LSUseTarget(_resolved);
    LSBackground(.035, .065, .12);
    glDrawArrays(GL_TRIANGLES, 0, 72);
    glBindFramebuffer(GL_FRAMEBUFFER, _multi);
    LSBackground(.035, .065, .12);
    glDrawArrays(GL_TRIANGLES, 0, 72);
    glBindFramebuffer(GL_DRAW_FRAMEBUFFER, _resolved.fbo);
    glBlitFramebuffer(160, 0, 320, 320, 160, 0, 320, 320, GL_COLOR_BUFFER_BIT, GL_NEAREST);
    [self bindDrawable];
    glUseProgram(_copy);
    LSBind(_copy, "picture", 0, GL_TEXTURE_2D, _resolved.color[0]);
    LSQuad();
}

@end
