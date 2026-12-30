#import "RootViewController.h"
#import "LSLesson.h"
#import "LSTestViewController.h"

@implementation RootViewController

- (instancetype)init
{
    return [super initWithStyle:UITableViewStyleInsetGrouped];
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.title = @"LearnOpenGL ES";
    self.navigationController.navigationBar.prefersLargeTitles = YES;
    self.navigationItem.backButtonDisplayMode = UINavigationItemBackButtonDisplayModeMinimal;
    NSMutableArray<UIAction *> *actions = [NSMutableArray array];
    __weak typeof(self) weakSelf = self;
    [LSLesson.chapterNames enumerateObjectsUsingBlock:^(NSString *name, NSUInteger chapter, BOOL *stop) {
        NSArray<LSLesson *> *lessons = LSLesson.chapters[chapter];
        NSString *title = [NSString stringWithFormat:@"%02ld–%02ld  %@", (long)lessons.firstObject.number,
                                                     (long)lessons.lastObject.number, name];
        [actions addObject:[UIAction actionWithTitle:title image:nil identifier:nil handler:^(UIAction *action) {
            NSIndexPath *first = [NSIndexPath indexPathForRow:0 inSection:chapter];
            [weakSelf.tableView scrollToRowAtIndexPath:first atScrollPosition:UITableViewScrollPositionTop animated:YES];
        }]];
    }];
    UIMenu *menu = [UIMenu menuWithTitle:@"跳转到章节" children:actions];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"章节" menu:menu];
    [self.tableView registerClass:UITableViewCell.class forCellReuseIdentifier:@"lesson"];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return LSLesson.chapters.count;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section
{
    return LSLesson.chapterNames[section];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return LSLesson.chapters[section].count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    LSLesson *lesson = LSLesson.chapters[indexPath.section][indexPath.row];
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"lesson" forIndexPath:indexPath];
    UIListContentConfiguration *content = UIListContentConfiguration.subtitleCellConfiguration;
    content.text = [NSString stringWithFormat:@"%02ld  %@", (long)lesson.number, lesson.title];
    content.image = [UIImage imageNamed:lesson.previewName];
    content.imageProperties.maximumSize = CGSizeMake(54, 54);
    content.imageProperties.cornerRadius = 9;
    content.secondaryText = lesson.topic;
    content.secondaryTextProperties.color = UIColor.secondaryLabelColor;
    content.textToSecondaryTextVerticalPadding = 4;
    cell.contentConfiguration = content;
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    cell.accessibilityIdentifier = NSStringFromClass(lesson.viewClass);
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)path
{
    LSLesson *lesson = LSLesson.chapters[path.section][path.row];
    LSTestViewController *detail = [[LSTestViewController alloc] initWithLesson:lesson];
    [self.navigationController pushViewController:detail animated:YES];
}

@end
