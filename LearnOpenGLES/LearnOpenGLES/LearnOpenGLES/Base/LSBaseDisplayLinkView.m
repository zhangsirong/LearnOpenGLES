#import "LSBaseDisplayLinkView.h"
#import "LSShaderTool.h"
#import <ImageIO/ImageIO.h>

@implementation LSBaseDisplayLinkView {
    EAGLContext *_context;
    GLuint _framebuffer, _colorBuffer, _depthBuffer;
    GLint _width, _height;
    CGSize _drawableSize;
    CADisplayLink *_link;
    CFTimeInterval _lastTick;
}

+ (Class)layerClass { return CAEAGLLayer.class; }

- (void)didMoveToWindow
{
    [super didMoveToWindow];
    NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
    [center removeObserver:self name:UISceneWillDeactivateNotification object:nil];
    [center removeObserver:self name:UISceneDidActivateNotification object:nil];
    [_link invalidate];
    _link = nil;
    if (!self.window) return;

    self.opaque = YES;
    self.contentScaleFactor = self.window.screen.scale;
    [center addObserver:self selector:@selector(suspend:) name:UISceneWillDeactivateNotification object:self.window.windowScene];
    [center addObserver:self selector:@selector(resume:) name:UISceneDidActivateNotification object:self.window.windowScene];
    if (self.animated) {
        _link = [CADisplayLink displayLinkWithTarget:self selector:@selector(tick:)];
        _link.preferredFramesPerSecond = 60;
        [_link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
    }
    [self resume:nil];
}

- (void)suspend:(NSNotification *)notification
{
    _link.paused = YES;
    if (_context) {
        EAGLContext *previous = EAGLContext.currentContext;
        [EAGLContext setCurrentContext:_context];
        glFinish();
        [EAGLContext setCurrentContext:previous];
    }
}

- (void)resume:(NSNotification *)notification
{
    _lastTick = 0;
    _link.paused = self.isPaused || self.renderError || !self.active;
    [self setNeedsLayout];
}

- (BOOL)active
{
    return self.window && self.window.windowScene.activationState == UISceneActivationStateForegroundActive;
}

- (void)setPaused:(BOOL)paused
{
    _paused = paused;
    [self resume:nil];
}

- (void)tick:(CADisplayLink *)link
{
    if (_lastTick) _elapsedTime += link.timestamp - _lastTick;
    _lastTick = link.timestamp;
    [self redraw];
}

- (void)layoutSubviews
{
    [super layoutSubviews];
    [self redraw];
}

- (void)redraw
{
    [self renderAtTime:_elapsedTime inspect:nil];
}

- (void)fail:(NSString *)message
{
    if (_renderError) return;
    _renderError = [message copy];
    _link.paused = YES;
    NSLog(@"%@ %@", self.class, message);
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectInset(self.bounds, 16, 16)];
    label.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    label.numberOfLines = 0;
    label.backgroundColor = UIColor.systemBackgroundColor;
    label.text = message;
    [self addSubview:label];
}

- (void)resizeDrawable
{
    // UIKit 以点布局，OpenGL 的颜色、深度和视口都使用实际像素尺寸。
    glBindRenderbuffer(GL_RENDERBUFFER, _colorBuffer);
    if (![_context renderbufferStorage:GL_RENDERBUFFER fromDrawable:(CAEAGLLayer *)self.layer]) {
        [self fail:@"无法分配颜色缓冲"];
        return;
    }
    glGetRenderbufferParameteriv(GL_RENDERBUFFER, GL_RENDERBUFFER_WIDTH, &_width);
    glGetRenderbufferParameteriv(GL_RENDERBUFFER, GL_RENDERBUFFER_HEIGHT, &_height);
    glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_RENDERBUFFER, _colorBuffer);
    if (glIsEnabled(GL_DEPTH_TEST) || self.needsStencil) {
        glBindRenderbuffer(GL_RENDERBUFFER, _depthBuffer);
        glRenderbufferStorage(GL_RENDERBUFFER, self.needsStencil ? GL_DEPTH24_STENCIL8 : GL_DEPTH_COMPONENT16, _width, _height);
        glFramebufferRenderbuffer(GL_FRAMEBUFFER, self.needsStencil ? GL_DEPTH_STENCIL_ATTACHMENT : GL_DEPTH_ATTACHMENT, GL_RENDERBUFFER, _depthBuffer);
    }
    GLenum status = glCheckFramebufferStatus(GL_FRAMEBUFFER);
    if (status != GL_FRAMEBUFFER_COMPLETE || _width <= 0 || _height <= 0) {
        [self fail:[NSString stringWithFormat:@"帧缓冲不完整 0x%04x (%d × %d)", status, _width, _height]];
        return;
    }
    [self bindDrawable];
}

- (BOOL)needsStencil { return NO; }

