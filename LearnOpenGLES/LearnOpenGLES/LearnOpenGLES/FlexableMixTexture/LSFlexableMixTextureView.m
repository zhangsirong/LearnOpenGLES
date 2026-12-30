//
//  LSFlexableMixTextureView.m
//  LearnOpenGLES
//
//  Created by zsr on 2017/3/26.
//  Copyright © 2017年 Lpzsrong Inc. All rights reserved.
//

#import "LSFlexableMixTextureView.h"

@implementation LSFlexableMixTextureView {
    GLint _mixValue;
}

- (void)prepareGL
{
    GLuint program = [self programWithVertex:@"FlexableMixTexture" fragment:@"FlexableMixTexture"];
    if (!program) return;
    glUseProgram(program);
    [self prepareQuad:program uvMax:1];
    [self bindImage:@"container.jpg" unit:0 sampler:"ourTexture1" wrap:GL_CLAMP_TO_EDGE filter:GL_LINEAR];
    [self bindImage:@"awesomeface.png" unit:1 sampler:"ourTexture2" wrap:GL_CLAMP_TO_EDGE filter:GL_LINEAR];
    _mixValue = glGetUniformLocation(program, "mixValue");
    _slider = [UISlider new];
    _slider.value = 0.2f;
    _slider.accessibilityLabel = @"笑脸混合比例";
    [_slider addTarget:self action:@selector(redraw) forControlEvents:UIControlEventValueChanged];
    [self addSubview:_slider];
}

- (void)drawAtTime:(NSTimeInterval)time
{
    glClearColor(0.2f, 0.3f, 0.3f, 1);
    glClear(GL_COLOR_BUFFER_BIT);
    glUniform1f(_mixValue, self.slider.value);
    glDrawElements(GL_TRIANGLES, 6, GL_UNSIGNED_SHORT, 0);
}

- (void)layoutSubviews
{
    [super layoutSubviews];
    _slider.frame = CGRectMake(24, self.bounds.size.height - 49, self.bounds.size.width - 48, 44);
}
@end
