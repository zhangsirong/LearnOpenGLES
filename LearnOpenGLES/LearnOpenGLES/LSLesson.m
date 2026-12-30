#import "LSLesson.h"
#import "LSFirstView.h"
#import "LSTriangleView.h"
#import "LSRectangleView.h"
#import "LSRectangleIndexView.h"
#import "LSTwoTriangleView.h"
#import "LSAnimationColorView.h"
#import "LSGradientTriangleView.h"
#import "LSSampleTextureView.h"
#import "LSBlendTextureView.h"
#import "LSFourFaceTextureView.h"
#import "LSFlexableMixTextureView.h"
#import "LSSampleTransformationView.h"
#import "LS3DCoordinateView.h"
#import "LS3DCubeView.h"
#import "LSMore3DCubeView.h"
#import "LS3DCubeCameraView.h"
#import "LSMoveCameraView.h"
#import "LSColorSceneView.h"
#import "LSBaseLightingView.h"
#import "LSMaterialView.h"
#import "LSLightingMapView.h"
#import "LSLightingTextView.h"
#import "LSDirectionalLightView.h"
#import "LSPointLightView.h"
#import "LSFlashLightView.h"
#import "LSMultiLightView.h"
#import "LSMultipleLightView.h"

@implementation LSLesson

- (instancetype)initWithNumber:(NSInteger)number view:(Class)viewClass title:(NSString *)title
                         topic:(NSString *)topic note:(NSString *)note
{
    if ((self = [super init])) {
        _number = number;
        _viewClass = viewClass;
        _title = [title copy];
        _topic = [topic copy];
        _note = [note copy];
    }
    return self;
}

- (NSString *)previewName
{
    return [NSString stringWithFormat:@"Previews/%02ld.png", (long)self.number];
}

+ (NSArray<NSString *> *)chapterNames
{
    return @[@"入门 · 图元与着色器", @"入门 · 纹理与变换", @"入门 · 三维空间与摄像机",
             @"光照 · 材质与贴图", @"光照 · 光源与场景"];
}