- (void)bindDrawable
{
    glBindFramebuffer(GL_FRAMEBUFFER, _framebuffer);
    // 所有示例共用正方形视口，透视矩阵的宽高比为 1。
    GLint side = MIN(_width, _height);
    glViewport((_width - side) / 2, (_height - side) / 2, side, side);
}

- (void)renderAtTime:(NSTimeInterval)time inspect:(void (^)(GLsizei, GLsizei))inspect
{
    if (!self.active || CGRectIsEmpty(self.bounds) || _renderError) return;

    EAGLContext *previous = EAGLContext.currentContext;
    if (!_context) _context = [[EAGLContext alloc] initWithAPI:kEAGLRenderingAPIOpenGLES3];
    if (!_context || ![EAGLContext setCurrentContext:_context]) {
        [self fail:@"无法创建或切换 OpenGL ES 3.0 上下文"];
        return;
    }

    if (!_framebuffer) {
        glGenFramebuffers(1, &_framebuffer);
        glGenRenderbuffers(1, &_colorBuffer);
        glGenRenderbuffers(1, &_depthBuffer);
        [self prepareGL];
    }
    glBindFramebuffer(GL_FRAMEBUFFER, _framebuffer);
    CGSize size = CGSizeMake(self.bounds.size.width * self.contentScaleFactor,
                             self.bounds.size.height * self.contentScaleFactor);
    if (!_renderError && !CGSizeEqualToSize(size, _drawableSize)) {
        [self resizeDrawable];
        _drawableSize = size;
    }
    if (!_renderError) {
        [self drawAtTime:time];
        if (inspect) inspect(_width, _height);
        glBindRenderbuffer(GL_RENDERBUFFER, _colorBuffer);
        GLenum error = glGetError();
        if (error != GL_NO_ERROR) {
            [self fail:[NSString stringWithFormat:@"OpenGL ES 错误 0x%04x", error]];
        } else if (![_context presentRenderbuffer:GL_RENDERBUFFER]) {
            [self fail:@"提交颜色缓冲失败"];
        }
    }
    [EAGLContext setCurrentContext:previous];
}

- (GLuint)programWithVertex:(NSString *)vertex fragment:(NSString *)fragment
{
    NSString *error = nil;
    GLuint program = [LSShaderTool programWithVertex:vertex fragment:fragment error:&error];
    if (!program) [self fail:error];
    return program;
}

- (void)bindImage:(NSString *)name unit:(GLint)unit sampler:(const char *)sampler
             wrap:(GLenum)wrap filter:(GLenum)filter
{
    if (_renderError) return;
    NSURL *url = [NSBundle.mainBundle URLForResource:name withExtension:nil];
    CGImageSourceRef source = url ? CGImageSourceCreateWithURL((__bridge CFURLRef)url, NULL) : NULL;
    NSDictionary *options = @{(id)kCGImageSourceShouldCacheImmediately: @YES};
    CGImageRef image = source ? CGImageSourceCreateImageAtIndex(source, 0, (__bridge CFDictionaryRef)options) : NULL;
    if (source) CFRelease(source);
    if (!image) {
        [self fail:[@"找不到纹理 " stringByAppendingString:name]];
        return;
    }

    // 每张图独立分配 RGBA8 像素，允许漫反射、镜面和自发光贴图尺寸不同。
    size_t width = CGImageGetWidth(image), height = CGImageGetHeight(image);
    CGColorSpaceRef rgb = CGColorSpaceCreateDeviceRGB();
    CGContextRef bitmap = CGBitmapContextCreate(NULL, width, height, 8, width * 4, rgb,
                                               (CGBitmapInfo)kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(rgb);
    if (!bitmap) {
        CGImageRelease(image);
        [self fail:[@"无法解码纹理 " stringByAppendingString:name]];
        return;
    }
    CGContextDrawImage(bitmap, CGRectMake(0, 0, width, height), image);
    CGImageRelease(image);

    GLuint texture;
    glGenTextures(1, &texture);
    glActiveTexture(GL_TEXTURE0 + unit);
    glBindTexture(GL_TEXTURE_2D, texture);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, wrap);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, wrap);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, filter);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, filter == GL_NEAREST ? GL_NEAREST : GL_LINEAR);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, (GLsizei)width, (GLsizei)height, 0,
                 GL_RGBA, GL_UNSIGNED_BYTE, CGBitmapContextGetData(bitmap));
    if (filter == GL_LINEAR_MIPMAP_LINEAR) glGenerateMipmap(GL_TEXTURE_2D);
    CGContextRelease(bitmap);

    GLint program = 0;
    glGetIntegerv(GL_CURRENT_PROGRAM, &program);
    GLint location = glGetUniformLocation(program, sampler);
    if (location < 0) {
        [self fail:[NSString stringWithFormat:@"找不到采样器 %s", sampler]];
        return;
    }
    glUniform1i(location, unit);
}

- (BOOL)animated { return NO; }
- (void)prepareGL {}
- (void)drawAtTime:(NSTimeInterval)time {}

@end
