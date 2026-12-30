#import <UIKit/UIKit.h>

typedef NS_ENUM(NSInteger, LSStage) {
    LSStart,
    LSLoop,
    LSSprites,
    LSLevels,
    LSBall,
    LSDetect,
    LSResolve,
    LSTrail,
    LSPost,
    LSPower,
    LSSound,
    LSHUD,
    LSFinal
};
typedef NS_OPTIONS(NSUInteger, LSEvent) { LSBounce = 1, LSCollect = 2 };

typedef struct {
    CGPoint position;
    CGVector drift;
    float remaining;
} LSParticle;

enum { LSParticleCount = 40 };

static const CGFloat LSBallRadius = .023;
@interface LSOrbitGame : NSObject
@property(nonatomic, readonly) LSStage stage;
@property(nonatomic, readonly) NSInteger level, lives;
@property(nonatomic, readonly) BOOL won, finished;
@property(nonatomic, readonly) NSArray<NSValue *> *centers;
@property(nonatomic, readonly) NSIndexSet *lit;
@property(nonatomic, readonly) const LSParticle *particles;
@property(nonatomic, readonly) CGFloat halfWidth;
@property(nonatomic, readonly) CGPoint chip;
@property(nonatomic, readonly) CGFloat boost;
@property(nonatomic) CGFloat pilot;
@property(nonatomic) CGPoint ball;
@property(nonatomic) CGVector velocity;
- (instancetype)initWithStage:(LSStage)stage;
- (void)restart;
- (void)nextLayout;
- (LSEvent)step;
@end
