//
//  LSColorSceneView.m
//  LearnOpenGLES
//
//  Created by zsr on 2017/3/27.
//  Copyright © 2017年 Lpzsrong Inc. All rights reserved.
//

#import "LSColorSceneView.h"

@implementation LSColorSceneView

- (BOOL)animated { return YES; }

- (void)prepareGL
{
    [self prepareCube:@"ColorScene" lamp:@"lamp"];
    glClearColor(0.2f, 0.3f, 0.3f, 1);
}

- (void)drawAtTime:(NSTimeInterval)time
{
    [self beginSceneWithView:GLKMatrix4MakeTranslation(0, 0, -5)];
    GLKVector3 lightColor = GLKVector3Make(1, 0.5f, 1);
    glUniform3f(glGetUniformLocation(self.program, "objectColor"), 1, 0.5f, 0.31f);
    glUniform3fv(glGetUniformLocation(self.program, "lightColor"), 1, lightColor.v);
    [self drawCube:GLKMatrix4MakeRotation(time * 2, 0.5f, 1, 0)];
    [self drawLampAt:GLKVector3Make(1, 1, 1.5f) color:lightColor];
}
@end
