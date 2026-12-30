#import "LSBaseDisplayLinkView.h"

// 新章节统一使用 GLSL ES 3.00。位置、法线、颜色分别占属性 0、1、2。
typedef struct {
    GLKVector3 position, normal, color;
} LSVertex;

typedef struct {
    GLuint vao;
    GLsizei count;
} LSMesh;

typedef struct {
    GLuint fbo, color[3], depth;
    GLsizei size;
} LSTarget;

static inline GLKVector3 V(float x, float y, float z) {
    return GLKVector3Make(x, y, z);
}

static inline void scalar(GLuint p, const char *name, float v) {
    glUniform1f(glGetUniformLocation(p, name), v);
}

static inline void vector(GLuint p, const char *name, GLKVector3 v) {
    glUniform3fv(glGetUniformLocation(p, name), 1, v.v);
}

static inline void matrix(GLuint p, const char *name, GLKMatrix4 m) {
    glUniformMatrix4fv(glGetUniformLocation(p, name), 1, GL_FALSE, m.m);
}

void LSBind(GLuint program, const char *name, int unit, GLenum type, GLuint texture);
void LSTextureParameters(GLenum type, GLint filter);
void LSUseTarget(LSTarget target);
void LSQuad(void);
void LSBackground(float r, float g, float b);
GLKMatrix4 LSCamera(GLKVector3 eye, GLKVector3 aim);
GLKMatrix4 LSTransform(GLKVector3 position, GLKVector3 scale, float angle);
LSMesh LSUpload(const LSVertex *vertices, size_t vertexCount, const GLuint *indices, size_t count);
LSMesh LSBoxMesh(void);
LSMesh LSFloorMesh(void);
void LSDraw(LSMesh mesh, GLuint program, GLKMatrix4 model, GLKVector3 tint);

@interface LSLabView : LSBaseDisplayLinkView
- (GLuint)shader:(NSString *)vertex fragment:(NSString *)fragment;
- (GLuint)screenShader:(NSString *)fragment;
- (LSTarget)target:(GLsizei)size colors:(int)count format:(GLenum)format depth:(BOOL)depth;
- (BOOL)checkTarget;
@end
