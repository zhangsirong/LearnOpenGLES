//
//  LSDirectionalLightView.m
//  LearnOpenGLES
//
//  Created by zsr on 2017/4/4.
//  Copyright © 2017年 Lpzsrong Inc. All rights reserved.
//

#import "LSDirectionalLightView.h"

@implementation LSDirectionalLightView

- (void)prepareGL
{
    [self prepareCube:@"DirectionalLight" lamp:nil];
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

    // 平行光只有入射方向，平移相机时光照方向保持不变。
    glUniform3f(glGetUniformLocation(program, "light.direction"), -0.2f, -1, -0.3f);
    glUniform3f(glGetUniformLocation(program, "light.ambient"), 0.2f, 0.2f, 0.2f);
    glUniform3f(glGetUniformLocation(program, "light.diffuse"), 0.8f, 0.8f, 0.8f);
    glUniform3f(glGetUniformLocation(program, "light.specular"), 1, 1, 1);
    [self drawBoxes];
}
@end
