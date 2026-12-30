#import "LSLabView.h"
#import "LSOrbitGame.h"

@interface LSOrbitView : LSLabView
@property(nonatomic, readonly) LSStage stage;
@property(nonatomic, readonly) LSOrbitGame *game;
@property(nonatomic, readonly) BOOL soundEnabled;
- (void)tap;
- (void)moveTo:(CGFloat)x;
@end
