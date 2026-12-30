#import <UIKit/UIKit.h>
@class LSLesson, LSBaseDisplayLinkView;

@interface LSTestViewController : UIViewController
@property (nonatomic, readonly) LSBaseDisplayLinkView *openGLView;
- (instancetype)initWithLesson:(LSLesson *)lesson;
@end
