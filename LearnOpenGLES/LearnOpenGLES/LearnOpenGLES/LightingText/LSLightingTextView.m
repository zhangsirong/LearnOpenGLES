//
//  LSLightingTextView.m
//  LearnOpenGLES
//
//  Created by zsr on 2017/4/4.
//  Copyright © 2017年 Lpzsrong Inc. All rights reserved.
//

#import "LSLightingTextView.h"

@implementation LSLightingTextView

- (BOOL)animated { return YES; }

- (void)prepareGL
{
    [self prepareCube:@"LightingText" lamp:@"lamp"];
    [self bindImage:@"container2.png" unit:0 sampler:"material.diffuse" wrap:GL_CLAMP_TO_EDGE filter:GL_LINEAR_MIPMAP_LINEAR];
    [self bindImage:@"container2_specular.png" unit:1 sampler:"material.specular" wrap:GL_CLAMP_TO_EDGE filter:GL_LINEAR_MIPMAP_LINEAR];
    [self bindImage:@"matrix.jpg" unit:2 sampler:"material.emission" wrap:GL_CLAMP_TO_EDGE filter:GL_LINEAR_MIPMAP_LINEAR];
    glClearColor(0.2f, 0.3f, 0.3f, 1);
}

- (void)drawAtTime:(NSTimeInterval)time
{
    GLKVector3 eye = GLKVector3Make(1.2f, 1, 2.15f);
    [self beginSceneWithView:GLKMatrix4MakeLookAt(eye.x, eye.y, eye.z, 0, 0, 0, 0, 1, 0)];
    GLuint program = self.program;
    glUniform3fv(glGetUniformLocation(program, "viewPos"), 1, eye.v);
    glUniform1f(glGetUniformLocation(program, "material.shininess"), 32);

    GLKVector3 light = GLKVector3Make(0.8f * sin(time), 0.9f, 0.5f);
    glUniform3fv(glGetUniformLocation(program, "light.position"), 1, light.v);
    glUniform3f(glGetUniformLocation(program, "light.ambient"), 0.2f, 0.2f, 0.2f);
    glUniform3f(glGetUniformLocation(program, "light.diffuse"), 0.8f, 0.8f, 0.8f);
    glUniform3f(glGetUniformLocation(program, "light.specular"), 1, 1, 1);
    [self drawCube:GLKMatrix4Identity];
    [self drawLampAt:light color:GLKVector3Make(1, 1, 1)];
}
@end
