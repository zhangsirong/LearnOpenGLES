//
//  LSTwoTriangleView.m
//  LearnOpenGLES
//
//  Created by zsr on 2017/3/25.
//  Copyright © 2017年 Lpzsrong Inc. All rights reserved.
//

#import "LSTwoTriangleView.h"

@implementation LSTwoTriangleView {
    GLuint _arrays[2], _orange, _yellow;
}

- (void)prepareGL
{
    //顶点数组
    GLfloat firstTriangle[] = {
        -0.9f, -0.5f, 0.0f,
        -0.0f, -0.5f, 0.0f,
        -0.45f, 0.5f, 0.0f,
    };
    GLfloat secondTriangle[] = {
        0.0f, -0.5f, 0.0f,
        0.9f, -0.5f, 0.0f,
        0.45f, 0.5f, 0.0f
    };

    //顶点缓冲
    GLuint VBOs[2];
    glGenVertexArrays(2, _arrays);
    glGenBuffers(2, VBOs);

    //第一个三角形
    glBindVertexArray(_arrays[0]);
    glBindBuffer(GL_ARRAY_BUFFER, VBOs[0]);
    glBufferData(GL_ARRAY_BUFFER, sizeof(firstTriangle), firstTriangle, GL_STATIC_DRAW);
    glVertexAttribPointer(0, 3, GL_FLOAT, GL_FALSE, 3 * sizeof(GLfloat), (GLvoid*)0);
    glEnableVertexAttribArray(0);
    glBindVertexArray(0);

    //第二个三角形
    glBindVertexArray(_arrays[1]);
    glBindBuffer(GL_ARRAY_BUFFER, VBOs[1]);
    glBufferData(GL_ARRAY_BUFFER, sizeof(secondTriangle), secondTriangle, GL_STATIC_DRAW);
    glVertexAttribPointer(0, 3, GL_FLOAT, GL_FALSE, 0, (GLvoid*)0);
    glEnableVertexAttribArray(0);
    glBindVertexArray(0);

    _orange = [self programWithVertex:@"Triangle" fragment:@"Triangle"];
    _yellow = [self programWithVertex:@"Triangle" fragment:@"Triangle2"];
}

- (void)drawAtTime:(NSTimeInterval)time
{
    glClearColor(0, 104.0f / 255, 55.0f / 255, 1);
    glClear(GL_COLOR_BUFFER_BIT);

    glUseProgram(_orange);
    glBindVertexArray(_arrays[0]);
    glDrawArrays(GL_LINE_LOOP, 0, 3);

    glUseProgram(_yellow);
    glBindVertexArray(_arrays[1]);
    glDrawArrays(GL_TRIANGLES, 0, 3);
    glBindVertexArray(0);
}
@end
