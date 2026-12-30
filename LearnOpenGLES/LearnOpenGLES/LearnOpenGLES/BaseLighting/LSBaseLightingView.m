//
//  LSBaseLightingView.m
//  LearnOpenGLES
//
//  Created by zsr on 2017/3/28.
//  Copyright © 2017年 Lpzsrong Inc. All rights reserved.
//

#import "LSBaseLightingView.h"

@implementation LSBaseLightingView

- (BOOL)animated { return YES; }

- (void)prepareGL
{
    [self prepareCube:@"BaseLighting" lamp:@"lamp"];
    glClearColor(0.2f, 0.3f, 0.3f, 1);
}

- (void)drawAtTime:(NSTimeInterval)time
{
    GLKVector3 eye = GLKVector3Make(0, 0, 5);
    [self beginSceneWithView:GLKMatrix4MakeLookAt(eye.x, eye.y, eye.z, 0, 0, 0, 0, 1, 0)];
    GLuint program = self.program;
    glUniform3fv(glGetUniformLocation(program, "viewPos"), 1, eye.v);

    GLKVector3 light = GLKVector3Make(1.25f * sin(time), 0.95f + 0.25f * cos(time), 1.5f);
    glUniform3fv(glGetUniformLocation(program, "lightPos"), 1, light.v);
    glUniform3f(glGetUniformLocation(program, "objectColor"), 1, 0.5f, 0.31f);
    glUniform3f(glGetUniformLocation(program, "lightColor"), 1, 1, 1);
    [self drawCube:GLKMatrix4MakeRotation(M_PI_4, 1, 1, 0)];
    [self drawLampAt:light color:GLKVector3Make(1, 1, 1)];
}
@end
