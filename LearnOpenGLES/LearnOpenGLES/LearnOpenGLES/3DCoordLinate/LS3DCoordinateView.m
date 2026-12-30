//
//  LS3DCoordinateView.m
//  LearnOpenGLES
//
//  Created by zsr on 2017/3/26.
//  Copyright © 2017年 Lpzsrong Inc. All rights reserved.
//

#import "LS3DCoordinateView.h"

@implementation LS3DCoordinateView

- (void)prepareGL
{
    GLuint program = [self programWithVertex:@"3DCoordinate" fragment:@"3DCoordinate"];
    if (!program) return;
    glUseProgram(program);
    [self prepareQuad:program uvMax:1];
    [self bindImage:@"container.jpg" unit:0 sampler:"ourTexture1" wrap:GL_CLAMP_TO_EDGE filter:GL_LINEAR];
    [self bindImage:@"awesomeface.png" unit:1 sampler:"ourTexture2" wrap:GL_CLAMP_TO_EDGE filter:GL_LINEAR];
    // 顶点依次经过模型、观察、投影矩阵。GLKit 和 GLSL 都按列存储。
    GLKMatrix4 model = GLKMatrix4MakeXRotation(-M_PI_4);
    GLKMatrix4 view = GLKMatrix4MakeTranslation(0, 0, -3);
    GLKMatrix4 projection = GLKMatrix4MakePerspective(M_PI_4, 1, 0.1f, 100);
    glUniformMatrix4fv(glGetUniformLocation(program, "model"), 1, GL_FALSE, model.m);
    glUniformMatrix4fv(glGetUniformLocation(program, "view"), 1, GL_FALSE, view.m);
    glUniformMatrix4fv(glGetUniformLocation(program, "projection"), 1, GL_FALSE, projection.m);
}

- (void)drawAtTime:(NSTimeInterval)time
{
    glClearColor(0.2f, 0.3f, 0.3f, 1);
    glClear(GL_COLOR_BUFFER_BIT);
    glDrawElements(GL_TRIANGLES, 6, GL_UNSIGNED_SHORT, 0);
}
@end
