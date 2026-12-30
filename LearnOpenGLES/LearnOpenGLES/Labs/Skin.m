#import "LSLabs.h"
// 绑定姿态沿 +X 延伸。关节附近的顶点在两根骨骼之间逐渐过渡。
@implementation LSSkinView {
    GLuint _p, _vao;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    _p = [self shader:@"Skin" fragment:@"Flat"];
    GLKVector3 vertices[82];
    for (int i = 0; i <= 40; i++) {
        float u = i / 40.f;
        float weight = fminf(1, fmaxf(0, (u - .35f) / .3f));
        weight = weight * weight * (3 - 2 * weight);
        float width = .069 + .16 * powf(sinf(u * M_PI * 1.29), 2) + .20 * powf(u, 8);
        vertices[i * 2] = V(1.56 * u, width, weight);
        vertices[i * 2 + 1] = V(1.56 * u, -width, weight);
    }
    GLuint buffer;
    glGenVertexArrays(1, &_vao);
    glBindVertexArray(_vao);
    glGenBuffers(1, &buffer);
    glBindBuffer(GL_ARRAY_BUFFER, buffer);
    glBufferData(GL_ARRAY_BUFFER, sizeof(vertices), vertices, GL_STATIC_DRAW);
    glEnableVertexAttribArray(0);
    glVertexAttribPointer(0, 3, GL_FLOAT, GL_FALSE, 0, 0);
}

- (void)drawAtTime:(NSTimeInterval)t {
    LSBackground(.035, .09, .16);
    glUseProgram(_p);
    glBindVertexArray(_vao);
    GLKMatrix4 root = GLKMatrix4RotateZ(GLKMatrix4MakeTranslation(-.78, 0, 0), .39 * sinf(t * 2));
    GLKMatrix4 joint = GLKMatrix4Translate(root, .78, 0, 0);
    joint = GLKMatrix4RotateZ(joint, -.86 * sinf(t * 2.0 + .38));
    matrix(_p, "boneA", root);
    matrix(_p, "boneB", GLKMatrix4Translate(joint, -.78, 0, 0));
    scalar(_p, "wire", 0);
    glDrawArrays(GL_TRIANGLE_STRIP, 0, 82);
    scalar(_p, "wire", 1);
    glDrawArrays(GL_LINES, 0, 82);
}

@end
