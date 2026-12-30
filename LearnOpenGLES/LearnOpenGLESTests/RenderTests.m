#import <XCTest/XCTest.h>
#import "LSLesson.h"
#import "LSFrustum.h"
#import "LSOrbitView.h"
#import "LSShaderTool.h"
#import "RootViewController.h"
#import "LS3DCubeView.h"
#import "LSTestViewController.h"
#import "LSCubeView.h"
#import "LSFlexableMixTextureView.h"

typedef struct { uint8_t r, g, b, a; } Pixel;
static const int side = 320;

static BOOL nearColor(Pixel a, Pixel b)
{
    return abs(a.r - b.r) <= 4 && abs(a.g - b.g) <= 4 && abs(a.b - b.b) <= 4;
}

static NSUInteger differences(NSData *a, NSData *b)
{
    const Pixel *left = a.bytes, *right = b.bytes;
    NSUInteger count = 0;
    for (NSUInteger i = 0; i < MIN(a.length, b.length) / sizeof(Pixel); i++) {
        if (!nearColor(left[i], right[i])) count++;
    }
    return count;
}

@interface RenderTests : XCTestCase
@end

@implementation RenderTests

- (UIWindow *)appWindow
{
    for (UIWindowScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (scene.activationState == UISceneActivationStateForegroundActive) return scene.keyWindow;
    }
    return nil;
}

- (NSData *)frame:(LSBaseDisplayLinkView *)view at:(NSTimeInterval)time
{
    __block NSMutableData *pixels;
    [view renderAtTime:time inspect:^(GLsizei width, GLsizei height) {
        XCTAssertEqual(width, side);
        XCTAssertEqual(height, side);
        if (width != side || height != side) return;
        XCTAssertEqual(glCheckFramebufferStatus(GL_FRAMEBUFFER), (GLenum)GL_FRAMEBUFFER_COMPLETE);
        pixels = [NSMutableData dataWithLength:width * height * sizeof(Pixel)];
        // 测试在多个独立上下文间切换。仅在取样时等待 GPU 完成本帧的命令。
        glFinish();
        glReadPixels(0, 0, width, height, GL_RGBA, GL_UNSIGNED_BYTE, pixels.mutableBytes);
    }];
    XCTAssertNil(view.renderError, @"%@ %@", view.class, view.renderError);
    if (!view.renderError) XCTAssertNotNil(pixels, @"%@ 没有输出画面", view.class);
    return pixels;
}

- (void)attach:(NSData *)data lesson:(LSLesson *)lesson
{
    // glReadPixels 的第一行在左下角，PNG 的第一行在左上角。
    size_t stride = side * sizeof(Pixel);
    NSMutableData *topDown = [NSMutableData dataWithLength:data.length];
    for (int y = 0; y < side; y++) {
        memcpy((uint8_t *)topDown.mutableBytes + y * stride, (uint8_t *)data.bytes + (side - 1 - y) * stride, stride);
    }
    CGColorSpaceRef rgb = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(topDown.mutableBytes, side, side, 8, stride, rgb,
                                                (CGBitmapInfo)kCGImageAlphaNoneSkipLast | kCGBitmapByteOrder32Big);
    CGImageRef image = CGBitmapContextCreateImage(context);
    NSData *png = UIImagePNGRepresentation([UIImage imageWithCGImage:image]);
    XCTAttachment *attachment = [XCTAttachment attachmentWithData:png uniformTypeIdentifier:@"public.png"];
    attachment.name = [NSString stringWithFormat:@"%02ld-%@.png", (long)lesson.number, NSStringFromClass(lesson.viewClass)];
    attachment.lifetime = XCTAttachmentLifetimeKeepAlways;
    [self addAttachment:attachment];
    CGImageRelease(image);
    CGContextRelease(context);
    CGColorSpaceRelease(rgb);
}

