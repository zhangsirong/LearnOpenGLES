//
//  LSMultipleLightView.m
//  LearnOpenGLES
//
//  Created by zsr on 2017/4/5.
//  Copyright © 2017年 Lpzsrong Inc. All rights reserved.
//

#import "LSMultipleLightView.h"

static const GLKVector3 positions[] = {
    {0, 0, -3}, {2.3f, -3.3f, -4}, {-4, 2, -8}, {-0.8f, 0, 0}
};

static const GLKVector3 colors[] = {
    {1, 0.6f, 0}, {1, 0, 0}, {1, 1, 0}, {0.2f, 0.2f, 1}
};

@implementation LSMultipleLightView

- (BOOL)animated { return YES; }

- (void)prepareGL
{
    [self prepareCube:@"MultipleLight" lamp:@"lamp1"];
    [self bindImage:@"container2.png" unit:0 sampler:"material.diffuse" wrap:GL_CLAMP_TO_EDGE filter:GL_LINEAR_MIPMAP_LINEAR];
    [self bindImage:@"container2_specular.png" unit:1 sampler:"material.specular" wrap:GL_CLAMP_TO_EDGE filter:GL_LINEAR_MIPMAP_LINEAR];
    // 环绕相机的半径较大，缩小视野以保留箱子的细节。
    [self enableCameraPanWithFieldOfView:45];
    glClearColor(0.75f, 0.52f, 0.3f, 1);
    if (self.renderError) return;
    GLuint program = self.program;

    // 平行光
    glUniform3f(glGetUniformLocation(program, "dirLight.direction"), -0.2f, -1.0f, -0.3f);
    glUniform3f(glGetUniformLocation(program, "dirLight.ambient"), 0.3f, 0.24f, 0.14f);
    glUniform3f(glGetUniformLocation(program, "dirLight.diffuse"), 0.7f, 0.42f, 0.26f);
    glUniform3f(glGetUniformLocation(program, "dirLight.specular"), 0.5f, 0.5f, 0.5f);

    // 四盏点光源的位置和颜色不随帧变化，只需上传一次。
    for (int i = 0; i < 4; ++i) {
        NSString *key = [NSString stringWithFormat:@"pointLights[%d].", i];
        GLKVector3 ambient = GLKVector3MultiplyScalar(colors[i], 0.08f);
        glUniform3fv(glGetUniformLocation(program, [key stringByAppendingString:@"position"].UTF8String), 1, positions[i].v);
        glUniform3fv(glGetUniformLocation(program, [key stringByAppendingString:@"ambient"].UTF8String), 1, ambient.v);
        glUniform3fv(glGetUniformLocation(program, [key stringByAppendingString:@"diffuse"].UTF8String), 1, colors[i].v);
        glUniform3fv(glGetUniformLocation(program, [key stringByAppendingString:@"specular"].UTF8String), 1, colors[i].v);
        glUniform1f(glGetUniformLocation(program, [key stringByAppendingString:@"constant"].UTF8String), 1);
        glUniform1f(glGetUniformLocation(program, [key stringByAppendingString:@"linear"].UTF8String), 0.09f);
        glUniform1f(glGetUniformLocation(program, [key stringByAppendingString:@"quadratic"].UTF8String), 0.032f);
    }

    // 手电筒的衰减和锥角
    glUniform3f(glGetUniformLocation(program, "spotLight.ambient"), 0.0f, 0.0f, 0.0f);
    glUniform3f(glGetUniformLocation(program, "spotLight.diffuse"), 1.0f, 1.0f, 1.0f);
    glUniform3f(glGetUniformLocation(program, "spotLight.specular"), 1.0f, 1.0f, 1.0f);
    glUniform1f(glGetUniformLocation(program, "spotLight.constant"), 1.0f);
    glUniform1f(glGetUniformLocation(program, "spotLight.linear"), 0.09);
    glUniform1f(glGetUniformLocation(program, "spotLight.quadratic"), 0.032);
    glUniform1f(glGetUniformLocation(program, "spotLight.cutOff"), cos(12.5f/180 * M_PI));
    glUniform1f(glGetUniformLocation(program, "spotLight.outerCutOff"), cos(13.0f/180 *M_PI));
}

- (void)drawAtTime:(NSTimeInterval)time
{
    // 绕原点环视。拖动可调整方位和半径，手电筒始终跟随摄像机。
    GLfloat angle = time * 0.55f + self.cameraPosition.x;
    GLfloat radius = self.cameraPosition.z + 7;
    GLKVector3 eye = GLKVector3Make(radius * sin(angle), 0, radius * cos(angle));
    GLKVector3 front = GLKVector3Normalize(GLKVector3Negate(eye));
    [self beginSceneWithView:GLKMatrix4MakeLookAt(eye.x, eye.y, eye.z, 0, 0, 0, 0, 1, 0)];
    GLuint program = self.program;
    glUniform3fv(glGetUniformLocation(program, "viewPos"), 1, eye.v);
    glUniform1f(glGetUniformLocation(program, "material.shininess"), 32);
    glUniform3fv(glGetUniformLocation(program, "spotLight.position"), 1, eye.v);
    glUniform3fv(glGetUniformLocation(program, "spotLight.direction"), 1, front.v);
    [self drawBoxes];
    for (int i = 0; i < 4; ++i) {
        [self drawLampAt:positions[i] color:colors[i]];
    }
}
@end
