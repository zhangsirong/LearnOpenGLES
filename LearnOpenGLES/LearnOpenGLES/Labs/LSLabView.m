#import "LSLabView.h"

void LSBind(GLuint p, const char *name, int unit, GLenum type, GLuint texture) {
    glActiveTexture(GL_TEXTURE0 + unit);
    glBindTexture(type, texture);
    glUniform1i(glGetUniformLocation(p, name), unit);
}

void LSTextureParameters(GLenum type, GLint filter) {
    glTexParameteri(type, GL_TEXTURE_MIN_FILTER, filter);
    glTexParameteri(type, GL_TEXTURE_MAG_FILTER, filter);
    glTexParameteri(type, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(type, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
}

void LSUseTarget(LSTarget t) {
    glBindFramebuffer(GL_FRAMEBUFFER, t.fbo);
    glViewport(0, 0, t.size, t.size);
}

void LSQuad(void) {
    glBindVertexArray(0);
    glDrawArrays(GL_TRIANGLES, 0, 3);
}

void LSBackground(float r, float g, float b) {
    glClearColor(r, g, b, 1);
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
}

GLKMatrix4 LSCamera(GLKVector3 eye, GLKVector3 aim) {
    GLKMatrix4 view = GLKMatrix4MakeLookAt(eye.x, eye.y, eye.z, aim.x, aim.y, aim.z, 0, 1, 0);
    return GLKMatrix4Multiply(GLKMatrix4MakePerspective(M_PI_4, 1, 0.1, 40), view);
}

GLKMatrix4 LSTransform(GLKVector3 pos, GLKVector3 scale, float angle) {
    GLKMatrix4 m = GLKMatrix4MakeTranslation(pos.x, pos.y, pos.z);
    return GLKMatrix4ScaleWithVector3(GLKMatrix4RotateY(m, angle), scale);
}

LSMesh LSUpload(const LSVertex *vertices, size_t vertexCount, const GLuint *indices, size_t count) {
    LSMesh mesh = {.count = (GLsizei)count};
    GLuint vbo, ebo;
    glGenVertexArrays(1, &mesh.vao);
    glBindVertexArray(mesh.vao);
    glGenBuffers(1, &vbo);
    glBindBuffer(GL_ARRAY_BUFFER, vbo);
    glBufferData(GL_ARRAY_BUFFER, vertexCount * sizeof(LSVertex), vertices, GL_STATIC_DRAW);
    for (int i = 0; i < 3; i++) {
        glEnableVertexAttribArray(i);
        glVertexAttribPointer(i, 3, GL_FLOAT, GL_FALSE, sizeof(LSVertex), (void *)(i * sizeof(GLKVector3)));
    }
    glGenBuffers(1, &ebo);
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, ebo);
    glBufferData(GL_ELEMENT_ARRAY_BUFFER, count * sizeof(GLuint), indices, GL_STATIC_DRAW);
    glBindVertexArray(0);
    return mesh;
}

LSMesh LSBoxMesh(void) {
    // 每个面四个顶点。令切线和副切线的叉积始终朝外，保证逆时针正面。
    LSVertex v[24];
    GLuint idx[36];
    for (int face = 0; face < 6; face++) {
        GLKVector3 n = V(0, 0, 0), u = V(0, 0, 0);
        n.v[face / 2] = face % 2 ? 1 : -1;
        u.v[(face / 2 + 1) % 3] = 1;
        GLKVector3 b = GLKVector3CrossProduct(n, u);
        for (int i = 0; i < 4; i++) {
            GLKVector3 pos = GLKVector3Add(n, GLKVector3MultiplyScalar(u, (i == 1 || i == 2) ? 1 : -1));
            pos = GLKVector3Add(pos, GLKVector3MultiplyScalar(b, i >= 2 ? 1 : -1));
            v[face * 4 + i] = (LSVertex){pos, n, V(1, 1, 1)};
        }
        const int quad[] = {0, 1, 2, 0, 2, 3};
        for (int i = 0; i < 6; i++)
            idx[face * 6 + i] = face * 4 + quad[i];
    }
    return LSUpload(v, 24, idx, 36);
}

// 地面横跨视锥。按单位网格划分，避免两块大三角形跨过近裁剪面。
// 每个顶点都在 y=0，只有朝上的法线。
LSMesh LSFloorMesh(void) {
    LSVertex v[13 * 13];
    GLuint idx[12 * 12 * 6];
    int count = 0;
    for (int z = 0; z <= 12; z++) {
        for (int x = 0; x <= 12; x++) {
            GLuint i = z * 13 + x;
            v[i] = (LSVertex){V(x - 6, 0, z - 6), V(0, 1, 0), V(1, 1, 1)};
            if (z == 12 || x == 12) continue;
            GLuint cell[] = {i, i + 13, i + 1, i + 1, i + 13, i + 14};
            memcpy(idx + count, cell, sizeof(cell));
            count += 6;
        }
    }
    return LSUpload(v, 13 * 13, idx, count);
}

void LSDraw(LSMesh mesh, GLuint p, GLKMatrix4 model, GLKVector3 tint) {
    matrix(p, "model", model);
    vector(p, "tint", tint);
    glBindVertexArray(mesh.vao);
    glDrawElements(GL_TRIANGLES, mesh.count, GL_UNSIGNED_INT, 0);
}

@implementation LSLabView

- (GLuint)shader:(NSString *)v fragment:(NSString *)f {
    return [self programWithVertex:[@"Shaders/" stringByAppendingString:v]
                          fragment:[@"Shaders/" stringByAppendingString:f]];
}

- (GLuint)screenShader:(NSString *)f {
    return [self shader:@"Screen" fragment:f];
}

- (BOOL)checkTarget {
    GLenum status = glCheckFramebufferStatus(GL_FRAMEBUFFER);
    if (status != GL_FRAMEBUFFER_COMPLETE)
        [self fail:[NSString stringWithFormat:@"离屏帧缓冲不完整 0x%x", status]];
    return status == GL_FRAMEBUFFER_COMPLETE;
}

- (LSTarget)target:(GLsizei)size colors:(int)count format:(GLenum)format depth:(BOOL)depth {
    LSTarget t = {.size = size};
    if (count < 1 || count > 3 || size <= 0) {
        [self fail:@"无效的渲染目标尺寸或附件数"];
        return t;
    }
    glGenFramebuffers(1, &t.fbo);
    glBindFramebuffer(GL_FRAMEBUFFER, t.fbo);
    GLenum attachments[] = {GL_COLOR_ATTACHMENT0, GL_COLOR_ATTACHMENT1, GL_COLOR_ATTACHMENT2};
    glGenTextures(count, t.color);
    for (int i = 0; i < count; i++) {
        glBindTexture(GL_TEXTURE_2D, t.color[i]);
        glTexStorage2D(GL_TEXTURE_2D, 1, format, size, size);
        LSTextureParameters(GL_TEXTURE_2D, count > 1 ? GL_NEAREST : GL_LINEAR);
        glFramebufferTexture2D(GL_FRAMEBUFFER, attachments[i], GL_TEXTURE_2D, t.color[i], 0);
    }
    glDrawBuffers(count, attachments);
    if (depth) {
        glGenRenderbuffers(1, &t.depth);
        glBindRenderbuffer(GL_RENDERBUFFER, t.depth);
        glRenderbufferStorage(GL_RENDERBUFFER, GL_DEPTH_COMPONENT24, size, size);
        glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, GL_RENDERBUFFER, t.depth);
    }
    [self checkTarget];
    glBindFramebuffer(GL_FRAMEBUFFER, 0);
    return t;
}

@end