// 与人工核对过的目录图比较。对边缘抗锯齿、插值和驱动舍入保留容差。
- (void)compareFrame:(NSData *)frame lesson:(LSLesson *)lesson
{
    UIImage *reference = [UIImage imageNamed:lesson.previewName];
    XCTAssertNotNil(reference);
    if (!reference) return;
    XCTAssertEqual(CGImageGetWidth(reference.CGImage), (size_t)side);
    XCTAssertEqual(CGImageGetHeight(reference.CGImage), (size_t)side);

    NSMutableData *expected = [NSMutableData dataWithLength:frame.length];
    CGColorSpaceRef rgb = CGColorSpaceCreateDeviceRGB();
    CGContextRef ctx = CGBitmapContextCreate(expected.mutableBytes, side, side, 8, side * sizeof(Pixel),
                                            rgb, (CGBitmapInfo)kCGImageAlphaNoneSkipLast | kCGBitmapByteOrder32Big);
    CGContextTranslateCTM(ctx, 0, side);
    CGContextScaleCTM(ctx, 1, -1);
    CGContextDrawImage(ctx, CGRectMake(0, 0, side, side), reference.CGImage);
    CGContextRelease(ctx);
    CGColorSpaceRelease(rgb);

    const Pixel *a = frame.bytes, *b = expected.bytes;
    NSUInteger changed = 0;
    int first = -1;
    for (int i = 0; i < side * side; i++) {
        if (MAX(MAX(abs(a[i].r - b[i].r), abs(a[i].g - b[i].g)), abs(a[i].b - b[i].b)) > 20) {
            if (first < 0) first = i;
            changed++;
        }
    }
    XCTAssertLessThan(changed, side * side * 0.015, @"%@ 与 %@ 差异过大，首个差异坐标 (%d, %d)",
                      lesson.title, lesson.previewName, first % side, first / side);
}

