#import "LSEnvironment.h"

// 六个面的朝向和 OpenGL 立方体贴图取样约定一致。
GLKVector3 LSDirection(int face, float u, float v) {
    GLKVector3 faces[] = {V(1, -v, -u), V(-1, -v, u), V(u, 1, v), V(u, -1, -v), V(u, -v, 1), V(-u, -v, -1)};
    return GLKVector3Normalize(faces[face]);
}

GLKVector3 LSRadiance(GLKVector3 d) {
    float az = atan2f(d.x, d.z);
    float ridge = .09f + .05f * sinf(8 * az) + .027f * cosf(17 * az);
    if (d.y < -.1f) {
        float tile = fmodf(floorf(3 * d.x / d.y) + floorf(3 * d.z / d.y), 2);
        return tile == 0 ? V(.072, .13, .18) : V(.025, .047, .085);
    }
    if (d.y < ridge)
        return V(.13 + ridge, .08, .09);
    float h = powf(1 - d.y, 4);
    GLKVector3 c = GLKVector3Lerp(V(.065, .27, .75), V(2.8, .74, .21), h);
    float sun = powf(fmaxf(0, GLKVector3DotProduct(d, GLKVector3Normalize(V(-.4, .38, -1)))), 400);
    return GLKVector3Add(c, GLKVector3MultiplyScalar(V(18, 12, 6), sun));
}

GLuint LSEnvironment(void) {
    GLuint sky;
    glGenTextures(1, &sky);
    glBindTexture(GL_TEXTURE_CUBE_MAP, sky);
    const int n = 96;
    GLKVector4 *pixels = malloc(n * n * sizeof(*pixels));
    for (int f = 0; f < 6; f++) {
        for (int y = 0; y < n; y++)
            for (int x = 0; x < n; x++) {
                GLKVector3 c = LSRadiance(LSDirection(f, (2 * x + 1.f) / n - 1, (2 * y + 1.f) / n - 1));
                pixels[y * n + x] = GLKVector4Make(c.x, c.y, c.z, 1);
            }
        glTexImage2D(GL_TEXTURE_CUBE_MAP_POSITIVE_X + f, 0, GL_RGBA16F, n, n, 0, GL_RGBA, GL_FLOAT, pixels);
    }
    free(pixels);
    LSTextureParameters(GL_TEXTURE_CUBE_MAP, GL_LINEAR);
    return sky;
}
