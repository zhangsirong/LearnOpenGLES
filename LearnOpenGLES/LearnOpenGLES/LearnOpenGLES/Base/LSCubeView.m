#import "LSCubeView.h"

const GLKVector3 cubePositions[] = {
    { 0.0f,  0.0f,  0.0  },
    { 2.0f,  5.0f, -15.0 },
    {-1.5f, -2.2f, -2.5  },
    {-3.8f, -2.0f, -12.3 },
    { 2.4f, -0.4f, -3.5  },
    {-1.7f,  3.0f, -7.5  },
    { 1.3f, -2.0f, -2.5  },
    { 1.5f,  2.0f, -2.5  },
    { 1.5f,  0.2f, -1.5  },
    {-1.3f,  1.0f, -1.5f }
};

static const GLfloat vertices[] = {
    // ----位置--------    ------ 法线 -------  ----纹理----
    -0.5f, -0.5f, -0.5f,  0.0f,  0.0f, -1.0f,  0.0f, 0.0f,
    0.5f, -0.5f, -0.5f,  0.0f,  0.0f, -1.0f,  1.0f, 0.0f,
    0.5f,  0.5f, -0.5f,  0.0f,  0.0f, -1.0f,  1.0f, 1.0f,
    0.5f,  0.5f, -0.5f,  0.0f,  0.0f, -1.0f,  1.0f, 1.0f,
    -0.5f,  0.5f, -0.5f,  0.0f,  0.0f, -1.0f,  0.0f, 1.0f,
    -0.5f, -0.5f, -0.5f,  0.0f,  0.0f, -1.0f,  0.0f, 0.0f,

    -0.5f, -0.5f,  0.5f,  0.0f,  0.0f, 1.0f,   0.0f, 0.0f,
    0.5f, -0.5f,  0.5f,  0.0f,  0.0f, 1.0f,   1.0f, 0.0f,
    0.5f,  0.5f,  0.5f,  0.0f,  0.0f, 1.0f,   1.0f, 1.0f,
    0.5f,  0.5f,  0.5f,  0.0f,  0.0f, 1.0f,   1.0f, 1.0f,
    -0.5f,  0.5f,  0.5f,  0.0f,  0.0f, 1.0f,   0.0f, 1.0f,
    -0.5f, -0.5f,  0.5f,  0.0f,  0.0f, 1.0f,   0.0f, 0.0f,

    -0.5f,  0.5f,  0.5f, -1.0f,  0.0f,  0.0f,  1.0f, 0.0f,
    -0.5f,  0.5f, -0.5f, -1.0f,  0.0f,  0.0f,  1.0f, 1.0f,
    -0.5f, -0.5f, -0.5f, -1.0f,  0.0f,  0.0f,  0.0f, 1.0f,
    -0.5f, -0.5f, -0.5f, -1.0f,  0.0f,  0.0f,  0.0f, 1.0f,
    -0.5f, -0.5f,  0.5f, -1.0f,  0.0f,  0.0f,  0.0f, 0.0f,
    -0.5f,  0.5f,  0.5f, -1.0f,  0.0f,  0.0f,  1.0f, 0.0f,

    0.5f,  0.5f,  0.5f,  1.0f,  0.0f,  0.0f,  1.0f, 0.0f,
    0.5f,  0.5f, -0.5f,  1.0f,  0.0f,  0.0f,  1.0f, 1.0f,
    0.5f, -0.5f, -0.5f,  1.0f,  0.0f,  0.0f,  0.0f, 1.0f,
    0.5f, -0.5f, -0.5f,  1.0f,  0.0f,  0.0f,  0.0f, 1.0f,
    0.5f, -0.5f,  0.5f,  1.0f,  0.0f,  0.0f,  0.0f, 0.0f,
    0.5f,  0.5f,  0.5f,  1.0f,  0.0f,  0.0f,  1.0f, 0.0f,

    -0.5f, -0.5f, -0.5f,  0.0f, -1.0f,  0.0f,  0.0f, 1.0f,
    0.5f, -0.5f, -0.5f,  0.0f, -1.0f,  0.0f,  1.0f, 1.0f,
    0.5f, -0.5f,  0.5f,  0.0f, -1.0f,  0.0f,  1.0f, 0.0f,
    0.5f, -0.5f,  0.5f,  0.0f, -1.0f,  0.0f,  1.0f, 0.0f,
    -0.5f, -0.5f,  0.5f,  0.0f, -1.0f,  0.0f,  0.0f, 0.0f,
    -0.5f, -0.5f, -0.5f,  0.0f, -1.0f,  0.0f,  0.0f, 1.0f,

    -0.5f,  0.5f, -0.5f,  0.0f,  1.0f,  0.0f,  0.0f, 1.0f,
    0.5f,  0.5f, -0.5f,  0.0f,  1.0f,  0.0f,  1.0f, 1.0f,
    0.5f,  0.5f,  0.5f,  0.0f,  1.0f,  0.0f,  1.0f, 0.0f,
    0.5f,  0.5f,  0.5f,  0.0f,  1.0f,  0.0f,  1.0f, 0.0f,
    -0.5f,  0.5f,  0.5f,  0.0f,  1.0f,  0.0f,  0.0f, 0.0f,
    -0.5f,  0.5f, -0.5f,  0.0f,  1.0f,  0.0f,  0.0f, 1.0f
};

@implementation LSCubeView {
    GLuint _vao, _lampVAO, _lamp;
    GLint _modelLocation;
    GLKMatrix4 _view, _projection;
}