- (void)verify:(NSInteger)number
{
    NSArray *lessons = [LSLesson.chapters valueForKeyPath:@"@unionOfArrays.self"];
    XCTAssertGreaterThanOrEqual(lessons.count, (NSUInteger)number);
    if (number > lessons.count) return;
    LSLesson *lesson = lessons[number - 1];
    XCTAssertEqual(lesson.number, number);
    UIWindow *window = self.appWindow;
    XCTAssertNotNil(window);
    if (!window) return;
    LSTestViewController *detail = [[LSTestViewController alloc] initWithLesson:lesson];
    detail.view.frame = CGRectMake(0, 0, side, 600);
    [window addSubview:detail.view];
    [detail.view layoutIfNeeded];
    LSBaseDisplayLinkView *view = detail.openGLView;
    XCTAssertEqual(view.class, lesson.viewClass);
    view.paused = YES;
    view.contentScaleFactor = 1;
    @try {
        NSData *frame = [self frame:view at:0.38];
        if (!frame) return;
        [self attach:frame lesson:lesson];
        [self compareFrame:frame lesson:lesson];
        const Pixel *pixels = frame.bytes;
        Pixel green = { 0, 104, 55 }, teal = { 51, 77, 77 }, dark = { 26, 26, 26 }, sand = { 191, 133, 77 };
        Pixel bg = number <= 6 ? green : number <= 22 ? teal : number <= 26 ? dark : sand;
        NSUInteger foreground = 0, orange = 0, yellow = 0;
        for (int i = 0; i < side * side; ++i) {
            Pixel p = pixels[i];
            if (!nearColor(p, bg)) foreground++;
            if (nearColor(p, (Pixel){255, 128, 51})) orange++;
            if (nearColor(p, (Pixel){255, 255, 0})) yellow++;
        }
        if (number >= 28) {
            // 新章节有天空盒和全屏后处理，不能假定画面有固定的背景色。
            NSUInteger different = 0;
            for (int j = 1; j < side * side; j++) {
                if (!nearColor(pixels[j], pixels[0])) different++;
            }
            XCTAssertGreaterThan(different, 500u, @"%@ 画面接近纯色", lesson.title);
        } else if (number == 1) {
            XCTAssertEqual(foreground, 0u);
        } else {
            XCTAssertGreaterThan(foreground, side * side / 100);
            XCTAssertLessThan(foreground, side * side * 0.95);
        }
        if (number == 2) XCTAssertEqualWithAccuracy(orange, side * side / 8, side);
        if (number == 3 || number == 4) XCTAssertEqualWithAccuracy(orange, side * side / 4, side);
        if (number == 5) {
            XCTAssertGreaterThan(orange, 100u);
            XCTAssertGreaterThan(yellow, 4000u);
        }
        if (number == 7) {
            XCTAssertGreaterThan(pixels[90 * side + 95].g, 190);
            XCTAssertGreaterThan(pixels[90 * side + 225].r, 190);
            XCTAssertGreaterThan(pixels[220 * side + 160].b, 190);
        }
        if (view.animated) {
            XCTAssertGreaterThan(differences(frame, [self frame:view at:1.2]), 120u, @"%@ 动画无变化", lesson.title);
        }
        if (number == 31) {
            // 两个箱子在屏幕中央相交。左侧按绘制顺序，右侧按深度选择可见面。
            Pixel left = pixels[159 * side + 135], right = pixels[159 * side + 185];
            XCTAssertGreaterThan(left.b, left.r);
            XCTAssertGreaterThan(right.r, right.b);
            // 正面的亮度高于背面。仅检查颜色主分量无法发现背面穿透。
            XCTAssertGreaterThan(pixels[90 * side + 185].r, 130);
            XCTAssertGreaterThan(pixels[220 * side + 185].b, 180);
            XCTAssertEqual(differences(frame, [self frame:view at:1.2]), 0u);
        }
        if (number == 34) {
            // 上、下两个面分别跨过左、右分界，重复绘制时也必须完整。
            XCTAssertGreaterThan(pixels[238 * side + 125].g, 180);
            XCTAssertGreaterThan(pixels[80 * side + 180].b, 95);
            XCTAssertEqual(differences(frame, [self frame:view at:1.2]), 0u);
        }
        // 同一场景左右两组使用反向提交顺序。加权透明应消除顺序造成的差异。
        if (number == 71 || number == 72) {
            NSUInteger changed = 0;
            for (int y = 0; y < side; y++) for (int x = 0; x < side / 2; x++) {
                int i = y * side + x;
                if (!nearColor(pixels[i], pixels[i + side / 2])) changed++;
            }
            if (number == 71) XCTAssertGreaterThan(changed, 3000u);
            if (number == 72) XCTAssertLessThan(changed, 80u);
        }
        if (number >= 58 && number <= 70) {
            LSOrbitView *orbit = (LSOrbitView *)view;
            XCTAssertNotNil(orbit.game);
            XCTAssertEqual(orbit.gestureRecognizers.count, 2u);
            XCTAssertEqual(orbit.stage, number - 58);
            XCTAssertFalse(orbit.soundEnabled);
            orbit.paused = NO;
            if (number == 61) {
                [orbit tap];
                XCTAssertEqual(orbit.game.level, 1);
                XCTAssertGreaterThan(differences(frame, [self frame:view at:1.2]), 2000u);
                [orbit tap];
                XCTAssertEqual(orbit.game.level, 0);
            } else {
                [orbit moveTo:.22];
                XCTAssertEqualWithAccuracy(orbit.game.pilot, .22, .001);
                if (number >= 68) {
                    [orbit tap];
                    XCTAssertTrue(orbit.soundEnabled);
                    [orbit tap];
                    XCTAssertFalse(orbit.soundEnabled);
                }
            }
            orbit.paused = YES;
        }
        if (number == 11) {
            UISlider *slider = ((LSFlexableMixTextureView *)view).slider;
            slider.value = 0;
            [slider sendActionsForControlEvents:UIControlEventValueChanged];
            NSData *wood = [self frame:view at:0];
            slider.value = 1;
            [slider sendActionsForControlEvents:UIControlEventValueChanged];
            XCTAssertGreaterThan(differences(wood, [self frame:view at:0]), 15000u);
        }
        if (number == 17 || (number >= 23 && number <= 27)) {
            LSCubeView *scene = (LSCubeView *)view;
            XCTAssertEqual(scene.gestureRecognizers.count, 2u);
            UIPanGestureRecognizer *pan = nil;
            for (UIGestureRecognizer *gesture in scene.gestureRecognizers) {
                if ([gesture isKindOfClass:UIPanGestureRecognizer.class]) pan = (UIPanGestureRecognizer *)gesture;
            }
            XCTAssertEqual(pan.allowedScrollTypesMask, UIScrollTypeMaskAll);
            [scene moveCameraBy:CGPointMake(55, 32)];
            XCTAssertGreaterThan(differences(frame, [self frame:scene at:0.38]), 500u);
            [scene resetCamera];
            XCTAssertEqual(scene.cameraPosition.x, 0);
            XCTAssertEqual(scene.cameraPosition.y, 0);
            XCTAssertEqual(scene.cameraPosition.z, 3);
            XCTAssertEqual(differences(frame, [self frame:scene at:0.38]), 0u);
        }
    } @finally {
        [detail.view removeFromSuperview];
    }
}