+ (NSArray<NSArray<LSLesson *> *> *)chapters
{
    static NSArray *chapters;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        chapters = @[
            @[
                [[LSLesson alloc] initWithNumber:1 view:LSFirstView.class title:@"第一个窗口"
                                         topic:@"清屏与帧缓冲" note:@"整块画布都应该是绿色。改一下 glClearColor 的红色分量，看看下一次清屏时会发生什么。"],
                [[LSLesson alloc] initWithNumber:2 view:LSTriangleView.class title:@"第一个三角形"
                                         topic:@"VBO · glDrawArrays" note:@"三个顶点决定橙色三角形的轮廓。把顶部顶点的 y 从 0.5 改成 1，观察它在视口里的位置。"],
                [[LSLesson alloc] initWithNumber:3 view:LSRectangleView.class title:@"用六个顶点画矩形"
                                         topic:@"两组三角形" note:@"两个三角形共用一条对角线。找出顶点数组里重复出现的两个坐标，再和下一课比较。"],
                [[LSLesson alloc] initWithNumber:4 view:LSRectangleIndexView.class title:@"用索引画矩形"
                                         topic:@"EBO · glDrawElements" note:@"四个顶点配六个索引，画面和上一课相同。把绘制数量从 6 改成 3，看看留下哪一半。"],
                [[LSLesson alloc] initWithNumber:5 view:LSTwoTriangleView.class title:@"两种三角形"
                                         topic:@"VAO · 着色器切换" note:@"左侧是橙色线框，右侧是黄色实心三角形。只把左侧的 GL_LINE_LOOP 改成 GL_TRIANGLES，颜色会变吗？"],
                [[LSLesson alloc] initWithNumber:6 view:LSAnimationColorView.class title:@"随时间变色"
                                         topic:@"uniform · 正弦函数" note:@"顶点保持不动，片元颜色的绿色分量在 0 和 1 之间往复变化。暂停后可以查看当前颜色。"],
                [[LSLesson alloc] initWithNumber:7 view:LSGradientTriangleView.class title:@"三色渐变"
                                         topic:@"顶点属性与插值" note:@"上蓝、左绿、右红。顶点着色器给出三个端点的颜色，三角形内部的颜色来自光栅化插值。"],
            ],
            @[
                [[LSLesson alloc] initWithNumber:8 view:LSSampleTextureView.class title:@"纹理与顶点色"
                                         topic:@"UV · texture2D" note:@"箱子纹理乘上了顶点色。把片元输出改为只采样纹理，比较四角的颜色变化。"],
                [[LSLesson alloc] initWithNumber:9 view:LSBlendTextureView.class title:@"混合两张纹理"
                                         topic:@"纹理单元 · mix" note:@"木箱和笑脸分别绑定到纹理单元 0 和 1。笑脸占 20%，试试交换 mix 的前两个参数。"],
                [[LSLesson alloc] initWithNumber:10 view:LSFourFaceTextureView.class title:@"纹理环绕"
                                         topic:@"CLAMP_TO_EDGE · REPEAT" note:@"UV 范围扩展到 0～2。木箱在边缘拉伸，笑脸重复四次。比较这两个采样器的环绕参数。"],
                [[LSLesson alloc] initWithNumber:11 view:LSFlexableMixTextureView.class title:@"调节混合比例"
                                         topic:@"滑块控制 uniform" note:@"拖动下方滑块，从木箱过渡到笑脸。左端为 0，右端为 1，初始值与第 09 课相同。"],
                [[LSLesson alloc] initWithNumber:12 view:LSSampleTransformationView.class title:@"二维旋转"
                                         topic:@"变换矩阵" note:@"木箱绕原点旋转。尝试在旋转前后分别添加平移，比较自转和绕原点公转的差别。"],
            ],
            @[
                [[LSLesson alloc] initWithNumber:13 view:LS3DCoordinateView.class title:@"进入三维空间"
                                         topic:@"模型、观察与投影矩阵" note:@"正方形绕 X 轴倾斜，远处的边看起来更短。沿着 projection × view × model 从右向左读变换。"],
                [[LSLesson alloc] initWithNumber:14 view:LS3DCubeView.class title:@"旋转的立方体"
                                         topic:@"透视投影与深度测试" note:@"六个面共十二个三角形。暂停观察遮挡，再试着关闭深度测试，比较前后表面的覆盖关系。"],
                [[LSLesson alloc] initWithNumber:15 view:LSMore3DCubeView.class title:@"多个立方体"
                                         topic:@"复用顶点与模型矩阵" note:@"同一组顶点绘制十次。每三个箱子中有一个会转动，看看循环里哪一行改变了它的模型矩阵。"],
                [[LSLesson alloc] initWithNumber:16 view:LS3DCubeCameraView.class title:@"环绕摄像机"
                                         topic:@"LookAt · 圆周运动" note:@"箱子的位置固定，摄像机沿圆周运动并始终看向原点。暂停后比较近处和远处物体的大小。"],
                [[LSLesson alloc] initWithNumber:17 view:LSMoveCameraView.class title:@"手势移动摄像机"
                                         topic:@"平移与前后移动" note:@"左右拖动平移视点，上下拖动改变远近，双击复位。观察近处的箱子比远处的箱子移动得更快。"],
            ],
            @[
                [[LSLesson alloc] initWithNumber:18 view:LSColorSceneView.class title:@"物体颜色与光色"
                                         topic:@"颜色分量相乘" note:@"小立方体代表光源。把光源的绿色分量从 0.5 调到 1，比较物体和光源各自的颜色。"],
                [[LSLesson alloc] initWithNumber:19 view:LSBaseLightingView.class title:@"基础光照"
                                         topic:@"Phong 光照模型" note:@"观察光源移动时三个面的明暗。依次只保留环境光、漫反射和镜面反射，比较各自的贡献。"],
                [[LSLesson alloc] initWithNumber:20 view:LSMaterialView.class title:@"材质"
                                         topic:@"环境光、漫反射与高光" note:@"光源颜色随时间变化，物体材质保持不变。增大 shininess，观察高光范围如何收缩。"],
                [[LSLesson alloc] initWithNumber:21 view:LSLightingMapView.class title:@"光照贴图"
                                         topic:@"漫反射与镜面贴图" note:@"木板和金属边框有不同的反光程度。对照镜面贴图的明暗区域，观察移动光源下的高光。"],
                [[LSLesson alloc] initWithNumber:22 view:LSLightingTextView.class title:@"发光文字"
                                         topic:@"自发光贴图" note:@"第三张纹理把绿色字符叠加到箱子上。暂停在暗面可见的位置，比较字符和金属边框的亮度。"],
            ],
            @[
                [[LSLesson alloc] initWithNumber:23 view:LSDirectionalLightView.class title:@"平行光"
                                         topic:@"方向固定的光源" note:@"拖动相机观察远近不同的箱子，双击复位。平行光只指定方向，亮度不会随光源距离衰减。"],
                [[LSLesson alloc] initWithNumber:24 view:LSPointLightView.class title:@"点光源"
                                         topic:@"距离衰减" note:@"小白方块是移动的点光源。拖动相机靠近观察，双击复位。对比同一时刻近处与远处箱子的亮度。"],
                [[LSLesson alloc] initWithNumber:25 view:LSFlashLightView.class title:@"手电筒"
                                         topic:@"聚光锥与平滑边缘" note:@"拖动画面移动手电筒，双击复位。中央最亮，内外锥角之间逐渐变暗。试着缩小两个角度的差值。"],
                [[LSLesson alloc] initWithNumber:26 view:LSMultiLightView.class title:@"多光源"
                                         topic:@"平行光、点光与聚光" note:@"场景中有一束平行光、四盏点光源和一支手电筒。拖动相机观察哪些光跟着移动，双击复位。"],
                [[LSLesson alloc] initWithNumber:27 view:LSMultipleLightView.class title:@"暖色多光源场景"
                                         topic:@"彩色点光源与环绕视角" note:@"观察暖色背景下不同颜色的灯如何影响箱子。左右拖动调整环绕角度，上下拖动调整半径，双击复位。"],
            ],
        ];
    });
    return chapters;
}

@end
