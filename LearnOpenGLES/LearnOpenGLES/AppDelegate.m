#import "AppDelegate.h"
#import "RootViewController.h"
#import "LSLesson.h"
#import "LSTestViewController.h"

@implementation AppDelegate
@end

@interface SceneDelegate : UIResponder <UIWindowSceneDelegate>
@property (nonatomic, strong) UIWindow *window;
@end

@implementation SceneDelegate

- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session
      options:(UISceneConnectionOptions *)connectionOptions
{
    self.window = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
    RootViewController *catalog = [[RootViewController alloc] init];
    self.window.rootViewController = [[UINavigationController alloc] initWithRootViewController:catalog];
    [self.window makeKeyAndVisible];
#if DEBUG
    // Xcode 的启动参数 -Lesson 14 可以直接调试指定示例。
    NSInteger number = [NSUserDefaults.standardUserDefaults integerForKey:@"Lesson"];
    for (NSArray<LSLesson *> *chapter in LSLesson.chapters) {
        for (LSLesson *lesson in chapter) {
            if (lesson.number == number) {
                LSTestViewController *detail = [[LSTestViewController alloc] initWithLesson:lesson];
                [catalog.navigationController pushViewController:detail animated:NO];
                return;
            }
        }
    }
#endif
}

@end
