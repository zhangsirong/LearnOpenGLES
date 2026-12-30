#import "LSBatch.h"
#import <CoreText/CoreText.h>

typedef struct {
    float x, y, u, v, r, g, b, a;
} LSQuadVertex;

@implementation LSBatch {
    GLuint _texture, _program, _vao, _vbo;
    NSMutableData *_vertices;
}

- (instancetype)initWithView:(LSLabView *)view texture:(GLuint)texture {
    if ((self = [super init])) {
        _texture = texture;
        _vertices = [NSMutableData data];
        _program = [view shader:@"Batch" fragment:@"Batch"];
        glGenVertexArrays(1, &_vao);
        glBindVertexArray(_vao);
        glGenBuffers(1, &_vbo);
        glBindBuffer(GL_ARRAY_BUFFER, _vbo);
        for (int i = 0; i < 2; i++) {
            glEnableVertexAttribArray(i);
            glVertexAttribPointer(i, 4, GL_FLOAT, GL_FALSE, sizeof(LSQuadVertex),
                                  (void *)(i * 4 * sizeof(float)));
        }
        glBindVertexArray(0);
    }
    return self;
}

- (void)quad:(CGRect)r uv:(CGRect)uv tint:(GLKVector3)c alpha:(float)a {
    static const int dx[] = {0, 1, 1, 0, 1, 0}, dy[] = {0, 0, 1, 0, 1, 1};
    LSQuadVertex v[6];
    for (int i = 0; i < 6; i++) {
        v[i] = (LSQuadVertex){r.origin.x + r.size.width * dx[i],
                              r.origin.y + r.size.height * dy[i],
                              uv.origin.x + uv.size.width * dx[i],
                              uv.origin.y + uv.size.height * dy[i],
                              c.x,
                              c.y,
                              c.z,
                              a};
    }
    [_vertices appendBytes:v length:sizeof(v)];
}

- (void)flush {
    if (!_vertices.length)
        return;
    glUseProgram(_program);
    glBindVertexArray(_vao);
    glBindBuffer(GL_ARRAY_BUFFER, _vbo);
    glBufferData(GL_ARRAY_BUFFER, _vertices.length, _vertices.bytes, GL_STREAM_DRAW);
    LSBind(_program, "atlas", 0, GL_TEXTURE_2D, _texture);
    glEnable(GL_BLEND);
    glBlendFuncSeparate(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA, GL_ONE, GL_ONE_MINUS_SRC_ALPHA);
    glDrawArrays(GL_TRIANGLES, 0, (GLsizei)(_vertices.length / sizeof(LSQuadVertex)));
    glDisable(GL_BLEND);
    glBindVertexArray(0);
    _vertices.length = 0;
}

@end

@implementation LSFont {
    CGSize _advance[96];
}

- (instancetype)initWithView:(LSLabView *)view {
    GLuint texture;
    glGenTextures(1, &texture);
    if ((self = [super initWithView:view texture:texture])) {
        CTFontRef font = CTFontCreateWithName(CFSTR("Menlo-Bold"), 48, NULL);
        CGColorSpaceRef gray = CGColorSpaceCreateDeviceGray();
        CGContextRef ctx =
            CGBitmapContextCreate(NULL, 16 * 48, 6 * 72, 8, 16 * 48, gray, (CGBitmapInfo)kCGImageAlphaNone);
        // 单通道图集只记录字形覆盖率。关闭屏幕字体增粗，保留灰度抗锯齿。
        CGContextSetShouldSmoothFonts(ctx, false);
        CGContextSetGrayFillColor(ctx, 1, 1);
        for (int i = 0; i < 95; i++) {
            UniChar code = i + 32;
            CGGlyph glyph;
            CTFontGetGlyphsForCharacters(font, &code, &glyph, 1);
            CTFontGetAdvancesForGlyphs(font, kCTFontOrientationHorizontal, &glyph, &_advance[i], 1);
            CGPoint pos = CGPointMake((i % 16) * 48 + 6, (i / 16) * 72 + 18);
            CTFontDrawGlyphs(font, &glyph, &pos, 1, ctx);
        }
        glBindTexture(GL_TEXTURE_2D, texture);
        glTexImage2D(GL_TEXTURE_2D, 0, GL_R8, 16 * 48, 6 * 72, 0, GL_RED, GL_UNSIGNED_BYTE,
                     CGBitmapContextGetData(ctx));
        LSTextureParameters(GL_TEXTURE_2D, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_SWIZZLE_A, GL_RED);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_SWIZZLE_R, GL_ONE);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_SWIZZLE_G, GL_ONE);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_SWIZZLE_B, GL_ONE);
        CGContextRelease(ctx);
        CGColorSpaceRelease(gray);
        CFRelease(font);
    }
    return self;
}

- (void)text:(NSString *)string at:(CGPoint)p size:(float)size tint:(GLKVector3)tint {
    for (NSUInteger j = 0; j < string.length; j++) {
        int i = [string characterAtIndex:j] - 32;
        if (i < 0 || i >= 95)
            i = '?' - 32;
        CGRect region = CGRectMake(i % 16 / 16., 1 - i / 16 / 6., 1. / 16, -1. / 6);
        [self quad:CGRectMake(p.x - size / 8, p.y - size * .375, size, 1.5 * size)
                uv:region
              tint:tint
             alpha:1];
        p.x += _advance[i].width * size / 48;
    }
}

@end
