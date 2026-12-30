//
//  LSAnimationColorView.m
//  LearnOpenGLES
//
//  Created by zsr on 2017/3/26.
//  Copyright © 2017年 Lpzsrong Inc. All rights reserved.
//

#import "LSAnimationColorView.h"

@implementation LSAnimationColorView {
    GLint _color;
}

- (BOOL)animated { return YES; }

- (void)prepareGL
{
    //顶点数组
    GLfloat vertices[] = {
        -0.5f, -0.5f, 0.0f,
        0.5f, -0.5f, 0.0f,
        0.0f,  0.5f, 0.0f
    };

    //顶点缓冲
    GLuint vertexBuffer;
    glGenBuffers(1, &vertexBuffer);
    glBindBuffer(GL_ARRAY_BUFFER, vertexBuffer);
    glBufferData(GL_ARRAY_BUFFER, sizeof(vertices), vertices, GL_STATIC_DRAW);

    glVertexAttribPointer(0, 3, GL_FLOAT, GL_FALSE, 3 * sizeof(GLfloat), (GLvoid*)0);
    glEnableVertexAttribArray(0);
    glBindBuffer(GL_ARRAY_BUFFER, 0);

    GLuint program = [self programWithVertex:@"AnimationTriangle" fragment:@"AnimationTriangle"];
    if (!program) return;
    glUseProgram(program);
    _color = glGetUniformLocation(program, "ourColor");
}

- (void)drawAtTime:(NSTimeInterval)time
{
    glClearColor(0, 104.0f / 255, 55.0f / 255, 1);
    glClear(GL_COLOR_BUFFER_BIT);
    glUniform4f(_color, 0.8f, 0.5f + 0.5f * sin(time), 0, 1);
    glDrawArrays(GL_TRIANGLES, 0, 3);
}
@end