- (void)prepareCube:(NSString *)shader lamp:(NSString *)lamp
{
    glEnable(GL_DEPTH_TEST);
    _cameraPosition = GLKVector3Make(0, 0, 3);
    _projection = GLKMatrix4MakePerspective(M_PI_4, 1, 0.1f, 100);
    _program = [self programWithVertex:shader fragment:shader];
    if (!_program) return;

    glUseProgram(_program);
    _modelLocation = glGetUniformLocation(_program, "model");
    glUniformMatrix4fv(glGetUniformLocation(_program, "projection"), 1, GL_FALSE, _projection.m);

    GLuint vbo;
    glGenBuffers(1, &vbo);
    glBindBuffer(GL_ARRAY_BUFFER, vbo);
    glBufferData(GL_ARRAY_BUFFER, sizeof(vertices), vertices, GL_STATIC_DRAW);
    glGenVertexArrays(1, &_vao);
    glBindVertexArray(_vao);

    // 同一个 VBO 按每个 shader 实际使用的属性设置 VAO。
    GLsizei stride = 8 * sizeof(GLfloat);
    glVertexAttribPointer(0, 3, GL_FLOAT, GL_FALSE, stride, 0);
    glEnableVertexAttribArray(0);
    GLint normal = glGetAttribLocation(_program, "normal");
    if (normal >= 0) {
        glVertexAttribPointer(normal, 3, GL_FLOAT, GL_FALSE, stride, (void *)(3 * sizeof(GLfloat)));
        glEnableVertexAttribArray(normal);
    }
    GLint uv = glGetAttribLocation(_program, "texCoord");
    if (uv >= 0) {
        glVertexAttribPointer(uv, 2, GL_FLOAT, GL_FALSE, stride, (void *)(6 * sizeof(GLfloat)));
        glEnableVertexAttribArray(uv);
    }

    if (lamp) {
        _lamp = [self programWithVertex:lamp fragment:lamp];
        glGenVertexArrays(1, &_lampVAO);
        glBindVertexArray(_lampVAO);
        glVertexAttribPointer(0, 3, GL_FLOAT, GL_FALSE, stride, 0);
        glEnableVertexAttribArray(0);
    }
    glBindVertexArray(0);
}

- (void)beginSceneWithView:(GLKMatrix4)view
{
    _view = view;
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
    // 上一帧最后绘制的可能是灯，先切回物体程序再设置 uniform。
    glUseProgram(_program);
    glBindVertexArray(_vao);
    glUniformMatrix4fv(glGetUniformLocation(_program, "view"), 1, GL_FALSE, view.m);
}

- (void)drawCube:(GLKMatrix4)model
{
    glUniformMatrix4fv(_modelLocation, 1, GL_FALSE, model.m);
    glDrawArrays(GL_TRIANGLES, 0, 36);
}

- (void)drawBoxes
{
    for (int i = 0; i < 10; ++i) {
        GLKMatrix4 model = GLKMatrix4TranslateWithVector3(GLKMatrix4Identity, cubePositions[i]);
        [self drawCube:GLKMatrix4Rotate(model, M_PI * 0.1 * i, 1, 0.3f, 0.5f)];
    }
}

- (void)drawLampAt:(GLKVector3)position color:(GLKVector3)color
{
    glUseProgram(_lamp);
    glBindVertexArray(_lampVAO);
    GLKMatrix4 model = GLKMatrix4TranslateWithVector3(GLKMatrix4Identity, position);
    model = GLKMatrix4Scale(model, 0.2f, 0.2f, 0.2f);
    glUniformMatrix4fv(glGetUniformLocation(_lamp, "model"), 1, GL_FALSE, model.m);
    glUniformMatrix4fv(glGetUniformLocation(_lamp, "view"), 1, GL_FALSE, _view.m);
    glUniformMatrix4fv(glGetUniformLocation(_lamp, "projection"), 1, GL_FALSE, _projection.m);
    glUniform3fv(glGetUniformLocation(_lamp, "color"), 1, color.v);
    glDrawArrays(GL_TRIANGLES, 0, 36);
}

- (GLKMatrix4)cameraView
{
    GLKVector3 eye = self.cameraPosition;
    return GLKMatrix4MakeLookAt(eye.x, eye.y, eye.z, eye.x, eye.y, eye.z - 1, 0, 1, 0);
}

- (void)enableCameraPan
{
    [self enableCameraPanWithFieldOfView:64];
}

- (void)enableCameraPanWithFieldOfView:(float)degrees
{
    // 相机与光源各课使用同一初始视野，避免边缘箱子在复位时跨越裁剪面。
    // 灯和箱子都使用这一投影矩阵。
    _projection = GLKMatrix4MakePerspective(GLKMathDegreesToRadians(degrees), 1, .1f, 100);
    glUseProgram(_program);
    glUniformMatrix4fv(glGetUniformLocation(_program, "projection"), 1, GL_FALSE, _projection.m);

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(pan:)];
    pan.allowedScrollTypesMask = UIScrollTypeMaskAll;
    [self addGestureRecognizer:pan];
    UITapGestureRecognizer *reset = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(resetCamera)];
    reset.numberOfTapsRequired = 2;
    [self addGestureRecognizer:reset];
}

- (void)pan:(UIPanGestureRecognizer *)pan
{
    [self moveCameraBy:[pan translationInView:self]];
    [pan setTranslation:CGPointZero inView:self];
}

- (void)moveCameraBy:(CGPoint)translation
{
    // 每个事件只消费新增的位移。相同的拖动距离在不同刷新率下产生相同的移动量。
    CGFloat scale = 4 / MAX(self.bounds.size.width, 1);
    _cameraPosition.x = fmaxf(-3, fminf(3, _cameraPosition.x - translation.x * scale));
    _cameraPosition.z = fmaxf(1, fminf(10, _cameraPosition.z + translation.y * scale));
    [self redraw];
}

- (void)resetCamera
{
    _cameraPosition = GLKVector3Make(0, 0, 3);
    [self redraw];
}

@end
