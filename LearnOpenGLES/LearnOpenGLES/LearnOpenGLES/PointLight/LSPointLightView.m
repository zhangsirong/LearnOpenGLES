//
//  LSPointLightView.m
//  LearnOpenGLES
//
//  Created by zsr on 2017/4/4.
//  Copyright © 2017年 Lpzsrong Inc. All rights reserved.
//

#import "LSPointLightView.h"

@implementation LSPointLightView

- (BOOL)animated { return YES; }

- (void)prepareGL
{
    [self prepareCube:@"PointLight" lamp:@"lamp"];
    [self bindImage:@"container2.png" unit:0 sampler:"material.diffuse" wrap:GL_CLAMP_TO_EDGE filter:GL_LINEAR_MIPMAP_LINEAR];
    [self bindImage:@"container2_specular.png" unit:1 sampler:"material.specular" wrap:GL_CLAMP_TO_EDGE filter:GL_LINEAR_MIPMAP_LINEAR];
    [self enableCameraPan];
    glClearColor(0.1f, 0.1f, 0.1f, 1);
}

- (void)drawAtTime:(NSTimeInterval)time
{
    GLKVector3 eye = self.cameraPosition;
    [self beginSceneWithView:self.cameraView];
    GLuint program = self.program;
    glUniform3fv(glGetUniformLocation(program, "viewPos"), 1, eye.v);
    glUniform1f(glGetUniformLocation(program, "material.shininess"), 32);

    GLKVector3 light = GLKVector3Make(0.7f * sin(time), 0.68f + 0.06f * cos(time), 0.75f);
    glUniform3fv(glGetUniformLocation(program, "light.position"), 1, light.v);
    glUniform1f(glGetUniformLocation(program, "light.constant"), 1);
    glUniform1f(glGetUniformLocation(program, "light.linear"), 0.09f);
    glUniform1f(glGetUniformLocation(program, "light.quadratic"), 0.032f);
    glUniform3f(glGetUniformLocation(program, "light.ambient"), 0.2f, 0.2f, 0.2f);
    glUniform3f(glGetUniformLocation(program, "light.diffuse"), 0.8f, 0.8f, 0.8f);
    glUniform3f(glGetUniformLocation(program, "light.specular"), 1, 1, 1);
    [self drawBoxes];
    [self drawLampAt:light color:GLKVector3Make(1, 1, 1)];
}
@end
