#import "LSQuadView.h"

@implementation LSQuadView

- (void)prepareQuad:(GLuint)program uvMax:(GLfloat)uv
{
    // 混合纹理只用位置和 UV。未参与输出的颜色属性会被链接器移除。
    const GLfloat vertices[] = {
        // x,    y,   z,  u,  v
         0.5f,  0.5f, 0, uv, uv,
         0.5f, -0.5f, 0, uv,  0,
        -0.5f, -0.5f, 0,  0,  0,
        -0.5f,  0.5f, 0,  0, uv,
    };
    const GLushort indices[] = { 0, 1, 3, 1, 2, 3 };

    GLuint vbo, ebo;
    glGenBuffers(1, &vbo);
    glBindBuffer(GL_ARRAY_BUFFER, vbo);
    glBufferData(GL_ARRAY_BUFFER, sizeof(vertices), vertices, GL_STATIC_DRAW);
    glGenBuffers(1, &ebo);
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, ebo);
    glBufferData(GL_ELEMENT_ARRAY_BUFFER, sizeof(indices), indices, GL_STATIC_DRAW);

    GLuint position = glGetAttribLocation(program, "position");
    glVertexAttribPointer(position, 3, GL_FLOAT, GL_FALSE, 5 * sizeof(GLfloat), 0);
    glEnableVertexAttribArray(position);
    GLuint texCoord = glGetAttribLocation(program, "texCoord");
    glVertexAttribPointer(texCoord, 2, GL_FLOAT, GL_FALSE, 5 * sizeof(GLfloat), (void *)(3 * sizeof(GLfloat)));
    glEnableVertexAttribArray(texCoord);
}

@end
