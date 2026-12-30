//
//  LSMore3DCubeView.m
//  LearnOpenGLES
//
//  Created by zsr on 2017/3/26.
//  Copyright © 2017年 Lpzsrong Inc. All rights reserved.
//

#import "LSMore3DCubeView.h"

@implementation LSMore3DCubeView

- (BOOL)animated { return YES; }

- (void)prepareGL
{
    [self prepareCube:@"More3DCube" lamp:nil];
    [self bindImage:@"container.jpg" unit:0 sampler:"ourTexture1" wrap:GL_CLAMP_TO_EDGE filter:GL_LINEAR_MIPMAP_LINEAR];
    [self bindImage:@"awesomeface.png" unit:1 sampler:"ourTexture2" wrap:GL_CLAMP_TO_EDGE filter:GL_LINEAR_MIPMAP_LINEAR];
    glClearColor(0.2f, 0.3f, 0.3f, 1);
}

- (void)drawAtTime:(NSTimeInterval)time
{
    [self beginSceneWithView:GLKMatrix4MakeTranslation(0, 0, -3)];
    for (int i = 0; i < 10; ++i) {
        // 每三个箱子里有一个随时间旋转，其余箱子保持各自的初始角度。
        GLfloat angle = i % 3 == 0 ? time * 2 : M_PI * 0.1 * i;
        GLKMatrix4 model = GLKMatrix4TranslateWithVector3(GLKMatrix4Identity, cubePositions[i]);
        [self drawCube:GLKMatrix4Rotate(model, angle, 1, 0.3f, 0.5f)];
    }
}
@end
