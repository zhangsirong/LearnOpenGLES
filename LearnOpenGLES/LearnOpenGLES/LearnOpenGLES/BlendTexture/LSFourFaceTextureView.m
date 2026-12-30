//
//  LSFourFaceTextureView.m
//  LearnOpenGLES
//
//  Created by zsr on 2017/3/26.
//  Copyright © 2017年 Lpzsrong Inc. All rights reserved.
//

#import "LSFourFaceTextureView.h"

@implementation LSFourFaceTextureView

- (void)prepareGL
{
    GLuint program = [self programWithVertex:@"BlendTexture" fragment:@"BlendTexture"];
    if (!program) return;
    glUseProgram(program);
    [self prepareQuad:program uvMax:2];
    [self bindImage:@"container.jpg" unit:0 sampler:"ourTexture1" wrap:GL_CLAMP_TO_EDGE filter:GL_NEAREST];
    [self bindImage:@"awesomeface.png" unit:1 sampler:"ourTexture2" wrap:GL_REPEAT filter:GL_LINEAR];
}

- (void)drawAtTime:(NSTimeInterval)time
{
    glClearColor(0.2f, 0.3f, 0.3f, 1);
    glClear(GL_COLOR_BUFFER_BIT);
    glDrawElements(GL_TRIANGLES, 6, GL_UNSIGNED_SHORT, 0);
}
@end
