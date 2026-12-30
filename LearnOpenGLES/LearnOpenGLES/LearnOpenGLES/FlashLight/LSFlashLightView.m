//
//  LSFlashLightView.m
//  LearnOpenGLES
//
//  Created by zsr on 2017/4/4.
//  Copyright © 2017年 Lpzsrong Inc. All rights reserved.
//

#import "LSFlashLightView.h"

@implementation LSFlashLightView

- (void)prepareGL
{
    [self prepareCube:@"FlashLight" lamp:nil];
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

    // 内外圆锥的余弦值决定了亮区和半影的边界。
    glUniform3fv(glGetUniformLocation(program, "light.position"), 1, eye.v);
    glUniform3f(glGetUniformLocation(program, "light.direction"), 0, 0, -1);
    glUniform1f(glGetUniformLocation(program, "light.cutOff"), cos(GLKMathDegreesToRadians(6.0f)));
    glUniform1f(glGetUniformLocation(program, "light.outerCutOff"), cos(GLKMathDegreesToRadians(11.0f)));
    glUniform1f(glGetUniformLocation(program, "light.constant"), 1);
    glUniform1f(glGetUniformLocation(program, "light.linear"), 0.09f);
    glUniform1f(glGetUniformLocation(program, "light.quadratic"), 0.032f);
    glUniform3f(glGetUniformLocation(program, "light.ambient"), 0.2f, 0.2f, 0.2f);
    glUniform3f(glGetUniformLocation(program, "light.diffuse"), 1.3f, 1.3f, 1.3f);
    glUniform3f(glGetUniformLocation(program, "light.specular"), 1, 1, 1);
    [self drawBoxes];
}
@end