- (void)testCatalog
{
    XCTAssertEqual(LSLesson.chapterNames.count, LSLesson.chapters.count);
    NSArray *lessons = [LSLesson.chapters valueForKeyPath:@"@unionOfArrays.self"];
    XCTAssertEqual(lessons.count, 82u);
    NSMutableSet *classes = [NSMutableSet set];
    for (LSLesson *lesson in lessons) {
        XCTAssertTrue([lesson.viewClass isSubclassOfClass:LSBaseDisplayLinkView.class]);
        [classes addObject:lesson.viewClass];
    }
    XCTAssertEqual(classes.count, lessons.count);
}

- (void)testMenuNavigationAndPause
{
    UINavigationController *nav = (UINavigationController *)self.appWindow.rootViewController;
    [nav popToRootViewControllerAnimated:NO];
    RootViewController *catalog = (RootViewController *)nav.topViewController;
    XCTAssertTrue([catalog isKindOfClass:RootViewController.class]);
    XCTAssertEqual(catalog.tableView.numberOfSections, (NSInteger)LSLesson.chapters.count);
    for (NSInteger chapter = 0; chapter < catalog.tableView.numberOfSections; chapter++) {
        XCTAssertEqual([catalog.tableView numberOfRowsInSection:chapter], (NSInteger)LSLesson.chapters[chapter].count);
    }

    NSIndexPath *path = [NSIndexPath indexPathForRow:1 inSection:2];
    [catalog tableView:catalog.tableView didSelectRowAtIndexPath:path];
    NSPredicate *settled = [NSPredicate predicateWithBlock:^BOOL(UINavigationController *controller, NSDictionary *bindings) {
        return !controller.transitionCoordinator && [controller.topViewController isKindOfClass:LSTestViewController.class];
    }];
    [self expectationForPredicate:settled evaluatedWithObject:nav handler:nil];
    [self waitForExpectationsWithTimeout:5 handler:nil];
    LSTestViewController *detail = (LSTestViewController *)nav.topViewController;
    [detail.view layoutIfNeeded];
    XCTAssertTrue([detail.openGLView isKindOfClass:LS3DCubeView.class]);
    XCTAssertNil(detail.openGLView.renderError);
    for (NSNumber *paused in @[@YES, @NO]) {
        UIBarButtonItem *button = detail.navigationItem.rightBarButtonItem;
        XCTAssertNotNil(button);
        if (!button) break;
        [UIApplication.sharedApplication sendAction:button.action to:button.target from:button forEvent:nil];
        XCTAssertEqual(detail.openGLView.isPaused, paused.boolValue);
    }
    NSTimeInterval before = detail.openGLView.elapsedTime;
    NSPredicate *playing = [NSPredicate predicateWithBlock:^BOOL(LSBaseDisplayLinkView *view, NSDictionary *bindings) {
        return view.elapsedTime > before;
    }];
    [self expectationForPredicate:playing evaluatedWithObject:detail.openGLView handler:nil];
    [self waitForExpectationsWithTimeout:5 handler:nil];
    XCTAssertNil(detail.openGLView.renderError);
    [nav popViewControllerAnimated:NO];
    XCTAssertEqual(nav.topViewController, catalog);
}

