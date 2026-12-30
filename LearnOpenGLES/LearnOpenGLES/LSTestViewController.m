#import "LSTestViewController.h"
#import "LSBaseDisplayLinkView.h"
#import "LSLesson.h"

@implementation LSTestViewController {
    LSLesson *_lesson;
    NSArray<LSLesson *> *_lessons;
    NSArray<NSLayoutConstraint *> *_stacked;
    NSArray<NSLayoutConstraint *> *_sideBySide;
}

- (instancetype)initWithLesson:(LSLesson *)lesson
{
    if ((self = [super initWithNibName:nil bundle:nil])) {
        _lesson = lesson;
        _lessons = [LSLesson.chapters valueForKeyPath:@"@unionOfArrays.self"];
        self.title = [NSString stringWithFormat:@"%02ld  %@", (long)lesson.number, lesson.title];
        self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    }
    return self;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.systemBackgroundColor;
    _openGLView = [[_lesson.viewClass alloc] initWithFrame:CGRectZero];
    _openGLView.accessibilityIdentifier = NSStringFromClass(_lesson.viewClass);
    _openGLView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:_openGLView];

    UIScrollView *notes = [UIScrollView new];
    notes.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:notes];
    UILabel *topic = [UILabel new];
    topic.text = _lesson.topic;
    topic.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
    UILabel *body = [UILabel new];
    body.text = _lesson.note;
    body.textColor = UIColor.secondaryLabelColor;
    body.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
    for (UILabel *label in @[topic, body]) {
        label.numberOfLines = 0;
        label.adjustsFontForContentSizeCategory = YES;
    }
    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[topic, body]];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 8;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [stack addArrangedSubview:[self lessonNavigation]];
    [notes addSubview:stack];

    [stack setCustomSpacing:20 afterView:body];
    if (NSProcessInfo.processInfo.isiOSAppOnMac) {
        UILabel *keys = [UILabel new];
        keys.font = [UIFont preferredFontForTextStyle:UIFontTextStyleFootnote];
        keys.adjustsFontForContentSizeCategory = YES;
        keys.numberOfLines = 0;
        keys.textColor = UIColor.secondaryLabelColor;
        keys.text = _openGLView.animated ? @"← → 翻课　空格 暂停或继续　Esc 返回目录"
                                        : @"← → 翻课　Esc 返回目录";
        [stack addArrangedSubview:keys];
    }

    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [_openGLView.heightAnchor constraintEqualToAnchor:_openGLView.widthAnchor],
        [stack.widthAnchor constraintEqualToAnchor:notes.frameLayoutGuide.widthAnchor],
        [stack.topAnchor constraintEqualToAnchor:notes.contentLayoutGuide.topAnchor],
        [stack.leadingAnchor constraintEqualToAnchor:notes.contentLayoutGuide.leadingAnchor],
        [stack.trailingAnchor constraintEqualToAnchor:notes.contentLayoutGuide.trailingAnchor],
        [stack.bottomAnchor constraintEqualToAnchor:notes.contentLayoutGuide.bottomAnchor constant:-16],
    ]];

    NSLayoutConstraint *fill = [_openGLView.widthAnchor constraintEqualToAnchor:safe.widthAnchor];
    fill.priority = UILayoutPriorityDefaultHigh;
    _stacked = @[
        [_openGLView.topAnchor constraintEqualToAnchor:safe.topAnchor],
        [_openGLView.centerXAnchor constraintEqualToAnchor:safe.centerXAnchor],
        [_openGLView.heightAnchor constraintLessThanOrEqualToAnchor:safe.heightAnchor multiplier:0.74],
        fill,
        [notes.topAnchor constraintEqualToAnchor:_openGLView.bottomAnchor constant:16],
        [notes.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor],
        [notes.leadingAnchor constraintEqualToAnchor:self.view.readableContentGuide.leadingAnchor],
        [notes.trailingAnchor constraintEqualToAnchor:self.view.readableContentGuide.trailingAnchor],
    ];

    // 画布始终是正方形。宽窗口里让整组内容居中，文字过长时只滚动讲解区。
    UILayoutGuide *columns = [UILayoutGuide new];
    [self.view addLayoutGuide:columns];
    NSLayoutConstraint *size = [_openGLView.heightAnchor constraintEqualToAnchor:safe.heightAnchor constant:-40];
    size.priority = UILayoutPriorityDefaultHigh;
    NSLayoutConstraint *textWidth = [notes.widthAnchor constraintEqualToAnchor:safe.widthAnchor multiplier:0.3];
    textWidth.priority = UILayoutPriorityDefaultHigh + 1;
    NSLayoutConstraint *textHeight = [notes.heightAnchor constraintEqualToAnchor:stack.heightAnchor constant:16];
    textHeight.priority = UILayoutPriorityDefaultLow;
    _sideBySide = @[
        [columns.centerXAnchor constraintEqualToAnchor:safe.centerXAnchor],
        [columns.widthAnchor constraintLessThanOrEqualToAnchor:safe.widthAnchor constant:-48],
        [columns.topAnchor constraintEqualToAnchor:_openGLView.topAnchor],
        [columns.bottomAnchor constraintEqualToAnchor:_openGLView.bottomAnchor],
        [_openGLView.leadingAnchor constraintEqualToAnchor:columns.leadingAnchor],
        [_openGLView.centerYAnchor constraintEqualToAnchor:safe.centerYAnchor],
        [notes.leadingAnchor constraintEqualToAnchor:_openGLView.trailingAnchor constant:28],
        [notes.trailingAnchor constraintEqualToAnchor:columns.trailingAnchor],
        [notes.centerYAnchor constraintEqualToAnchor:safe.centerYAnchor],
        [notes.widthAnchor constraintGreaterThanOrEqualToConstant:288],
        [notes.widthAnchor constraintLessThanOrEqualToConstant:420],
        [notes.heightAnchor constraintLessThanOrEqualToAnchor:safe.heightAnchor constant:-40],
        textWidth, size, textHeight,
    ];
    [NSLayoutConstraint activateConstraints:_stacked];
    if (_openGLView.animated) [self updatePlaybackButton];
}

