#import <UIKit/UIKit.h>
#import <OpenGLES/ES3/gl.h>
#import <GLKit/GLKMath.h>

/// 每个示例独占一个 ES 3.0 上下文和资源，退出时一起释放。
@interface LSBaseDisplayLinkView : UIView

@property (nonatomic, readonly) NSString *renderError;
@property (nonatomic, readonly) BOOL animated;
@property (nonatomic, readonly) NSTimeInterval elapsedTime;
@property (nonatomic, getter=isPaused) BOOL paused;

// 子类只负责准备资源和绘制。time 是从进入示例起算的动画秒数。
- (void)fail:(NSString *)message;
- (void)bindDrawable;
- (BOOL)needsStencil;
- (void)prepareGL;
- (void)drawAtTime:(NSTimeInterval)time;
- (void)redraw;

- (GLuint)programWithVertex:(NSString *)vertex fragment:(NSString *)fragment;
- (void)bindImage:(NSString *)name unit:(GLint)unit sampler:(const char *)sampler
             wrap:(GLenum)wrap filter:(GLenum)filter;

/// 检查点在 draw 之后、present 之前，避免从已经被丢弃的颜色缓冲读取像素。
- (void)renderAtTime:(NSTimeInterval)time inspect:(void (^)(GLsizei width, GLsizei height))inspect;

@end
