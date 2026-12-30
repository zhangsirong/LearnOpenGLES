//
//  LS3DCubeCameraView.m
//  LearnOpenGLES
//
//  Created by zsr on 2017/3/26.
//  Copyright © 2017年 Lpzsrong Inc. All rights reserved.
//

#import "LS3DCubeCameraView.h"

@implementation LS3DCubeCameraView

- (BOOL)animated { return YES; }

- (void)prepareGL
{
    [self prepareCube:@"3DCubeCamera" lamp:nil];
    [self bindImage:@"container.jpg" unit:0 sampler:"ourTexture1" wrap:GL_CLAMP_TO_EDGE filter:GL_LINEAR_MIPMAP_LINEAR];
    [self bindImage:@"awesomeface.png" unit:1 sampler:"ourTexture2" wrap:GL_CLAMP_TO_EDGE filter:GL_LINEAR_MIPMAP_LINEAR];
    glClearColor(0.2f, 0.3f, 0.3f, 1);
}

- (void)drawAtTime:(NSTimeInterval)time
{
    GLfloat x = 10 * sin(time);
    GLfloat z = 10 * cos(time);
    GLKMatrix4 view = GLKMatrix4MakeLookAt(x, 0, z, 0, 0, 0, 0, 1, 0);
    [self beginSceneWithView:view];
    [self drawBoxes];
}
@end
