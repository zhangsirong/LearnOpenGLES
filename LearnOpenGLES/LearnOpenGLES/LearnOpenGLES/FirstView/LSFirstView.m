//
//  LSFirstWindow.m
//  LearnOpenGLES
//
//  Created by zsr on 2017/3/25.
//  Copyright © 2017年 Lpzsrong Inc. All rights reserved.
//

#import "LSFirstView.h"

@implementation LSFirstView

- (void)drawAtTime:(NSTimeInterval)time
{
    glClearColor(0, 104.0f / 255, 55.0f / 255, 1);
    glClear(GL_COLOR_BUFFER_BIT);
}
@end