- (void)testResizeAndRelease
{
    __weak LS3DCubeView *released;
    @autoreleasepool {
        UIWindow *window = self.appWindow;
        LS3DCubeView *view = [[LS3DCubeView alloc] initWithFrame:CGRectMake(0, 0, 200, 200)];
        released = view;
        [window addSubview:view];
        view.contentScaleFactor = 1;
        [view redraw];
        view.frame = CGRectMake(0, 0, 240, 180);
        __block BOOL inspected = NO;
        [view renderAtTime:0.38 inspect:^(GLsizei width, GLsizei height) {
            inspected = YES;
            XCTAssertEqual(width, 240);
            XCTAssertEqual(height, 180);
            GLint viewport[4];
            glGetIntegerv(GL_VIEWPORT, viewport);
            XCTAssertEqual(viewport[0], 30);
            XCTAssertEqual(viewport[1], 0);
            XCTAssertEqual(viewport[2], 180);
            XCTAssertEqual(viewport[3], 180);
            XCTAssertTrue(glIsEnabled(GL_DEPTH_TEST));
            XCTAssertEqual(glCheckFramebufferStatus(GL_FRAMEBUFFER), (GLenum)GL_FRAMEBUFFER_COMPLETE);
        }];
        XCTAssertTrue(inspected);
        XCTAssertNil(view.renderError);
        [view removeFromSuperview];
    }
    XCTAssertNil(released, @"移出窗口后 CADisplayLink 不应继续持有示例");
}

- (void)testMissingShader
{
    NSString *error = nil;
    GLuint program = [LSShaderTool programWithVertex:@"Missing" fragment:@"Triangle" error:&error];
    XCTAssertEqual(program, 0u);
    XCTAssertTrue([error containsString:@"Missing.vsh"]);
}

- (void)testOrbitDetectionAndReflection
{
    for (NSNumber *stage in @[@(LSDetect), @(LSResolve)]) {
        LSOrbitGame *game = [[LSOrbitGame alloc] initWithStage:stage.integerValue];
        game.ball = CGPointMake(.5, .422);
        game.velocity = CGVectorMake(0, .72);
        LSEvent event = [game step];
        XCTAssertEqual(game.lit.count, 1u);
        if (game.stage == LSDetect) {
            XCTAssertEqual(event, 0u);
            XCTAssertGreaterThan(game.velocity.dy, 0);
            for (int i = 0; i < 20; i++) [game step];
            XCTAssertEqual(game.lit.count, 0u);
        } else {
            XCTAssertEqual(event, LSBounce);
            XCTAssertLessThan(game.velocity.dy, 0);
            XCTAssertEqualWithAccuracy(game.ball.y, .424, .0001);
            XCTAssertEqualWithAccuracy(hypot(game.velocity.dx, game.velocity.dy), .72, .0001);
        }
    }
}

- (void)testOrbitPowerAndPaddle
{
    LSOrbitGame *game = [[LSOrbitGame alloc] initWithStage:LSPower];
    CGFloat width = game.halfWidth;
    game.pilot = game.chip.x;
    game.velocity = CGVectorMake(0, 0);
    LSEvent event = 0;
    for (int i = 0; i < 160; i++) event |= [game step];
    XCTAssertTrue(event & LSCollect);
    XCTAssertGreaterThan(game.halfWidth, width);
    for (int i = 0; i < 600; i++) [game step];
    XCTAssertEqualWithAccuracy(game.halfWidth, width, .001);
    game.ball = CGPointMake(game.pilot - .08, .133);
    game.velocity = CGVectorMake(0, -.72);
    XCTAssertTrue([game step] & LSBounce);
    XCTAssertGreaterThan(game.velocity.dy, 0);
    XCTAssertLessThan(game.velocity.dx, 0);
}

- (void)testOrbitLevelsAndRestart
{
    LSOrbitGame *game = [[LSOrbitGame alloc] initWithStage:LSFinal];
    for (NSInteger level = 0; level <= 1; level++) {
        XCTAssertEqual(game.level, level);
        XCTAssertFalse(game.finished);
        XCTAssertEqual(game.lit.count, 0u);
        NSArray<NSValue *> *centers = game.centers;
        XCTAssertEqual(centers.count, level ? 16u : 15u);
        for (NSValue *value in centers) {
            CGPoint p = value.CGPointValue;
            game.ball = CGPointMake(p.x, p.y - .05);
            game.velocity = CGVectorMake(0, .72);
            XCTAssertTrue([game step] & LSBounce);
        }
    }
    XCTAssertTrue(game.won);
    XCTAssertTrue(game.finished);
    [game restart];
    for (int i = 0; i < 3; i++) {
        game.ball = CGPointMake(.06, -.022);
        game.velocity = CGVectorMake(0, -.72);
        [game step];
        XCTAssertEqual(game.lives, 2 - i);
    }
    XCTAssertTrue(game.finished);
    XCTAssertFalse(game.won);
    [game restart];
    XCTAssertEqual(game.level, 0);
    XCTAssertEqual(game.lives, 3);
    XCTAssertFalse(game.finished);
}

