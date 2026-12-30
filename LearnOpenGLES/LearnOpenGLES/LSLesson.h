#import <Foundation/Foundation.h>

@interface LSLesson : NSObject
@property (nonatomic, readonly) Class viewClass;
@property (nonatomic, readonly) NSString *title;
@property (nonatomic, readonly) NSString *topic;
@property (nonatomic, readonly) NSString *note;
@property (nonatomic, readonly) NSInteger number;
@property (nonatomic, readonly) NSString *previewName;

+ (NSArray<NSArray<LSLesson *> *> *)chapters;
+ (NSArray<NSString *> *)chapterNames;
@end
