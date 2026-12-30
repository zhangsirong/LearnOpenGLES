//
//  LSSampleTransformationView.m
//  LearnOpenGLES
//
//  Created by zsr on 2017/3/26.
//  Copyright © 2017年 Lpzsrong Inc. All rights reserved.
//

#import "LSSampleTransformationView.h"

@implementation LSSampleTransformationView {
    GLint _transform;
}

- (BOOL)animated { return YES; }

- (void)prepareGL
{
    GLuint program = [self programWithVertex:@"SampleTransformation" fragment:@"SampleTransformation"];
    if (!program) return;
    glUseProgram(program);
    [self prepareQuad:program uvMax:1];
    [self bindImage:@"container.jpg" unit:0 sampler:"ourTexture1" wrap:GL_CLAMP_TO_EDGE filter:GL_LINEAR];
    [self bindImage:@"awesomeface.png" unit:1 sampler:"ourTexture2" wrap:GL_CLAMP_TO_EDGE filter:GL_LINEAR];
    _transform = glGetUniformLocation(program, "transform");
}

- (void)drawAtTime:(NSTimeInterval)time
{
    glClearColor(0.2f, 0.3f, 0.3f, 1);
    glClear(GL_COLOR_BUFFER_BIT);
    GLKMatrix4 transform = GLKMatrix4MakeZRotation(time * 2);
    glUniformMatrix4fv(_transform, 1, GL_FALSE, transform.m);
    glDrawElements(GL_TRIANGLES, 6, GL_UNSIGNED_SHORT, 0);
}
@end
