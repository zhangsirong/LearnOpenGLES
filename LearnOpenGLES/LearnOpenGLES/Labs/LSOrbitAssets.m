#import "LSOrbitAssets.h"

// 六格透明图集。图标坐标均在 [-1, 1] 内，使用程序绘制的轮廓和切面。
static GLKVector4 iconPixel(LSIcon icon, float x, float y) {
    float u = fabsf(x), v = fabsf(y), r = hypotf(x, y);
    float alpha = 0;
    GLKVector3 c = V(1, 1, 1);
    switch (icon) {
    case Star:
        alpha = fmaxf(0, 1 - r) * (1 - fminf(1, 5 * u * v));
        break;
    case Ship: {
        float fin = .7 - 2.2 * fabsf(u - .68f);
        alpha = y > -.64 + .32 * u && y < fmaxf(.94 - 1.85 * u, fin) && u < .98;
        c = y < -.28             ? V(.25, .49, .87)
            : u < .21 && y < .43 ? V(.09, .23, .52)
            : u > .56            ? V(1, .55, .24)
                                 : V(.86, .98, 1);
        if (u < .43 && u > .24 && y < -.56 && y > -.95) {
            c = V(.19, .88, 1);
            alpha = 1;
        }
        break;
    }
    case Beacon:
        alpha = u < .98 && v < .95 && u + v * .41 < 1.04;
        c = GLKVector3MultiplyScalar(c, y > .47 ? 1 : y < -.47 ? .49 : u + .24 * y > .6 ? .68 : .84);
        if (u + .54 * v < .27)
            c = V(1, 1, 1);
        break;
    case Orb:
        alpha = fminf(1, fmaxf(0, (1 - r) * 12));
        c = r > .82 ? V(1, .53, .12) : r > .62 ? V(1, .83, .4) : V(1, 1, .94);
        break;
    case Chip:
        alpha = u + v < 1.0;
        c = u < .12 || v < .12 ? V(1, 1, 1) : V(.08, .94, .49);
        break;
    case Square:
        alpha = 1;
        break;
    default:
        break;
    }
    return GLKVector4Make(c.x, c.y, c.z, alpha);
}

GLuint LSIconAtlas(void) {
    const int n = 64, w = IconCount * n;
    GLubyte *bytes = calloc(w * n, 4);
    for (int y = 0; y < n; y++)
        for (int x = 0; x < w; x++) {
            GLKVector4 pixel = iconPixel(x / n, (x % n + .5) / 32. - 1, (y + .5) / 32. - 1);
            for (int i = 0; i < 4; i++)
                bytes[(w * y + x) * 4 + i] = pixel.v[i] * 255;
        }
    GLuint atlas;
    glGenTextures(1, &atlas);
    glBindTexture(GL_TEXTURE_2D, atlas);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, w, n, 0, GL_RGBA, GL_UNSIGNED_BYTE, bytes);
    LSTextureParameters(GL_TEXTURE_2D, GL_LINEAR);
    free(bytes);
    return atlas;
}

// 生成单次短促撞击或拾取音，写入单声道 PCM WAV。保持系统的静音设置。
AVAudioPlayer *LSImpactSound(BOOL pickup) {
    const uint32_t samples = pickup ? 2800 : 1500, bytes = samples * 2;
    uint32_t header[] = {0x46464952, 36 + bytes, 0x45564157, 0x20746d66, 16,   0x00010001,
                         24000,      48000,      0x00100002, 0x61746164, bytes};
    NSMutableData *data = [NSMutableData dataWithLength:sizeof(header) + bytes];
    memcpy(data.mutableBytes, header, sizeof(header));
    int16_t *pcm = (int16_t *)((uint8_t *)data.mutableBytes + sizeof(header));
    for (int i = 0; i < samples; i++) {
        float t = i / 24000.f, frequency = pickup ? 730 + 2100 * t : 390 - 2400 * t;
        pcm[i] = 10000 * expf(-45 * t) * sinf(2 * M_PI * frequency * t);
    }
    return [[AVAudioPlayer alloc] initWithData:data error:nil];
}
