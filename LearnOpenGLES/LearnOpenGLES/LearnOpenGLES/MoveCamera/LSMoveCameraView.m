//
//  LSMoveCameraView.m
//  LearnOpenGLES
//
//  Created by zsr on 2017/3/26.
//  Copyright © 2017年 Lpzsrong Inc. All rights reserved.
//

#import "LSMoveCameraView.h"

@implementation LSMoveCameraView

- (void)prepareGL
{
    [self prepareCube:@"MoveCamera" lamp:nil];
    [self bindImage:@"container.jpg" unit:0 sampler:"ourTexture1" wrap:GL_CLAMP_TO_EDGE filter:GL_LINEAR_MIPMAP_LINEAR];
    [self bindImage:@"awesomeface.png" unit:1 sampler:"ourTexture2" wrap:GL_CLAMP_TO_EDGE filter:GL_LINEAR_MIPMAP_LINEAR];
    [self enableCameraPan];
    glClearColor(0.2f, 0.3f, 0.3f, 1);
}

- (void)drawAtTime:(NSTimeInterval)time
{
    // 手指拖动改变观察点，视线沿世界坐标的 -Z 方向。
    GLKVector3 eye = self.cameraPosition;
    GLKMatrix4 view = GLKMatrix4MakeLookAt(eye.x, eye.y, eye.z, eye.x, eye.y, eye.z - 1, 0, 1, 0);
    [self beginSceneWithView:view];
    [self drawBoxes];
}
@end
