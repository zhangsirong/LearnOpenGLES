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

#import "LSLabs.h"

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
             @"光照 · 材质与贴图", @"光照 · 光源与场景",
             @"模型加载",
             @"高级 OpenGL · 测试与混合",
             @"高级 OpenGL · 数据与绘制",
             @"高级光照 · 阴影与表面",
             @"高级光照 · 多遍渲染",
             @"PBR · 材质与环境光",
             @"实战 · 调试与文字",
             @"实战 · 星港巡航",
             @"专题 · 透明与骨骼",
             @"专题 · 场景与曲面",
             @"专题 · 并行计算与光照"];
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
            @[
                [[LSLesson alloc] initWithNumber:28 view:LSImportView.class title:@"解读模型文件"
                                         topic:@"OBJ · 顶点和面" note:@"观察风车的线框。加载器把 OBJ 的一基索引转换为零基索引，再把多边形拆成三角形。这里用小型 OBJ 解析器练习 Assimp 的导入步骤。"],
                [[LSLesson alloc] initWithNumber:29 view:LSMeshView.class title:@"网格与索引"
                                         topic:@"VAO · VBO · EBO" note:@"颜色表示法线方向。一个位置在相邻的硬边面上对应不同的法线，比较面内共享和面间拆分的顶点。"],
                [[LSLesson alloc] initWithNumber:30 view:LSModelView.class title:@"组合模型"
                                         topic:@"子网格 · 材质 · 局部变换" note:@"塔身与叶片共享模型空间。叶片以轮轴为中心旋转，各部分的颜色来自 MTL 文件。"],
            ],
            @[
                [[LSLesson alloc] initWithNumber:31 view:LSDepthView.class title:@"深度测试"
                                         topic:@"GL_LESS · 深度写入" note:@"两半都先画近处的珊瑚色箱子，再画远处的蓝箱子。左边关闭深度测试，右边启用。比较相交区域。"],
                [[LSLesson alloc] initWithNumber:32 view:LSStencilView.class title:@"模板描边"
                                         topic:@"Stencil · 两次绘制" note:@"先把物体覆盖的像素写成 1，再放大模型，仅在模板不为 1 的区域绘制金色轮廓。"],
                [[LSLesson alloc] initWithNumber:33 view:LSBlendView.class title:@"半透明叠加"
                                         topic:@"Alpha · 由远到近排序" note:@"三层半透明玻璃在深度方向交错。先画不透明物体，关闭深度写入，再按相机距离从远到近混合。"],
                [[LSLesson alloc] initWithNumber:34 view:LSCullView.class title:@"正面和背面"
                                         topic:@"绕序 · glCullFace" note:@"同一立方体分左右两次绘制。左半剔除背面，右半剔除正面，观察箱子内壁和外壁的区别。"],
                [[LSLesson alloc] initWithNumber:35 view:LSFrameView.class title:@"帧缓冲与卷积"
                                         topic:@"FBO · Sobel" note:@"先将场景渲染到纹理，再取邻域样本。左半保留原图，右半显示亮度梯度得到的轮廓。"],
                [[LSLesson alloc] initWithNumber:36 view:LSSkyView.class title:@"天空盒与反射"
                                         topic:@"Cubemap · reflect" note:@"六个方向组成一张环境贴图。比较背景射线与球面反射方向在同一张立方体贴图中的采样结果。"],
            ],
            @[
                [[LSLesson alloc] initWithNumber:37 view:LSBufferView.class title:@"分段更新缓冲"
                                         topic:@"glMapBufferRange" note:@"每帧只更新波形对应的顶点区间。位置和颜色分段存放在同一个缓冲区，注意两个属性的字节偏移。"],
                [[LSLesson alloc] initWithNumber:38 view:LSUniformView.class title:@"共享变换"
                                         topic:@"GLSL ES 3.00 · UBO" note:@"两套片元着色器共享同一块旋转矩阵。修改一次 Uniform Buffer，两组图形一起转动。"],
                [[LSLesson alloc] initWithNumber:39 view:LSGeometryView.class title:@"从点扩展图元"
                                         topic:@"几何着色器的 CPU 替代" note:@"从一组锚点生成房屋的墙面和屋顶。ES 3.0 没有几何着色器，这里在 CPU 上展开顶点后一次提交。"],
                [[LSLesson alloc] initWithNumber:40 view:LSInstanceView.class title:@"实例化绘制"
                                         topic:@"glVertexAttribDivisor" note:@"每个风车只存一份叶片几何。每实例属性提供位置、大小和相位，在一次绘制中生成不同转速。"],
                [[LSLesson alloc] initWithNumber:41 view:LSMSAAView.class title:@"多重采样抗锯齿"
                                         topic:@"MSAA · Resolve" note:@"左侧每像素单采样，右侧用多采样渲染缓冲再解析到单采样颜色纹理。比较细长斜线的台阶。"],
            ],
            @[
                [[LSLesson alloc] initWithNumber:42 view:LSBlinnView.class title:@"两种高光模型"
                                         topic:@"Phong · Blinn–Phong" note:@"同一组光照参数下，左球用反射向量，右球用半程向量。观察高光范围和移动轨迹。"],
                [[LSLesson alloc] initWithNumber:43 view:LSGammaView.class title:@"在线性空间计算光照"
                                         topic:@"sRGB · Gamma" note:@"上排直接在编码值上乘亮度，下排先解码、在线性空间计算再编码。比较暗部的层次。"],
                [[LSLesson alloc] initWithNumber:44 view:LSShadowView.class title:@"平行光阴影"
                                         topic:@"光源空间 · 深度贴图" note:@"先从光源视角记录最近深度，再从相机视角比较。调整偏移量，观察自阴影和阴影悬浮的取舍。"],
                [[LSLesson alloc] initWithNumber:45 view:LSPointShadowView.class title:@"点光源阴影"
                                         topic:@"六个方向 · 距离深度" note:@"依次渲染立方体贴图的六个面。用片元到灯的距离和对应方向上的最近遮挡距离比较。"],
                [[LSLesson alloc] initWithNumber:46 view:LSNormalView.class title:@"法线贴图"
                                         topic:@"切线空间 · TBN" note:@"左侧使用几何法线，右侧采样砖墙法线贴图。观察光源经过砖缝时的明暗变化。"],
                [[LSLesson alloc] initWithNumber:47 view:LSParallaxView.class title:@"视差遮蔽映射"
                                         topic:@"高度贴图 · 分层步进" note:@"左侧只改变法线，右侧沿切线空间视线穿过多层高度，观察砖缝相对表面的位移。"],
            ],
            @[
                [[LSLesson alloc] initWithNumber:48 view:LSHDRView.class title:@"高动态范围"
                                         topic:@"浮点颜色 · 色调映射" note:@"同一张高亮场景，左半直接截断，右半按曝光做色调映射，观察灯芯附近的颜色。"],
                [[LSLesson alloc] initWithNumber:49 view:LSBloomView.class title:@"泛光"
                                         topic:@"亮部提取 · 可分离模糊" note:@"从 HDR 颜色中提取亮部，先横向、再纵向模糊，最后和原图相加。左半保留无泛光结果。"],
                [[LSLesson alloc] initWithNumber:50 view:LSDeferredView.class title:@"延迟着色"
                                         topic:@"MRT · G-buffer" note:@"几何阶段同时写出颜色、法线和位置。左边展示三张中间结果，右边在屏幕空间累加多盏点光源。"],
                [[LSLesson alloc] initWithNumber:51 view:LSSSAOView.class title:@"屏幕空间环境光遮蔽"
                                         topic:@"半球采样 · 深度比较" note:@"在观察空间沿法线半球采样并重新投影。左边显示遮蔽因子，右边把遮蔽应用到环境光，留意接触面。"],
            ],
            @[
                [[LSLesson alloc] initWithNumber:52 view:LSMaterialGridView.class title:@"金属度与粗糙度"
                                         topic:@"能量守恒 · Fresnel" note:@"每一列向右增加粗糙度，每一行向上增加金属度。比较介电材质的漫反射与金属的有色反射。"],
                [[LSLesson alloc] initWithNumber:53 view:LSCookView.class title:@"微表面直接光照"
                                         topic:@"Cook–Torrance · GGX" note:@"左右两盏灯照亮不同材质的球体。比较法线分布、几何遮蔽和菲涅耳项如何共同塑造高光。"],
                [[LSLesson alloc] initWithNumber:54 view:LSIrradianceView.class title:@"漫反射环境光"
                                         topic:@"IBL · 半球积分" note:@"按法线方向对环境贴图做余弦加权积分。球的上半部受天空影响，下半部接收地面反射光。"],
                [[LSLesson alloc] initWithNumber:55 view:LSSpecularView.class title:@"镜面环境光"
                                         topic:@"预过滤环境 · BRDF LUT" note:@"按粗糙度选择预过滤环境的 mip 层，再按视角和粗糙度查询 BRDF 积分表。比较反射从清晰到模糊的变化。"],
            ],
            @[
                [[LSLesson alloc] initWithNumber:56 view:LSDebugView.class title:@"定位绘制错误"
                                         topic:@"glGetError · 诊断" note:@"左边显示正确设置的状态，右边演示一次无效枚举被捕获并清除。下方图形验证之后的绘制仍能完成。"],
                [[LSLesson alloc] initWithNumber:57 view:LSTextView.class title:@"文字渲染"
                                         topic:@"Core Text · 字形图集" note:@"把字体栅格化为单通道图集，按字形的基线和前进量排版。放大观察大字和小字共用的透明边缘。"],
            ],
            @[
                [[LSLesson alloc] initWithNumber:58 view:LSIntroView.class title:@"星港巡航"
                                         topic:@"目标与操作" note:@"左右拖动飞船接住能量球，点亮所有信标。碰到边界时球会反弹，漏接会失去一格能量。结束后轻触重开。"],
                [[LSLesson alloc] initWithNumber:59 view:LSSetupView.class title:@"搭建固定步长循环"
                                         topic:@"时间步长 · 世界坐标" note:@"拖动飞船。绘制时钟与逻辑时钟分开，模拟以每秒 120 步更新。背景星点展示世界坐标到屏幕的映射。"],
                [[LSLesson alloc] initWithNumber:60 view:LSSpritesView.class title:@"绘制精灵"
                                         topic:@"纹理图集 · 透明混合" note:@"飞船、信标和能量球取自同一张程序生成的图集，使用不同 UV 区域。观察它们的尺寸、朝向和透明边缘。"],
                [[LSLesson alloc] initWithNumber:61 view:LSLevelsView.class title:@"读取关卡"
                                         topic:@"数据驱动 · 坐标变换" note:@"轻触切换弧线与双翼星阵。两种布局从同一份关卡文件载入，用归一化坐标定位信标。"],
                [[LSLesson alloc] initWithNumber:62 view:LSBallView.class title:@"能量球运动"
                                         topic:@"速度积分 · 边界反弹" note:@"左右拖动飞船，观察球沿速度方向运动。在边界只反转法向分量，切向速度保持不变。"],
                [[LSLesson alloc] initWithNumber:63 view:LSDetectView.class title:@"检测碰撞"
                                         topic:@"圆与矩形 · 最近点" note:@"能量球与信标重叠时信标变亮。本课保留穿透，便于看清碰撞检测与响应的分工。"],
                [[LSLesson alloc] initWithNumber:64 view:LSResolveView.class title:@"碰撞响应"
                                         topic:@"位置修正 · 反射" note:@"碰撞后点亮信标并反射速度。调整接球位置，可以改变球离开飞船的角度。"],
                [[LSLesson alloc] initWithNumber:65 view:LSParticlesView.class title:@"粒子尾迹"
                                         topic:@"短寿命粒子 · 透明度" note:@"沿运动轨迹发射粒子。每颗粒子有自己的出生时间和漂移速度，透明度随剩余寿命递减。"],
                [[LSLesson alloc] initWithNumber:66 view:LSPostView.class title:@"离屏后处理"
                                         topic:@"场景纹理 · 扫描线" note:@"先把星港绘制到离屏纹理，再通过全屏片元着色器添加扫描线与暗角。观察边缘和中央的亮度。"],
                [[LSLesson alloc] initWithNumber:67 view:LSPowerView.class title:@"收集增益"
                                         topic:@"掉落物 · 倒计时" note:@"用飞船接住下落的绿色芯片。增益会暂时扩宽接球范围，倒计时结束后恢复。"],
                [[LSLesson alloc] initWithNumber:68 view:LSSoundView.class title:@"碰撞音效"
                                         topic:@"AVAudioPlayer · 事件触发" note:@"轻触打开音效，左右拖动接球。碰撞和收集使用不同的短音效，再次轻触关闭。默认静音。"],
                [[LSLesson alloc] initWithNumber:69 view:LSHUDView.class title:@"绘制计分板"
                                         topic:@"字形批次 · 游戏状态" note:@"左上角显示已点亮的信标，右上显示剩余能量。文字最后绘制，不受场景后处理影响。"],
                [[LSLesson alloc] initWithNumber:70 view:LSFinalView.class title:@"星港巡航 · 完整挑战"
                                         topic:@"两关 · 胜负与重开" note:@"拖动飞船控制反弹角，接住增益并点亮两关的全部信标。轻触切换音效，胜利或能量耗尽后轻触重新开始。"],
            ],
            @[
                [[LSLesson alloc] initWithNumber:71 view:LSOrderView.class title:@"透明物体的顺序依赖"
                                         topic:@"OIT · 传统混合" note:@"两组相同的半透明面片按相反顺序提交。对比交叠处的颜色，观察普通 Alpha 混合的顺序依赖。"],
                [[LSLesson alloc] initWithNumber:72 view:LSWeightedView.class title:@"加权混合透明"
                                         topic:@"Weighted OIT · 双遍累积" note:@"用两个绘制阶段分别累积加权颜色与透射率。左右两组采用相反提交顺序，应产生一致的混合结果。"],
                [[LSLesson alloc] initWithNumber:73 view:LSSkinView.class title:@"骨骼蒙皮"
                                         topic:@"层级矩阵 · 顶点权重" note:@"两节骨骼带动一条柔性尾鳍。观察关节附近的顶点如何按权重混合两套骨骼矩阵。"],
            ],
            @[
                [[LSLesson alloc] initWithNumber:74 view:LSCascadeView.class title:@"级联阴影"
                                         topic:@"CSM · 两级分区" note:@"近处和远处使用不同覆盖范围的光源矩阵与深度纹理。用冷暖色标出相机深度分区。"],
                [[LSLesson alloc] initWithNumber:75 view:LSGraphView.class title:@"场景图"
                                         topic:@"父子变换 · 递归遍历" note:@"行星绕恒星运动，卫星继承行星的平移。自转和公转使用独立节点，避免缩放传递到子轨道。"],
                [[LSLesson alloc] initWithNumber:76 view:LSFrustumView.class title:@"视锥剔除"
                                         topic:@"六个平面 · 包围球" note:@"左边从上方显示候选物体与相机视锥，右边只提交与视锥相交的物体。观察边界处包围球的判断。"],
                [[LSLesson alloc] initWithNumber:77 view:LSHeightView.class title:@"高度场地形"
                                         topic:@"高度采样 · 网格索引" note:@"对规则网格的顶点采样高度场，用相邻样本估算法线。观察山脊和海岸线的起伏。"],
                [[LSLesson alloc] initWithNumber:78 view:LSTessView.class title:@"自适应曲面细分"
                                         topic:@"CPU 网格细分" note:@"ES 3.0 没有曲面细分阶段。在 CPU 按高度变化细分三角形，叠加线框观察不同区域的密度。"],
                [[LSLesson alloc] initWithNumber:79 view:LSDSAView.class title:@"隔离绑定状态"
                                         topic:@"DSA 的 ES 替代" note:@"ES 3.0 没有桌面直接状态访问。更新第二个缓冲时保存并恢复绑定，让两组曲线拥有独立的数据。"],
            ],
            @[
                [[LSLesson alloc] initWithNumber:80 view:LSComputeView.class title:@"并行更新二维网格"
                                         topic:@"片元着色器 · 双缓冲" note:@"ES 3.0 没有计算着色器。每个片元读取上一张纹理的相邻网格，将波动方程的下一步写入另一张纹理。"],
                [[LSLesson alloc] initWithNumber:81 view:LSPyramidView.class title:@"多尺度泛光"
                                         topic:@"降采样 · 逐级上采样" note:@"用多个分辨率的纹理形成金字塔，逐层恢复并叠加能量。对比左侧原图与右侧的宽光晕。"],
                [[LSLesson alloc] initWithNumber:82 view:LSAreaView.class title:@"矩形面光源"
                                         topic:@"面积积分 · 分层采样" note:@"将矩形光源划分成小块，按各自的距离、朝向和可见性积分。观察物体的半影随遮挡距离变化。"],
            ],
        ];
    });
    return chapters;
}

@end