- (void)viewWillLayoutSubviews
{
    [super viewWillLayoutSubviews];
    CGSize area = UIEdgeInsetsInsetRect(self.view.bounds, self.view.safeAreaInsets).size;
    BOOL wide = area.width >= 760 && area.width > area.height && area.height >= 280;
    if (wide == _sideBySide.firstObject.active) return;
    [NSLayoutConstraint deactivateConstraints:wide ? _stacked : _sideBySide];
    [NSLayoutConstraint activateConstraints:wide ? _sideBySide : _stacked];
}

- (UIView *)lessonNavigation
{
    UIStackView *row = [UIStackView new];
    row.distribution = UIStackViewDistributionFillEqually;
    row.spacing = 12;
    for (NSInteger delta = -1; delta <= 1; delta += 2) {
        UIButtonConfiguration *config = UIButtonConfiguration.tintedButtonConfiguration;
        config.title = delta < 0 ? @"上一课" : @"下一课";
        UIButton *button = [UIButton buttonWithConfiguration:config primaryAction:nil];
        button.enabled = [self lessonAtOffset:delta] != nil;
        button.accessibilityIdentifier = delta < 0 ? @"previousLesson" : @"nextLesson";
        [button addTarget:self action:delta < 0 ? @selector(previousLesson:) : @selector(nextLesson:)
         forControlEvents:UIControlEventTouchUpInside];
        [row addArrangedSubview:button];
    }
    return row;
}

- (LSLesson *)lessonAtOffset:(NSInteger)offset
{
    NSInteger index = _lesson.number - 1 + offset;
    return index >= 0 && index < (NSInteger)_lessons.count ? _lessons[index] : nil;
}

- (void)showLessonAtOffset:(NSInteger)offset
{
    LSLesson *lesson = [self lessonAtOffset:offset];
    UINavigationController *nav = self.navigationController;
    if (!lesson || nav.topViewController != self || nav.transitionCoordinator) return;
    // 替换当前页，避免连续切换时保留之前各课的 EAGLContext。
    NSMutableArray *pages = [nav.viewControllers mutableCopy];
    pages[pages.count - 1] = [[LSTestViewController alloc] initWithLesson:lesson];
    [nav setViewControllers:pages animated:NO];
}

- (void)previousLesson:(id)sender { [self showLessonAtOffset:-1]; }
- (void)nextLesson:(id)sender { [self showLessonAtOffset:1]; }

- (void)backToCatalog:(id)sender
{
    [self.navigationController popToRootViewControllerAnimated:NO];
}

- (NSArray<UIKeyCommand *> *)keyCommands
{
    NSMutableArray *keys = [NSMutableArray array];
    void (^add)(NSString *, NSString *, SEL) = ^(NSString *input, NSString *title, SEL action) {
        UIKeyCommand *key = [UIKeyCommand keyCommandWithInput:input modifierFlags:0 action:action];
        key.title = title;
        key.wantsPriorityOverSystemBehavior = YES;
        [keys addObject:key];
    };
    if ([self lessonAtOffset:-1]) add(UIKeyInputLeftArrow, @"上一课", @selector(previousLesson:));
    if ([self lessonAtOffset:1]) add(UIKeyInputRightArrow, @"下一课", @selector(nextLesson:));
    if (_openGLView.animated) add(@" ", @"暂停或继续", @selector(togglePlayback:));
    add(UIKeyInputEscape, @"返回目录", @selector(backToCatalog:));
    return keys;
}

- (void)updatePlaybackButton
{
    NSString *title = _openGLView.isPaused ? @"继续" : @"暂停";
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:title
        style:UIBarButtonItemStylePlain target:self action:@selector(togglePlayback:)];
}

- (void)togglePlayback:(id)sender
{
    _openGLView.paused = !_openGLView.isPaused;
    [self updatePlaybackButton];
}

@end
