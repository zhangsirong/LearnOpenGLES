//
//  LSLightingMapView.m
//  LearnOpenGLES
//
//  Created by zsr on 2017/3/30.
//  Copyright © 2017年 Lpzsrong Inc. All rights reserved.
//

//https://learnopengl-cn.github.io/02%20Lighting/04%20Lighting%20maps/

#import "LSLightingMapView.h"

@implementation LSLightingMapView

- (BOOL)animated { return YES; }

- (void)prepareGL
{
    [self prepareCube:@"LightingMap" lamp:@"lamp"];
    [self bindImage:@"container2.png" unit:0 sampler:"material.diffuse" wrap:GL_CLAMP_TO_EDGE filter:GL_LINEAR_MIPMAP_LINEAR];
    [self bindImage:@"container2_specular.png" unit:1 sampler:"material.specular" wrap:GL_CLAMP_TO_EDGE filter:GL_LINEAR_MIPMAP_LINEAR];
    glClearColor(0.2f, 0.3f, 0.3f, 1);
}

- (void)drawAtTime:(NSTimeInterval)time
{
    GLKVector3 eye = GLKVector3Make(-2, -2, 4);
    [self beginSceneWithView:GLKMatrix4MakeLookAt(eye.x, eye.y, eye.z, 0, 0, 0, 0, 1, 0)];
    GLuint program = self.program;
    glUniform3fv(glGetUniformLocation(program, "viewPos"), 1, eye.v);
    glUniform1f(glGetUniformLocation(program, "material.shininess"), 32);

    GLKVector3 light = GLKVector3Make(1.6f * sin(time), sin(time / 2), 1.4f);
    glUniform3fv(glGetUniformLocation(program, "light.position"), 1, light.v);
    glUniform3f(glGetUniformLocation(program, "light.ambient"), 0.2f, 0.2f, 0.2f);
    glUniform3f(glGetUniformLocation(program, "light.diffuse"), 0.8f, 0.8f, 0.8f);
    glUniform3f(glGetUniformLocation(program, "light.specular"), 1, 1, 1);
    [self drawCube:GLKMatrix4Identity];
    [self drawLampAt:light color:GLKVector3Make(1, 1, 1)];
}
@end
