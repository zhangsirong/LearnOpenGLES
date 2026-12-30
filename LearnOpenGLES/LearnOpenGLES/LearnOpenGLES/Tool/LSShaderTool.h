#import <Foundation/Foundation.h>
#import <OpenGLES/ES3/gl.h>

@interface LSShaderTool : NSObject

/// 失败时返回 0，同时给出文件名和驱动的完整日志。
+ (GLuint)programWithVertex:(NSString *)vertex fragment:(NSString *)fragment error:(NSString **)error;

@end