- (void)testFrustumBoundaries
{
    GLKMatrix4 clip = GLKMatrix4Identity;
    XCTAssertTrue(LSSphereVisible(clip, V(0,0,0), .2));
    for (int i = 0; i < 3; i++) for (int sign = -1; sign <= 1; sign += 2) {
        GLKVector3 center = V(0,0,0);
        center.v[i] = sign * 1.125;
        XCTAssertTrue(LSSphereVisible(clip, center, .125));
        XCTAssertFalse(LSSphereVisible(clip, center, .12));
    }
    GLKMatrix4 projection = GLKMatrix4MakePerspective(M_PI_2, 1, 1, 10);
    XCTAssertTrue(LSSphereVisible(projection, V(0,0,-4), .1));
    XCTAssertFalse(LSSphereVisible(projection, V(0,0,4), .1));
    XCTAssertFalse(LSSphereVisible(projection, V(0,0,-11), .1));
}

- (UIButton *)buttonNamed:(NSString *)name inView:(UIView *)view
{
    if ([view isKindOfClass:UIButton.class] && [view.accessibilityIdentifier isEqualToString:name]) {
        return (UIButton *)view;
    }
    for (UIView *child in view.subviews) {
        UIButton *button = [self buttonNamed:name inView:child];
        if (button) return button;
    }
    return nil;
}

- (void)testLessonLayoutAcrossWindowSizes
{
    NSArray<LSLesson *> *lessons = [LSLesson.chapters valueForKeyPath:@"@unionOfArrays.self"];
    LSTestViewController *detail = [[LSTestViewController alloc] initWithLesson:lessons[13]];
    detail.view.frame = CGRectMake(0, 0, 360, 700);
    [self.appWindow addSubview:detail.view];
    @try {
        detail.openGLView.paused = YES;
        UIButton *next = [self buttonNamed:@"nextLesson" inView:detail.view];
        XCTAssertNotNil(next);
        BOOL sawColumns = NO, sawStack = NO;
        for (NSValue *size in @[[NSValue valueWithCGSize:CGSizeMake(360, 700)],
                                [NSValue valueWithCGSize:CGSizeMake(1100, 640)],
                                [NSValue valueWithCGSize:CGSizeMake(820, 540)],
                                [NSValue valueWithCGSize:CGSizeMake(736, 540)],
                                [NSValue valueWithCGSize:CGSizeMake(360, 700)]]) {
            detail.view.frame = (CGRect){CGPointZero, size.CGSizeValue};
            [detail.view layoutIfNeeded];
            // 横屏也可能因安全区不足而上下排列，例如 820 点宽的视图只有 736 点可用。
            CGRect safe = detail.view.safeAreaLayoutGuide.layoutFrame;
            CGRect canvas = detail.openGLView.frame;
            CGRect button = [next convertRect:next.bounds toView:detail.view];
            XCTAssertEqualWithAccuracy(canvas.size.width, canvas.size.height, .5);
            XCTAssertGreaterThanOrEqual(canvas.size.width, 300);
            XCTAssertTrue(CGRectContainsRect(CGRectInset(safe, -.5, -.5), canvas));
            if (safe.size.width >= 760 && safe.size.width > safe.size.height) {
                sawColumns = YES;
                XCTAssertGreaterThan(CGRectGetMinX(button), CGRectGetMaxX(canvas));
                XCTAssertTrue(CGRectContainsRect(safe, button));
            } else {
                sawStack = YES;
                XCTAssertGreaterThan(CGRectGetMinY(button), CGRectGetMaxY(canvas));
            }
            XCTAssertTrue(detail.openGLView.isPaused);
            XCTAssertNil(detail.openGLView.renderError);
        }
        XCTAssertTrue(sawColumns && sawStack);
    } @finally {
        [detail.view removeFromSuperview];
    }
}

