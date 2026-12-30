#import "LSLabs.h"
@implementation LSBlinnView {
    GLuint _p;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    _p = [self screenShader:@"Gloss"];
}

- (void)drawAtTime:(NSTimeInterval)t {
    glUseProgram(_p);
    scalar(_p, "time", t);
    LSQuad();
}

@end

@implementation LSGammaView {
    GLuint _p;
}

- (void)prepareGL {
    _p = [self screenShader:@"Gamma"];
}

- (void)drawAtTime:(NSTimeInterval)t {
    glUseProgram(_p);
    LSQuad();
}

@end

// 高度场的中心差分给出切线空间法线，A 通道保留原始高度。
static float heightAt(int x, int y) {
    float u = ((x + 256 + ((y + 256) / 32 % 2) * 32) % 64) - 31.5f, v = (y + 256) % 32 - 15.5f;
    float edge = fminf(32 - fabsf(u), 16 - fabsf(v));
    return fminf(1, fmaxf(0, (edge - 1) / 4)) * (.9f + .036f * cosf(u) * sinf(v * .6f));
}

static GLuint brickMap(void) {
    GLubyte data[128 * 128 * 4];
    for (int y = 0; y < 128; y++)
        for (int x = 0; x < 128; x++) {
            GLKVector3 n = GLKVector3Normalize(
                V(heightAt(x - 1, y) - heightAt(x + 1, y), heightAt(x, y - 1) - heightAt(x, y + 1), .45));
            int index = 4 * (128 * y + x);
            for (int c = 0; c < 3; c++)
                data[index + c] = 127.5 * (n.v[c] + 1);
            data[index + 3] = 255 * heightAt(x, y);
        }
    GLuint tex;
    glGenTextures(1, &tex);
    glBindTexture(GL_TEXTURE_2D, tex);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, 128, 128, 0, GL_RGBA, GL_UNSIGNED_BYTE, data);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    return tex;
}

static void wall(GLuint p, GLuint tex, float time, BOOL parallax) {
    glUseProgram(p);
    LSBind(p, "brick", 0, GL_TEXTURE_2D, tex);
    scalar(p, "time", time);
    scalar(p, "parallax", parallax);
    LSQuad();
}

@implementation LSNormalView {
    GLuint _p, _map;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    _p = [self screenShader:@"Brick"];
    _map = brickMap();
}

- (void)drawAtTime:(NSTimeInterval)t {
    wall(_p, _map, t, NO);
}

@end
@implementation LSParallaxView {
    GLuint _p, _map;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    _p = [self screenShader:@"Brick"];
    _map = brickMap();
}

- (void)drawAtTime:(NSTimeInterval)t {
    wall(_p, _map, t, YES);
}

@end
