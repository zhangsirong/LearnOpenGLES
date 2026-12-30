#import <XCTest/XCTest.h>
#import "LSLesson.h"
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
    for (int i = 0; i < side * side; i++) {
        if (MAX(MAX(abs(a[i].r - b[i].r), abs(a[i].g - b[i].g)), abs(a[i].b - b[i].b)) > 20) changed++;
    }
    XCTAssertLessThan(changed, side * side * 0.015, @"%@ 与 %@ 差异过大", lesson.title, lesson.previewName);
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
        if (number == 1) {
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
        if (number == 11) {
            UISlider *slider = ((LSFlexableMixTextureView *)view).slider;
            slider.value = 0;
            [slider sendActionsForControlEvents:UIControlEventValueChanged];
            NSData *wood = [self frame:view at:0];
            slider.value = 1;
            [slider sendActionsForControlEvents:UIControlEventValueChanged];
            XCTAssertGreaterThan(differences(wood, [self frame:view at:0]), 15000u);
        }
        if (number == 17 || number >= 23) {
            LSCubeView *scene = (LSCubeView *)view;
            XCTAssertEqual(scene.gestureRecognizers.count, 2u);
            [scene moveCameraBy:CGPointMake(55, 32)];
            XCTAssertGreaterThan(differences(frame, [self frame:scene at:0.38]), 500u);
            [scene resetCamera];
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
    XCTAssertEqual(lessons.count, 27u);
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

@end
