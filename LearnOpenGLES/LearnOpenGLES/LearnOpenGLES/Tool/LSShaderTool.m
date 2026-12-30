#import "LSShaderTool.h"

@implementation LSShaderTool

+ (GLuint)compile:(NSString *)name type:(GLenum)type error:(NSString **)error
{
    NSString *file = [name stringByAppendingPathExtension:type == GL_VERTEX_SHADER ? @"vsh" : @"fsh"];
    NSURL *url = [NSBundle.mainBundle URLForResource:file withExtension:nil];
    NSError *readError = nil;
    NSString *source = url ? [NSString stringWithContentsOfURL:url encoding:NSUTF8StringEncoding error:&readError] : nil;
    if (!source.length) {
        *error = [NSString stringWithFormat:@"%@ 读取失败 %@", file, readError.localizedDescription ?: @"请检查 Copy Bundle Resources"];
        return 0;
    }

    GLuint shader = glCreateShader(type);
    const GLchar *text = source.UTF8String;
    glShaderSource(shader, 1, &text, NULL);
    glCompileShader(shader);
    GLint compiled = GL_FALSE;
    glGetShaderiv(shader, GL_COMPILE_STATUS, &compiled);
    if (!compiled) {
        GLint length = 0;
        glGetShaderiv(shader, GL_INFO_LOG_LENGTH, &length);
        NSMutableData *log = [NSMutableData dataWithLength:MAX(length, 1)];
        glGetShaderInfoLog(shader, length, NULL, log.mutableBytes);
        *error = [NSString stringWithFormat:@"%@ 编译失败\n%s", file, (const char *)log.bytes];
        glDeleteShader(shader);
        return 0;
    }
    return shader;
}

+ (GLuint)programWithVertex:(NSString *)vertex fragment:(NSString *)fragment error:(NSString **)error
{
    GLuint vs = [self compile:vertex type:GL_VERTEX_SHADER error:error];
    if (!vs) return 0;
    GLuint fs = [self compile:fragment type:GL_FRAGMENT_SHADER error:error];
    if (!fs) {
        glDeleteShader(vs);
        return 0;
    }

    GLuint program = glCreateProgram();
    glAttachShader(program, vs);
    glAttachShader(program, fs);
    // 入门示例和灯的 VAO 都把位置放在 0 号槽，必须在链接前指定。
    glBindAttribLocation(program, 0, "position");
    glLinkProgram(program);
    glDeleteShader(vs);
    glDeleteShader(fs);

    GLint linked = GL_FALSE;
    glGetProgramiv(program, GL_LINK_STATUS, &linked);
    if (!linked) {
        GLint length = 0;
        glGetProgramiv(program, GL_INFO_LOG_LENGTH, &length);
        NSMutableData *log = [NSMutableData dataWithLength:MAX(length, 1)];
        glGetProgramInfoLog(program, length, NULL, log.mutableBytes);
        *error = [NSString stringWithFormat:@"%@.vsh + %@.fsh 链接失败\n%s", vertex, fragment, (const char *)log.bytes];
        glDeleteProgram(program);
        return 0;
    }
    return program;
}

@end
