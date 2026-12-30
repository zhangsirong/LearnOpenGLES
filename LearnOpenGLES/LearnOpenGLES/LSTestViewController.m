#import "LSTestViewController.h"
#import "LSBaseDisplayLinkView.h"
#import "LSLesson.h"

@implementation LSTestViewController {
    LSLesson *_lesson;
}

- (instancetype)initWithLesson:(LSLesson *)lesson
{
    if ((self = [super initWithNibName:nil bundle:nil])) {
        _lesson = lesson;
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
    [notes addSubview:stack];

    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    NSLayoutConstraint *fill = [_openGLView.widthAnchor constraintEqualToAnchor:safe.widthAnchor];
    fill.priority = UILayoutPriorityDefaultHigh;
    [NSLayoutConstraint activateConstraints:@[
        [_openGLView.topAnchor constraintEqualToAnchor:safe.topAnchor],
        [_openGLView.centerXAnchor constraintEqualToAnchor:safe.centerXAnchor],
        [_openGLView.heightAnchor constraintEqualToAnchor:_openGLView.widthAnchor],
        [_openGLView.heightAnchor constraintLessThanOrEqualToAnchor:safe.heightAnchor multiplier:0.74],
        fill,
        [notes.topAnchor constraintEqualToAnchor:_openGLView.bottomAnchor constant:16],
        [notes.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor],
        [notes.leadingAnchor constraintEqualToAnchor:self.view.layoutMarginsGuide.leadingAnchor],
        [notes.trailingAnchor constraintEqualToAnchor:self.view.layoutMarginsGuide.trailingAnchor],
        [stack.widthAnchor constraintEqualToAnchor:notes.frameLayoutGuide.widthAnchor],
        [stack.topAnchor constraintEqualToAnchor:notes.contentLayoutGuide.topAnchor],
        [stack.leadingAnchor constraintEqualToAnchor:notes.contentLayoutGuide.leadingAnchor],
        [stack.trailingAnchor constraintEqualToAnchor:notes.contentLayoutGuide.trailingAnchor],
        [stack.bottomAnchor constraintEqualToAnchor:notes.contentLayoutGuide.bottomAnchor constant:-16],
    ]];
    if (_openGLView.animated) [self updatePlaybackButton];
}

- (void)updatePlaybackButton
{
    NSString *title = _openGLView.isPaused ? @"继续" : @"暂停";
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:title
        style:UIBarButtonItemStylePlain target:self action:@selector(togglePlayback)];
}

- (void)togglePlayback
{
    _openGLView.paused = !_openGLView.isPaused;
    [self updatePlaybackButton];
}

@end
