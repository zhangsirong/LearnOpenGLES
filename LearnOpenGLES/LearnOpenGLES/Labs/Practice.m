#import "LSLabs.h"
#import "LSBatch.h"

@implementation LSDebugView {
    LSFont *_font;
    GLuint _p;
    LSMesh _box;
    GLenum _valid, _invalid;
}

- (void)prepareGL {
    glEnable(GL_DEPTH_TEST);
    _valid = glGetError();
    glEnable(0xFFFF); // 本课唯一故意引入的错误。在紧邻调用处读取一次。
    _invalid = glGetError();
    if (_valid != GL_NO_ERROR || _invalid != GL_INVALID_ENUM) {
        [self fail:@"预期捕获 GL_INVALID_ENUM"];
        return;
    }
    _p = [self shader:@"Solid" fragment:@"Solid"];
    _box = LSBoxMesh();
    _font = [[LSFont alloc] initWithView:self];
}

- (void)drawAtTime:(NSTimeInterval)t {
    LSBackground(.045, .076, .15);
    glEnable(GL_DEPTH_TEST);
    glUseProgram(_p);
    matrix(_p, "vp", LSCamera(V(2, 1.9, 4), V(0, .52, 0)));
    LSDraw(_box, _p, LSTransform(V(0, -.11, 0), V(.59, .59, .59), -.19), V(.19, .74, .96));
    glDisable(GL_DEPTH_TEST);
    [_font text:@"DEPTH TEST" at:CGPointMake(.08, .87) size:.047 tint:V(.72, .84, .98)];
    [_font text:@"BAD ENUM" at:CGPointMake(.57, .87) size:.047 tint:V(.72, .84, .98)];
    [_font text:[NSString stringWithFormat:@"0x%04X", _valid]
             at:CGPointMake(.08, .74)
           size:.089
           tint:V(.25, .93, .64)];
    [_font text:[NSString stringWithFormat:@"0x%04X", _invalid]
             at:CGPointMake(.57, .74)
           size:.089
           tint:V(1, .42, .26)];
    [_font flush];
    glEnable(GL_DEPTH_TEST);
}

@end

@implementation LSTextView {
    LSFont *_font;
}

- (void)prepareGL {
    _font = [[LSFont alloc] initWithView:self];
}

- (void)drawAtTime:(NSTimeInterval)t {
    LSBackground(.036, .072, .14);
    [_font text:@"01 / GLYPH ATLAS" at:CGPointMake(.08, .84) size:.05 tint:V(.42, .91, .84)];
    [_font text:@"Aa" at:CGPointMake(.056, .43) size:.43 tint:V(.92, .95, 1)];
    [_font text:@"Gg" at:CGPointMake(.6, .43) size:.24 tint:V(1, .66, .21)];
    [_font text:@"OpenGL ES 3.0" at:CGPointMake(.08, .23) size:.102 tint:V(.36, .79, 1)];
    [_font text:@"0123456789  + - * /" at:CGPointMake(.08, .095) size:.057 tint:V(.76, .84, .98)];
    [_font flush];
}

@end