- (UIKeyCommand *)key:(NSString *)input inLesson:(UIViewController *)detail
{
    for (UIKeyCommand *key in detail.keyCommands) {
        if ([key.input isEqualToString:input] && !key.modifierFlags) return key;
    }
    return nil;
}

- (void)testLessonKeyboardShortcuts
{
    UINavigationController *nav = (UINavigationController *)self.appWindow.rootViewController;
    [nav popToRootViewControllerAnimated:NO];
    NSArray<LSLesson *> *lessons = [LSLesson.chapters valueForKeyPath:@"@unionOfArrays.self"];
    LSTestViewController *detail = [[LSTestViewController alloc] initWithLesson:lessons[13]];
    [nav pushViewController:detail animated:NO];
    [detail.view layoutIfNeeded];
    void (^press)(NSString *) = ^(NSString *input) {
        UIKeyCommand *key = [self key:input inLesson:nav.topViewController];
        XCTAssertNotNil(key, @"缺少快捷键 %@", input);
        if (key) XCTAssertTrue([UIApplication.sharedApplication sendAction:key.action
                to:nav.topViewController from:key forEvent:nil]);
    };
    press(@" ");
    XCTAssertTrue(detail.openGLView.isPaused);
    press(@" ");
    XCTAssertFalse(detail.openGLView.isPaused);
    press(UIKeyInputRightArrow);
    XCTAssertEqualObjects(nav.topViewController.title, @"15  多个立方体");
    XCTAssertEqual(nav.viewControllers.count, 2u);
    press(UIKeyInputLeftArrow);
    XCTAssertEqualObjects(nav.topViewController.title, detail.title);
    press(UIKeyInputEscape);
    XCTAssertEqual(nav.topViewController, nav.viewControllers.firstObject);
    LSTestViewController *first = [[LSTestViewController alloc] initWithLesson:lessons.firstObject];
    LSTestViewController *last = [[LSTestViewController alloc] initWithLesson:lessons.lastObject];
    XCTAssertNil([self key:@" " inLesson:first]);
    XCTAssertNil([self key:UIKeyInputLeftArrow inLesson:first]);
    XCTAssertNil([self key:UIKeyInputRightArrow inLesson:last]);
    [nav popToRootViewControllerAnimated:NO];
}

- (void)testChapterBoundaryNavigation
{
    UINavigationController *nav = (UINavigationController *)self.appWindow.rootViewController;
    [nav popToRootViewControllerAnimated:NO];
    XCTAssertEqual(nav.topViewController.navigationItem.rightBarButtonItem.menu.children.count,
                   LSLesson.chapters.count);
    NSArray<LSLesson *> *lessons = [LSLesson.chapters valueForKeyPath:@"@unionOfArrays.self"];
    LSTestViewController *detail = [[LSTestViewController alloc] initWithLesson:lessons[26]];
    [nav pushViewController:detail animated:NO];
    UIButton *next = [self buttonNamed:@"nextLesson" inView:detail.view];
    XCTAssertNotNil(next);
    [next sendActionsForControlEvents:UIControlEventTouchUpInside];
    LSTestViewController *current = (LSTestViewController *)nav.topViewController;
    [current.view layoutIfNeeded];
    XCTAssertEqual(nav.viewControllers.count, 2u);
    XCTAssertEqual(current.openGLView.class, lessons[27].viewClass);
    UIButton *back = [self buttonNamed:@"previousLesson" inView:current.view];
    [back sendActionsForControlEvents:UIControlEventTouchUpInside];
    XCTAssertEqualObjects(nav.topViewController.title, detail.title);
    [nav popToRootViewControllerAnimated:NO];
}

