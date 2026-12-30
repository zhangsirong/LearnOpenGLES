#import "LSLabs.h"

// 保留调用者的绑定。这里模拟命名缓冲更新的语义，实际仍走 ES 的绑定式 API。
static void updateBuffer(GLuint buffer, const void *data, size_t size) {
    GLint previous;
    glGetIntegerv(GL_ARRAY_BUFFER_BINDING, &previous);
    glBindBuffer(GL_ARRAY_BUFFER, buffer);
    glBufferSubData(GL_ARRAY_BUFFER, 0, size, data);
    glBindBuffer(GL_ARRAY_BUFFER, (GLuint)previous);
}

@implementation LSDSAView {
    GLuint _p, _buffers[2];
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    _p = [self shader:@"Flat" fragment:@"Flat"];
    glGenBuffers(2, _buffers);
    for (int i = 0; i < 2; i++) {
        glBindBuffer(GL_ARRAY_BUFFER, _buffers[i]);
        glBufferData(GL_ARRAY_BUFFER, 256 * 2 * sizeof(float), NULL, GL_DYNAMIC_DRAW);
    }
    glEnableVertexAttribArray(0);
}

- (void)drawAtTime:(NSTimeInterval)t {
    LSBackground(.038, .078, .16);
    glUseProgram(_p);
    float a[256][2], b[256][2];
    for (int i = 0; i < 128; i++) {
        float x = 1.86 * i / 127. - .93;
        for (int j = 0; j < 2; j++) {
            int n = 2 * i + j;
            a[n][0] = b[n][0] = x;
            a[n][1] = .4 + .29 * sinf(9 * x + t) + j * .073;
            b[n][1] = -.48 + .22 * cosf(15 * x - t * 2) + j * .073;
        }
    }
    glBindBuffer(GL_ARRAY_BUFFER, _buffers[0]);
    updateBuffer(_buffers[1], b, sizeof(b));
    // 如果上面的更新泄漏了绑定，这里会改写第二条曲线。
    glBufferSubData(GL_ARRAY_BUFFER, 0, sizeof(a), a);
    glVertexAttrib3f(1, .22, .88, .89);
    glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 0, 0);
    glDrawArrays(GL_TRIANGLE_STRIP, 0, 256);
    glBindBuffer(GL_ARRAY_BUFFER, _buffers[1]);
    glVertexAttrib3f(1, 1, .58, .18);
    glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 0, 0);
    glDrawArrays(GL_TRIANGLE_STRIP, 0, 256);
}

@end

@implementation LSComputeView {
    GLuint _advance, _display;
    LSTarget _grid[2];
    NSInteger _step;
}

- (BOOL)animated {
    return YES;
}

- (void)reset {
    _step = 0;
    LSUseTarget(_grid[0]);
    LSBackground(0, 0, 0);
}

- (void)prepareGL {
    _advance = [self screenShader:@"Wave"];
    _display = [self screenShader:@"Water"];
    for (int i = 0; i < 2; i++)
        _grid[i] = [self target:160 colors:1 format:GL_RGBA16F depth:NO];
    [self reset];
}

- (void)drawAtTime:(NSTimeInterval)t {
    NSInteger target = floor(t * 60);
    if (target < _step)
        [self reset];
    glUseProgram(_advance);
    while (_step < target) {
        LSUseTarget(_grid[(_step + 1) % 2]);
        LSBind(_advance, "grid", 0, GL_TEXTURE_2D, _grid[_step % 2].color[0]);
        scalar(_advance, "stepID", _step);
        LSQuad();
        _step++;
    }
    [self bindDrawable];
    glUseProgram(_display);
    LSBind(_display, "grid", 0, GL_TEXTURE_2D, _grid[_step % 2].color[0]);
    LSQuad();
}

@end

@implementation LSAreaView {
    GLuint _p;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    _p = [self screenShader:@"Area"];
}

- (void)drawAtTime:(NSTimeInterval)t {
    glUseProgram(_p);
    scalar(_p, "time", t);
    LSQuad();
}

@end
