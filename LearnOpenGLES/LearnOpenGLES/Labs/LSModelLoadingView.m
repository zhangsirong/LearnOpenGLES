#import "LSLabs.h"

// 教学用 OBJ 子集：v、正索引凸多边形、o 和 usemtl。按面生成硬边法线。
@interface LSPart : NSObject
@property(nonatomic, strong) NSMutableData *vertices;
@property(nonatomic, strong) NSMutableData *indices;
@property LSMesh mesh;
@end
@implementation LSPart

- (instancetype)init {
    if ((self = [super init])) {
        _vertices = [NSMutableData data];
        _indices = [NSMutableData data];
    }
    return self;
}

- (void)addFace:(NSArray *)tokens positions:(NSData *)positions color:(GLKVector3)color {
    const GLKVector3 *points = positions.bytes;
    NSUInteger count = tokens.count - 1;
    GLuint base = (GLuint)(_vertices.length / sizeof(LSVertex));
    NSMutableData *data = [NSMutableData dataWithLength:sizeof(LSVertex) * count];
    LSVertex *v = data.mutableBytes;
    for (int i = 0; i < count; i++) {
        NSInteger index = [tokens[i + 1] integerValue] - 1;
        if (index < 0 || index >= positions.length / sizeof(GLKVector3))
            return;
        v[i].position = points[index];
        v[i].color = color;
    }
    GLKVector3 normal = GLKVector3CrossProduct(GLKVector3Subtract(v[1].position, v[0].position),
                                               GLKVector3Subtract(v[2].position, v[0].position));
    if (GLKVector3Length(normal) < 0.00001)
        return;
    for (int i = 0; i < count; i++)
        v[i].normal = GLKVector3Normalize(normal);
    [_vertices appendData:data];
    for (GLuint i = 1; i < count - 1; i++) {
        GLuint triangle[] = {base, base + i, base + i + 1};
        [_indices appendBytes:triangle length:sizeof(triangle)];
    }
}

@end

@implementation LSModelLoadingView {
    GLuint _shader;
    NSMutableArray<LSPart *> *_parts;
}

- (NSArray *)lines:(NSString *)file {
    NSURL *url = [NSBundle.mainBundle URLForResource:file withExtension:nil subdirectory:@"Models"];
    NSString *text =
        url ? [NSString stringWithContentsOfURL:url encoding:NSUTF8StringEncoding error:NULL] : nil;
    if (!text.length)
        [self fail:[@"模型资源缺失 " stringByAppendingString:file]];
    return [text componentsSeparatedByCharactersInSet:NSCharacterSet.newlineCharacterSet];
}

- (void)prepareGL {
    glEnable(GL_DEPTH_TEST);
    _shader = [self shader:@"Solid" fragment:@"Solid"];
    NSMutableDictionary *materials = [NSMutableDictionary dictionary];
    NSMutableData *points = [NSMutableData data];
    _parts = [NSMutableArray array];
    LSPart *part = nil;
    GLKVector3 color = V(1, 1, 1);
    for (NSString *line in [self lines:@"Windmill.obj"]) {
        NSArray *t = [line componentsSeparatedByString:@" "];
        NSString *op = t.firstObject;
        if ([op isEqual:@"mtllib"]) {
            NSString *key = nil;
            for (NSString *row in [self lines:t.lastObject]) {
                NSArray *m = [row componentsSeparatedByString:@" "];
                if ([m.firstObject isEqual:@"newmtl"])
                    key = m.lastObject;
                if ([m.firstObject isEqual:@"Kd"] && m.count == 4 && key)
                    materials[key] = m;
            }
        } else if ([op isEqual:@"o"]) {
            part = [LSPart new];
            [_parts addObject:part];
        } else if ([op isEqual:@"v"] && t.count == 4) {
            GLKVector3 p = V([t[1] floatValue], [t[2] floatValue], [t[3] floatValue]);
            [points appendBytes:&p length:sizeof(p)];
        } else if ([op isEqual:@"usemtl"]) {
            NSArray *m = materials[t.lastObject];
            if (!m) {
                [self fail:@"MTL 中没有对应材质"];
                return;
            }
            color = V([m[1] floatValue], [m[2] floatValue], [m[3] floatValue]);
        } else if ([op isEqual:@"f"] && t.count >= 4) {
            [part addFace:t positions:points color:color];
        }
    }
    if (_parts.count != 2) {
        [self fail:@"模型应包含塔身和叶片"];
        return;
    }
    for (LSPart *item in _parts) {
        if (!item.indices.length) {
            [self fail:@"网格没有有效三角形"];
            return;
        }
        item.mesh = LSUpload(item.vertices.bytes, item.vertices.length / sizeof(LSVertex), item.indices.bytes,
                             item.indices.length / sizeof(GLuint));
    }
}

- (void)drawAtTime:(NSTimeInterval)t {
    LSBackground(.045, .10, .18);
    glUseProgram(_shader);
    BOOL wire = [self isKindOfClass:LSImportView.class];
    matrix(_shader, "vp", LSCamera(V(2.1, 1.25, 4.25), V(0, .06, 0)));
    scalar(_shader, "normals", [self isKindOfClass:LSMeshView.class]);
    scalar(_shader, "flatMix", wire ? 1 : .16);
    for (NSUInteger i = 0; i < _parts.count; i++) {
        LSMesh mesh = _parts[i].mesh;
        GLKMatrix4 transform =
            i ? GLKMatrix4Multiply(GLKMatrix4MakeTranslation(0, .43, 0),
                                   GLKMatrix4MakeZRotation(self.animated ? .52 + t * 1.4 : 1.052))
              : GLKMatrix4Identity;
        if (wire) {
            glBindVertexArray(mesh.vao);
            matrix(_shader, "model", transform);
            vector(_shader, "tint", V(1, 1, 1));
            for (int j = 0; j < mesh.count; j += 3)
                glDrawElements(GL_LINE_LOOP, 3, GL_UNSIGNED_INT, (void *)(j * sizeof(GLuint)));
        } else {
            LSDraw(mesh, _shader, transform, V(1, 1, 1));
        }
    }
}

@end
@implementation LSImportView
@end
@implementation LSMeshView
@end
@implementation LSModelView

- (BOOL)animated {
    return YES;
}

@end