- (void)test01_First { [self verify:1]; }
- (void)test02_Triangle { [self verify:2]; }
- (void)test03_Rectangle { [self verify:3]; }
- (void)test04_RectangleIndex { [self verify:4]; }
- (void)test05_TwoTriangle { [self verify:5]; }
- (void)test06_AnimationColor { [self verify:6]; }
- (void)test07_GradientTriangle { [self verify:7]; }
- (void)test08_SampleTexture { [self verify:8]; }
- (void)test09_BlendTexture { [self verify:9]; }
- (void)test10_FourFaceTexture { [self verify:10]; }
- (void)test11_FlexableMixTexture { [self verify:11]; }
- (void)test12_SampleTransformation { [self verify:12]; }
- (void)test13_3DCoordinate { [self verify:13]; }
- (void)test14_3DCube { [self verify:14]; }
- (void)test15_More3DCube { [self verify:15]; }
- (void)test16_3DCubeCamera { [self verify:16]; }
- (void)test17_MoveCamera { [self verify:17]; }
- (void)test18_ColorScene { [self verify:18]; }
- (void)test19_BaseLighting { [self verify:19]; }
- (void)test20_Material { [self verify:20]; }
- (void)test21_LightingMap { [self verify:21]; }
- (void)test22_LightingText { [self verify:22]; }
- (void)test23_DirectionalLight { [self verify:23]; }
- (void)test24_PointLight { [self verify:24]; }
- (void)test25_FlashLight { [self verify:25]; }
- (void)test26_MultiLight { [self verify:26]; }
- (void)test27_MultipleLight { [self verify:27]; }

- (void)test28_Import { [self verify:28]; }
- (void)test29_Mesh { [self verify:29]; }
- (void)test30_Model { [self verify:30]; }
- (void)test31_Depth { [self verify:31]; }
- (void)test32_Stencil { [self verify:32]; }
- (void)test33_Blend { [self verify:33]; }
- (void)test34_Cull { [self verify:34]; }
- (void)test35_Frame { [self verify:35]; }
- (void)test36_Sky { [self verify:36]; }
- (void)test37_Buffer { [self verify:37]; }
- (void)test38_Uniform { [self verify:38]; }
- (void)test39_Geometry { [self verify:39]; }
- (void)test40_Instance { [self verify:40]; }
- (void)test41_MSAA { [self verify:41]; }
- (void)test42_Blinn { [self verify:42]; }
- (void)test43_Gamma { [self verify:43]; }
- (void)test44_Shadow { [self verify:44]; }
- (void)test45_PointShadow { [self verify:45]; }
- (void)test46_Normal { [self verify:46]; }
- (void)test47_Parallax { [self verify:47]; }
- (void)test48_HDR { [self verify:48]; }
- (void)test49_Bloom { [self verify:49]; }
- (void)test50_Deferred { [self verify:50]; }
- (void)test51_SSAO { [self verify:51]; }
- (void)test52_MaterialGrid { [self verify:52]; }
- (void)test53_Cook { [self verify:53]; }
- (void)test54_Irradiance { [self verify:54]; }
- (void)test55_Specular { [self verify:55]; }
- (void)test56_Debug { [self verify:56]; }
- (void)test57_Text { [self verify:57]; }
- (void)test58_Intro { [self verify:58]; }
- (void)test59_Setup { [self verify:59]; }
- (void)test60_Sprites { [self verify:60]; }
- (void)test61_Levels { [self verify:61]; }
- (void)test62_Ball { [self verify:62]; }
- (void)test63_Detect { [self verify:63]; }
- (void)test64_Resolve { [self verify:64]; }
- (void)test65_Particles { [self verify:65]; }
- (void)test66_Post { [self verify:66]; }
- (void)test67_Power { [self verify:67]; }
- (void)test68_Sound { [self verify:68]; }
- (void)test69_HUD { [self verify:69]; }
- (void)test70_Final { [self verify:70]; }
- (void)test71_Order { [self verify:71]; }
- (void)test72_Weighted { [self verify:72]; }
- (void)test73_Skin { [self verify:73]; }
- (void)test74_Cascade { [self verify:74]; }
- (void)test75_Graph { [self verify:75]; }
- (void)test76_Frustum { [self verify:76]; }
- (void)test77_Height { [self verify:77]; }
- (void)test78_Tess { [self verify:78]; }
- (void)test79_DSA { [self verify:79]; }
- (void)test80_Compute { [self verify:80]; }
- (void)test81_Pyramid { [self verify:81]; }
- (void)test82_Area { [self verify:82]; }

@end
