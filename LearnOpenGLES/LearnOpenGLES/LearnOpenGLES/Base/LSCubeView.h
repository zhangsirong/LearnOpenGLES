#import "LSBaseDisplayLinkView.h"

extern const GLKVector3 cubePositions[10];

/// 立方体的顶点格式、深度测试和相机移动供第 14–27 课共用。
@interface LSCubeView : LSBaseDisplayLinkView

@property (nonatomic, readonly) GLuint program;
@property (nonatomic, readonly) GLKVector3 cameraPosition;
@property (nonatomic, readonly) GLKMatrix4 cameraView;

- (void)prepareCube:(NSString *)shader lamp:(NSString *)lamp;
- (void)beginSceneWithView:(GLKMatrix4)view;
- (void)drawCube:(GLKMatrix4)model;
- (void)drawBoxes;
- (void)drawLampAt:(GLKVector3)position color:(GLKVector3)color;

- (void)enableCameraPan;
- (void)enableCameraPanWithFieldOfView:(float)degrees;
- (void)moveCameraBy:(CGPoint)translation;
- (void)resetCamera;

@end
