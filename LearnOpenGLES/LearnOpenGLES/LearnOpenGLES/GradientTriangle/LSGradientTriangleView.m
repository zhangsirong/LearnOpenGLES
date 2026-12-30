//
//  LSGradientTriangleView.m
//  LearnOpenGLES
//
//  Created by zsr on 2017/3/26.
//  Copyright © 2017年 Lpzsrong Inc. All rights reserved.
//

#import "LSGradientTriangleView.h"

@implementation LSGradientTriangleView

- (void)prepareGL
{
    //顶点数组
    GLfloat vertices[] = {
        // 位置                   // 颜色
        0.5f,  -0.5f, 0.0f,     1.0f, 0.0f, 0.0f,  // 右下
        -0.5f, -0.5f, 0.0f,     0.0f, 1.0f, 0.0f,  // 左下
        0.0f,   0.5f, 0.0f,     0.0f, 0.0f, 1.0f   // 顶部
    };

    //顶点缓冲
    GLuint vertexBuffer;
    glGenBuffers(1, &vertexBuffer);
    glBindBuffer(GL_ARRAY_BUFFER, vertexBuffer);
    glBufferData(GL_ARRAY_BUFFER, sizeof(vertices), vertices, GL_STATIC_DRAW);

    GLuint program = [self programWithVertex:@"GradientTriangle" fragment:@"GradientTriangle"];
    if (!program) return;
    glUseProgram(program);

    // 位置属性
    GLuint positionSlot = glGetAttribLocation(program, "position");
    glVertexAttribPointer(positionSlot, 3, GL_FLOAT, GL_FALSE, 6 * sizeof(GLfloat), (GLvoid*)0);
    glEnableVertexAttribArray(positionSlot);

    // 颜色属性
    GLuint colorSlot = glGetAttribLocation(program, "sourceColor");
    glVertexAttribPointer(colorSlot, 3, GL_FLOAT, GL_FALSE, 6 * sizeof(GLfloat), (GLvoid*)(3 * sizeof(GLfloat)));
    glEnableVertexAttribArray(colorSlot);
}

- (void)drawAtTime:(NSTimeInterval)time
{
    glClearColor(0.2f, 0.3f, 0.3f, 1);
    glClear(GL_COLOR_BUFFER_BIT);
    glDrawArrays(GL_TRIANGLES, 0, 3);
}
@end
