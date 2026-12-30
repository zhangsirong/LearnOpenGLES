#import "LSLabView.h"
// 采用左下角为原点的单位正方形坐标，渲染文字和游戏精灵。
@interface LSBatch : NSObject
- (instancetype)initWithView:(LSLabView *)view texture:(GLuint)texture;
- (void)quad:(CGRect)rect uv:(CGRect)region tint:(GLKVector3)tint alpha:(float)opacity;
- (void)flush;
@end
@interface LSFont : LSBatch
- (instancetype)initWithView:(LSLabView *)view;
- (void)text:(NSString *)string at:(CGPoint)baseline size:(float)size tint:(GLKVector3)tint;
@end
