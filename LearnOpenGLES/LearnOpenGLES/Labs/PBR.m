#import "LSLabs.h"
#import "LSEnvironment.h"

// 低差异序列让少量样本也能覆盖半球。局部 z 轴与法线重合。
static GLKVector3 sampleDirection(int i, float roughness, BOOL diffuse) {
    float phi = i * 2.39996323f, u = (i + .5f) / 64;
    float a = roughness * roughness;
    float z = diffuse ? sqrtf(1 - u) : sqrtf((1 - u) / (1 + (a * a - 1) * u));
    float r = sqrtf(fmaxf(0, 1 - z * z));
    return V(cosf(phi) * r, sinf(phi) * r, z);
}

static GLKVector3 integrateSky(GLKVector3 n, GLKVector3 *directions, BOOL diffuse) {
    GLKVector3 up = fabsf(n.y) > .99 ? V(1, 0, 0) : V(0, 1, 0);
    GLKVector3 t = GLKVector3Normalize(GLKVector3CrossProduct(up, n)), b = GLKVector3CrossProduct(n, t);
    GLKVector3 sum = V(0, 0, 0);
    float weight = 0;
    for (int i = 0; i < 64; i++) {
        GLKVector3 s = directions[i];
        GLKVector3 ray = GLKVector3Add(GLKVector3MultiplyScalar(t, s.x), GLKVector3MultiplyScalar(b, s.y));
        ray = GLKVector3Add(ray, GLKVector3MultiplyScalar(n, s.z));
        // 漫反射直接用余弦加权方向。镜面预过滤假设 V=N，先采样半程向量，再反射。
        if (!diffuse)
            ray = GLKVector3Subtract(GLKVector3MultiplyScalar(ray, 2 * s.z), n);
        float w = diffuse ? 1 : fmaxf(0, GLKVector3DotProduct(n, ray));
        if (w > 0) {
            sum = GLKVector3Add(sum, GLKVector3MultiplyScalar(LSRadiance(ray), w));
            weight += w;
        }
    }
    return GLKVector3DivideScalar(sum, weight);
}

static GLuint convolve(BOOL diffuse) {
    GLuint sky;
    glGenTextures(1, &sky);
    glBindTexture(GL_TEXTURE_CUBE_MAP, sky);
    int base = diffuse ? 16 : 64, levels = diffuse ? 1 : 6;
    glTexStorage2D(GL_TEXTURE_CUBE_MAP, levels, GL_RGBA16F, base, base);
    GLKVector4 *pixels = malloc(base * base * sizeof(*pixels));
    for (int level = 0; level < levels; level++) {
        int n = base >> level;
        GLKVector3 directions[64];
        for (int j = 0; j < 64; j++)
            directions[j] = sampleDirection(j, level / 5.f, diffuse);
        for (int f = 0; f < 6; f++) {
            for (int y = 0; y < n; y++)
                for (int x = 0; x < n; x++) {
                    GLKVector3 d = LSDirection(f, (2 * x + 1.f) / n - 1, (2 * y + 1.f) / n - 1);
                    GLKVector3 c =
                        (!diffuse && !level) ? LSRadiance(d) : integrateSky(d, directions, diffuse);
                    pixels[y * n + x] = GLKVector4Make(c.x, c.y, c.z, 1);
                }
            glTexSubImage2D(GL_TEXTURE_CUBE_MAP_POSITIVE_X + f, level, 0, 0, n, n, GL_RGBA, GL_FLOAT, pixels);
        }
    }
    free(pixels);
    LSTextureParameters(GL_TEXTURE_CUBE_MAP, GL_LINEAR);
    if (!diffuse)
        glTexParameteri(GL_TEXTURE_CUBE_MAP, GL_TEXTURE_MIN_FILTER, GL_LINEAR_MIPMAP_LINEAR);
    return sky;
}

static float smith(float cosine, float k) {
    return cosine / (cosine * (1 - k) + k);
}

// 把 Schlick 的 Fresnel 拆成 F0 * A + B，两个系数只依赖 N·V 与粗糙度。
static GLuint integrationLUT(void) {
    GLKVector2 lut[64][64] = {0};
    for (int y = 0; y < 64; y++) {
        float roughness = (y + .5f) / 64, k = roughness * roughness * .5f;
        for (int x = 0; x < 64; x++) {
            float nv = (x + .5f) / 64;
            GLKVector3 v = V(sqrtf(1 - nv * nv), 0, nv);
            for (int i = 0; i < 64; i++) {
                GLKVector3 h = sampleDirection(i, roughness, NO);
                float vh = fmaxf(0, GLKVector3DotProduct(v, h)), nl = 2 * vh * h.z - nv;
                if (nl <= 0)
                    continue;
                float visibility = smith(nl, k) * smith(nv, k) * vh / (h.z * nv);
                float fc = powf(1 - vh, 5);
                lut[y][x].x += (1 - fc) * visibility / 64;
                lut[y][x].y += fc * visibility / 64;
            }
        }
    }
    GLuint tex;
    glGenTextures(1, &tex);
    glBindTexture(GL_TEXTURE_2D, tex);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RG16F, 64, 64, 0, GL_RG, GL_FLOAT, lut);
    LSTextureParameters(GL_TEXTURE_2D, GL_LINEAR);
    return tex;
}

@implementation LSMaterialGridView {
    GLuint _p;
}

- (void)prepareGL {
    _p = [self screenShader:@"BRDF"];
}

- (void)drawAtTime:(NSTimeInterval)t {
    glUseProgram(_p);
    LSQuad();
}

@end
@implementation LSCookView {
    GLuint _p;
}

- (BOOL)animated {
    return YES;
}

- (void)prepareGL {
    _p = [self screenShader:@"BRDF"];
}

- (void)drawAtTime:(NSTimeInterval)t {
    glUseProgram(_p);
    scalar(_p, "pairMode", 1);
    scalar(_p, "time", t);
    LSQuad();
}

@end
@implementation LSIrradianceView {
    GLuint _p, _sky, _diffuse;
}

- (void)prepareGL {
    _p = [self screenShader:@"IBL"];
    _sky = LSEnvironment();
    _diffuse = convolve(YES);
}

- (void)drawAtTime:(NSTimeInterval)t {
    glUseProgram(_p);
    LSBind(_p, "sky", 0, GL_TEXTURE_CUBE_MAP, _sky);
    LSBind(_p, "diffuseMap", 1, GL_TEXTURE_CUBE_MAP, _diffuse);
    glUniform1i(glGetUniformLocation(_p, "brdf"), 2);
    LSQuad();
}

@end
@implementation LSSpecularView {
    GLuint _p, _sky, _diffuse, _specular, _lut;
}

- (void)prepareGL {
    _p = [self screenShader:@"IBL"];
    _sky = LSEnvironment();
    _diffuse = convolve(YES);
    _specular = convolve(NO);
    _lut = integrationLUT();
}

- (void)drawAtTime:(NSTimeInterval)t {
    glUseProgram(_p);
    scalar(_p, "specular", 1);
    LSBind(_p, "sky", 0, GL_TEXTURE_CUBE_MAP, _sky);
    LSBind(_p, "diffuseMap", 1, GL_TEXTURE_CUBE_MAP, _diffuse);
    LSBind(_p, "brdf", 2, GL_TEXTURE_2D, _lut);
    LSBind(_p, "prefilter", 3, GL_TEXTURE_CUBE_MAP, _specular);
    LSQuad();
}

@end
