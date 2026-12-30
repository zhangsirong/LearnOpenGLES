//
//  LSMaterialView.m
//  LearnOpenGLES
//
//  Created by zsr on 2017/3/30.
//  Copyright © 2017年 Lpzsrong Inc. All rights reserved.
//

#import "LSMaterialView.h"

@implementation LSMaterialView

- (BOOL)animated { return YES; }

- (void)prepareGL
{
    [self prepareCube:@"Material" lamp:@"lamp"];
    glClearColor(0.2f, 0.3f, 0.3f, 1);
}

- (void)drawAtTime:(NSTimeInterval)time
{
    GLKVector3 eye = GLKVector3Make(0, 0, 6);
    [self beginSceneWithView:GLKMatrix4MakeLookAt(eye.x, eye.y, eye.z, 0, 0, 0, 0, 1, 0)];
    GLuint program = self.program;
    glUniform3fv(glGetUniformLocation(program, "viewPos"), 1, eye.v);
    glUniform1f(glGetUniformLocation(program, "material.shininess"), 32);

    // 正弦映射到正值区间，避免负的光照强度把材质压成黑色。
    GLKVector3 color = GLKVector3Make(0.6 + 0.4 * sin(time * 2),
                                     0.6 + 0.4 * sin(time * 0.7),
                                     0.6 + 0.4 * sin(time * 1.3));
    GLKVector3 light = GLKVector3Make(1.2f, 1, 2);
    GLKVector3 ambient = GLKVector3MultiplyScalar(color, 0.2f);
    glUniform3fv(glGetUniformLocation(program, "light.position"), 1, light.v);
    glUniform3fv(glGetUniformLocation(program, "light.ambient"), 1, ambient.v);
    glUniform3fv(glGetUniformLocation(program, "light.diffuse"), 1, color.v);
    glUniform3f(glGetUniformLocation(program, "light.specular"), 1, 1, 1);
    glUniform3f(glGetUniformLocation(program, "material.ambient"), 1, 0.5f, 0.31f);
    glUniform3f(glGetUniformLocation(program, "material.diffuse"), 1, 0.5f, 0.31f);
    glUniform3f(glGetUniformLocation(program, "material.specular"), 0.5f, 0.5f, 0.5f);
    [self drawCube:GLKMatrix4MakeRotation(M_PI_4, 1, 1, 0)];
    [self drawLampAt:light color:color];
}
@end
