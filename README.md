# LearnOpenGLES

在 iOS 上用 Objective-C 和 OpenGL ES 3.0 学习 [LearnOpenGL](https://learnopengl.com/Introduction)。按原站目录排列的 **82 个示例**，每课都有源码、效果图和可重复执行的渲染测试。也可以配合 [LearnOpenGL 中文版](https://learnopengl-cn.github.io/) 阅读。

| 课号 | 学习内容 | 建议对照 |
| --- | --- | --- |
| [01–17](#图元与着色器) | 入门 | 从一个三角形到能移动相机的三维场景 |
| [18–27](#材质与光照贴图) | 光照 | 同一个箱子在不同材质、光源下的变化 |
| [28–30](#模型加载) | 模型加载 | 风车从线框、法线到材质与局部动画 |
| [31–41](#高级-opengl--测试与混合) | 高级 OpenGL | 深度、模板、混合、离屏渲染、缓冲区与实例化 |
| [42–51](#高级光照--阴影与表面) | 高级光照 | 阴影、凹凸表面、HDR、泛光、延迟着色、SSAO |
| [52–55](#pbr--材质与环境光) | PBR | 比较直接光、漫反射环境光和镜面环境光 |
| [56–70](#实战--调试与文字) | 实战 | 从错误定位和字形排版到带两个关卡的小游戏 |
| [71–82](#专题--透明与骨骼) | Guest Articles 技术专题 | 透明、骨骼、场景管理、地形、并行计算和面积光 |

## 运行

1. 用 Xcode 打开 [LearnOpenGLES.xcodeproj](LearnOpenGLES/LearnOpenGLES.xcodeproj)，选中 `LearnOpenGLES` Scheme 和 iPhone 或 iPad 模拟器。工程不需要安装第三方依赖。
2. 按 **⌘R** 打开目录。用右上角的“章节”跳转，也可以在课内点“上一课”和“下一课”。动画页右上角可以暂停和继续。第 11 课有混合滑块，第 17、23–27 课支持拖动相机和双击复位。第 17、23–26 课使用 64° 的初始垂直视野，方便在同一构图中比较不同光源。第 27 课的环绕相机离箱子更远，使用 45° 视野。
3. 单独调试时，在 **Edit Scheme → Run → Arguments Passed On Launch** 中添加 `-Lesson 14`，即可直达旋转的立方体。这个参数仅在 Debug 构建生效。

应用的最低部署版本为 iOS 15，测试目标为 iOS 17。运行需要支持 OpenGL ES 3.0 的环境。工程保留已弃用的 OpenGL ES 接口，方便逐行对照教程。使用真机时需在 Xcode 中配置自己的签名团队。

## 桌面教程在 iOS 上的对应做法

01–27 保留 GLSL ES 1.00 写法。28 起使用 GLSL ES 3.00，顶点属性由 `layout(location = ...)` 指定。课号沿用仓库的顺序。表格最右列是对应的原文章节。

- **模型与纹理**　28–30 课用[自制风车](LearnOpenGLES/LearnOpenGLES/Labs/Models/Windmill.obj)学习导入流程。解析器只支持本例的 OBJ 正索引凸多边形、对象和 MTL 漫反射色，法线按面生成。环境光示例从[程序生成的天空和地面](LearnOpenGLES/LearnOpenGLES/Labs/LSEnvironment.m)获取线性辐射值。所有资源随应用打包。
- **管线差异**　39 课在 CPU 展开图元，45 课逐面绘制点光源的六张深度图，72 课分两遍累积颜色和透射率。78 课在 CPU 自适应细分三角形，79 课保存和恢复缓冲绑定，80 课用片元着色器在两张纹理间交替更新网格。这些课演示桌面版对应的算法，代码只调用 ES 3.0 接口。
- **渲染精度**　部分多遍渲染示例需要可用作颜色附件的半浮点纹理。48、49、81 课共享一个高亮场景，便于比较曝光、可分离模糊与金字塔滤波。54、55 课在 CPU 预积分小尺寸贴图，82 课用 8 × 8 个样本对矩形光源做数值积分。
- **实战素材**　57 课用 Core Text 生成可打印 ASCII 字形图集。58–70 课是原创小游戏“星港巡航”，用飞船和两组信标练习教程中的 2D 技术。拖动飞船控制反弹方向，绿色芯片可临时增加宽度。第 61 课轻触切换布局，第 68 课起轻触开关短音效，默认静音。第 70 课通关或耗尽能量后轻触重开。

## 学习路线

首次阅读可以先看 [02 的顶点缓冲](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/LSTriangleView.m)，再分别打开顶点着色器和片元着色器。第 03、04 课的画面相同，重点是比较 `glDrawArrays` 和 `glDrawElements` 的输入。后面的每一行都能直接打开对应的代码和渲染图。

### 图元与着色器

| 画面 | 示例与源码 | 着色器 | 观察或动手试试 | 教程 |
| --- | --- | --- | --- | --- |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/01.png" width="72" alt="第一个窗口"> | [01 第一个窗口](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/FirstView/LSFirstView.m) | — | 观察绿色清屏，先不加载着色器。 | [Hello Window](https://learnopengl.com/Getting-started/Hello-Window) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/02.png" width="72" alt="第一个三角形"> | [02 第一个三角形](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/LSTriangleView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/Triangle.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/Triangle.fsh) | 改动顶部顶点的 y，观察轮廓。 | [Hello Triangle](https://learnopengl.com/Getting-started/Hello-Triangle) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/03.png" width="72" alt="用六个顶点画矩形"> | [03 用六个顶点画矩形](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/LSRectangleView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/Triangle.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/Triangle.fsh) | 找出对角线上重复出现的两个顶点。 | [Hello Triangle](https://learnopengl.com/Getting-started/Hello-Triangle) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/04.png" width="72" alt="用索引画矩形"> | [04 用索引画矩形](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/LSRectangleIndexView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/Triangle.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/Triangle.fsh) | 对照上一课，四个顶点配六个索引。 | [Hello Triangle](https://learnopengl.com/Getting-started/Hello-Triangle) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/05.png" width="72" alt="两种三角形"> | [05 两种三角形](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/LSTwoTriangleView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/Triangle.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/Triangle.fsh) · [黄色](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/Triangle2.fsh) | 左边画线框，右边画实心三角形。 | [Hello Triangle](https://learnopengl.com/Getting-started/Hello-Triangle) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/06.png" width="72" alt="随时间变色"> | [06 随时间变色](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/AnimationColorTriangle/LSAnimationColorView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/AnimationColorTriangle/AnimationTriangle.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/AnimationColorTriangle/AnimationTriangle.fsh) | 暂停观察绿色分量随时间的变化。 | [Shaders](https://learnopengl.com/Getting-started/Shaders) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/07.png" width="72" alt="三色渐变"> | [07 三色渐变](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/GradientTriangle/LSGradientTriangleView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/GradientTriangle/GradientTriangle.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/GradientTriangle/GradientTriangle.fsh) | 比较三个顶点和三角形中心的颜色。 | [Shaders](https://learnopengl.com/Getting-started/Shaders) |

### 纹理与变换

| 画面 | 示例与源码 | 着色器 | 观察或动手试试 | 教程 |
| --- | --- | --- | --- | --- |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/08.png" width="72" alt="纹理与顶点色"> | [08 纹理与顶点色](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/SampleTexture/LSSampleTextureView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/SampleTexture/SampleTexture.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/SampleTexture/SampleTexture.fsh) | 观察顶点色如何影响木箱的四角。 | [Textures](https://learnopengl.com/Getting-started/Textures) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/09.png" width="72" alt="混合两张纹理"> | [09 混合两张纹理](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/BlendTexture/LSBlendTextureView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/BlendTexture/BlendTexture.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/BlendTexture/BlendTexture.fsh) | 两张纹理各用一个采样器，笑脸占 20%。 | [Textures](https://learnopengl.com/Getting-started/Textures) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/10.png" width="72" alt="纹理环绕"> | [10 纹理环绕](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/BlendTexture/LSFourFaceTextureView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/BlendTexture/BlendTexture.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/BlendTexture/BlendTexture.fsh) | 同一组 UV 下，木箱边缘拉伸，笑脸重复四次。 | [Textures](https://learnopengl.com/Getting-started/Textures) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/11.png" width="72" alt="调节混合比例"> | [11 调节混合比例](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/FlexableMixTexture/LSFlexableMixTextureView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/FlexableMixTexture/FlexableMixTexture.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/FlexableMixTexture/FlexableMixTexture.fsh) | 拖动滑块比较 0、0.2 和 1。 | [Textures](https://learnopengl.com/Getting-started/Textures) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/12.png" width="72" alt="二维旋转"> | [12 二维旋转](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/SampleTransformation/LSSampleTransformationView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/SampleTransformation/SampleTransformation.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/SampleTransformation/SampleTransformation.fsh) | 在旋转前后分别加上平移，比较变换顺序。 | [Transformations](https://learnopengl.com/Getting-started/Transformations) |

### 三维空间与摄像机

| 画面 | 示例与源码 | 着色器 | 观察或动手试试 | 教程 |
| --- | --- | --- | --- | --- |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/13.png" width="72" alt="进入三维空间"> | [13 进入三维空间](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/3DCoordLinate/LS3DCoordinateView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/3DCoordLinate/3DCoordinate.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/3DCoordLinate/3DCoordinate.fsh) | 观察倾斜平面远端的透视缩短。 | [Coordinate Systems](https://learnopengl.com/Getting-started/Coordinate-Systems) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/14.png" width="72" alt="旋转的立方体"> | [14 旋转的立方体](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/3DCube/LS3DCubeView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/3DCube/3DCube.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/3DCube/3DCube.fsh) | 关闭深度测试，观察哪些面互相遮挡。 | [Coordinate Systems](https://learnopengl.com/Getting-started/Coordinate-Systems) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/15.png" width="72" alt="多个立方体"> | [15 多个立方体](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/More3DCube/LSMore3DCubeView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/More3DCube/More3DCube.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/More3DCube/More3DCube.fsh) | 模型矩阵不同，十个箱子共用一个 VBO。 | [Coordinate Systems](https://learnopengl.com/Getting-started/Coordinate-Systems) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/16.png" width="72" alt="环绕摄像机"> | [16 环绕摄像机](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/3DCubeCamera/LS3DCubeCameraView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/3DCubeCamera/3DCubeCamera.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/3DCubeCamera/3DCubeCamera.fsh) | 摄像机沿圆周运动，始终看向原点。 | [Camera](https://learnopengl.com/Getting-started/Camera) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/17.png" width="72" alt="手势移动摄像机"> | [17 手势移动摄像机](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MoveCamera/LSMoveCameraView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MoveCamera/MoveCamera.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MoveCamera/MoveCamera.fsh) | 左右平移、上下前后移动，双击复位。 | [Camera](https://learnopengl.com/Getting-started/Camera) |

### 材质与光照贴图

| 画面 | 示例与源码 | 着色器 | 观察或动手试试 | 教程 |
| --- | --- | --- | --- | --- |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/18.png" width="72" alt="物体颜色与光色"> | [18 物体颜色与光色](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/ColorScene/LSColorSceneView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/ColorScene/ColorScene.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/ColorScene/ColorScene.fsh) | 观察光源颜色与物体颜色如何相乘。 | [Colors](https://learnopengl.com/Lighting/Colors) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/19.png" width="72" alt="基础光照"> | [19 基础光照](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/BaseLighting/LSBaseLightingView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/BaseLighting/BaseLighting.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/BaseLighting/BaseLighting.fsh) | 分别观察环境光、漫反射和镜面反射。 | [Basic Lighting](https://learnopengl.com/Lighting/Basic-Lighting) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/20.png" width="72" alt="材质"> | [20 材质](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Materials/LSMaterialView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Materials/Material.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Materials/Material.fsh) | 修改 shininess，比较高光范围。 | [Materials](https://learnopengl.com/Lighting/Materials) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/21.png" width="72" alt="光照贴图"> | [21 光照贴图](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/LightingMaps/LSLightingMapView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/LightingMaps/LightingMap.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/LightingMaps/LightingMap.fsh) | 对照木板与金属边框的高光差异。 | [Lighting maps](https://learnopengl.com/Lighting/Lighting-maps) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/22.png" width="72" alt="发光文字"> | [22 发光文字](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/LightingText/LSLightingTextView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/LightingText/LightingText.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/LightingText/LightingText.fsh) | 观察暗面仍然可见的绿色字符。 | [Lighting maps](https://learnopengl.com/Lighting/Lighting-maps) |

### 光源与场景

| 画面 | 示例与源码 | 着色器 | 观察或动手试试 | 教程 |
| --- | --- | --- | --- | --- |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/23.png" width="72" alt="平行光"> | [23 平行光](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/DirectionalLight/LSDirectionalLightView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/DirectionalLight/DirectionalLight.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/DirectionalLight/DirectionalLight.fsh) | 初始视野为 64°，方便比较不同位置的箱子。拖动相机，再双击复位。 | [Light casters](https://learnopengl.com/Lighting/Light-casters) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/24.png" width="72" alt="点光源"> | [24 点光源](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/PointLight/LSPointLightView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/PointLight/PointLight.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/PointLight/PointLight.fsh) | 比较不同距离的箱子受光强度。 | [Light casters](https://learnopengl.com/Lighting/Light-casters) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/25.png" width="72" alt="手电筒"> | [25 手电筒](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/FlashLight/LSFlashLightView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/FlashLight/FlashLight.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/FlashLight/FlashLight.fsh) | 观察内外锥角之间的柔和过渡。 | [Light casters](https://learnopengl.com/Lighting/Light-casters) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/26.png" width="72" alt="多光源"> | [26 多光源](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MultiLight/LSMultiLightView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MultiLight/MultiLight.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MultiLight/MultiLight.fsh) | 比较固定的点光源和跟随相机的手电筒。 | [Multiple lights](https://learnopengl.com/Lighting/Multiple-lights) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/27.png" width="72" alt="暖色多光源场景"> | [27 暖色多光源场景](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MultipleLight/LSMultipleLightView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MultipleLight/MultipleLight.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MultipleLight/MultipleLight.fsh) | 观察彩色点光源，拖动改变环绕角度和半径。 | [Multiple lights](https://learnopengl.com/Lighting/Multiple-lights) |

### 模型加载

| 画面 | 示例与源码 | 着色器或相关实现 | 观察或动手试试 | 教程 |
| --- | --- | --- | --- | --- |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/28.png" width="72" alt="解读模型文件"> | [28 解读模型文件](LearnOpenGLES/LearnOpenGLES/Labs/LSModelLoadingView.m) | [Solid.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.vsh) · [Solid.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.fsh) | 观察风车的线框。加载器把 OBJ 的一基索引转换为零基索引，再把多边形拆成三角形。这里用小型 OBJ 解析器练习 Assimp 的导入步骤。 | [Assimp](https://learnopengl.com/Model-Loading/Assimp) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/29.png" width="72" alt="网格与索引"> | [29 网格与索引](LearnOpenGLES/LearnOpenGLES/Labs/LSModelLoadingView.m) | [Solid.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.vsh) · [Solid.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.fsh) | 颜色表示法线方向。一个位置在相邻的硬边面上对应不同的法线，比较面内共享和面间拆分的顶点。 | [Mesh](https://learnopengl.com/Model-Loading/Mesh) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/30.png" width="72" alt="组合模型"> | [30 组合模型](LearnOpenGLES/LearnOpenGLES/Labs/LSModelLoadingView.m) | [Solid.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.vsh) · [Solid.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.fsh) | 塔身与叶片共享模型空间。叶片以轮轴为中心旋转，各部分的颜色来自 MTL 文件。 | [Model](https://learnopengl.com/Model-Loading/Model) |

### 高级 OpenGL · 测试与混合

| 画面 | 示例与源码 | 着色器或相关实现 | 观察或动手试试 | 教程 |
| --- | --- | --- | --- | --- |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/31.png" width="72" alt="深度测试"> | [31 深度测试](LearnOpenGLES/LearnOpenGLES/Labs/Pipeline.m) | [Solid.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.vsh) · [Solid.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.fsh) | 两半都先画近处的珊瑚色箱子，再画远处的蓝箱子。左边关闭深度测试，右边启用。比较相交区域。 | [Depth testing](https://learnopengl.com/Advanced-OpenGL/Depth-testing) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/32.png" width="72" alt="模板描边"> | [32 模板描边](LearnOpenGLES/LearnOpenGLES/Labs/Pipeline.m) | [Solid.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.vsh) · [Solid.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.fsh) | 先把物体覆盖的像素写成 1，再放大模型，仅在模板不为 1 的区域绘制金色轮廓。 | [Stencil testing](https://learnopengl.com/Advanced-OpenGL/Stencil-testing) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/33.png" width="72" alt="半透明叠加"> | [33 半透明叠加](LearnOpenGLES/LearnOpenGLES/Labs/Pipeline.m) | [Solid.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.vsh) · [Solid.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.fsh) | 三层半透明玻璃在深度方向交错。先画不透明物体，关闭深度写入，再按相机距离从远到近混合。 | [Blending](https://learnopengl.com/Advanced-OpenGL/Blending) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/34.png" width="72" alt="正面和背面"> | [34 正面和背面](LearnOpenGLES/LearnOpenGLES/Labs/Pipeline.m) | [Solid.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.vsh) · [Faces.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Faces.fsh) | 同一立方体分左右两次绘制。左半剔除背面，右半剔除正面，观察箱子内壁和外壁的区别。 | [Face culling](https://learnopengl.com/Advanced-OpenGL/Face-culling) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/35.png" width="72" alt="帧缓冲与卷积"> | [35 帧缓冲与卷积](LearnOpenGLES/LearnOpenGLES/Labs/Pipeline.m) | [Solid.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.fsh) · [Edges.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Edges.fsh) | 先将场景渲染到纹理，再取邻域样本。左半保留原图，右半显示亮度梯度得到的轮廓。 | [Framebuffers](https://learnopengl.com/Advanced-OpenGL/Framebuffers) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/36.png" width="72" alt="天空盒与反射"> | [36 天空盒与反射](LearnOpenGLES/LearnOpenGLES/Labs/Pipeline.m) | [Screen.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Screen.vsh) · [Sky.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Sky.fsh) | 六个方向组成一张环境贴图。比较背景射线与球面反射方向在同一张立方体贴图中的采样结果。 | [Cubemaps](https://learnopengl.com/Advanced-OpenGL/Cubemaps) |

### 高级 OpenGL · 数据与绘制

| 画面 | 示例与源码 | 着色器或相关实现 | 观察或动手试试 | 教程 |
| --- | --- | --- | --- | --- |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/37.png" width="72" alt="分段更新缓冲"> | [37 分段更新缓冲](LearnOpenGLES/LearnOpenGLES/Labs/Submission.m) | [Flat.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Flat.vsh) · [Flat.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Flat.fsh) | 每帧只更新波形对应的顶点区间。位置和颜色分段存放在同一个缓冲区，注意两个属性的字节偏移。 | [Advanced Data](https://learnopengl.com/Advanced-OpenGL/Advanced-Data) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/38.png" width="72" alt="共享变换"> | [38 共享变换](LearnOpenGLES/LearnOpenGLES/Labs/Submission.m) | [Block.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Block.vsh) · [Bands.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Bands.fsh) | 两套片元着色器共享同一块旋转矩阵。修改一次 Uniform Buffer，两组图形一起转动。 | [Advanced GLSL](https://learnopengl.com/Advanced-OpenGL/Advanced-GLSL) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/39.png" width="72" alt="从点扩展图元"> | [39 从点扩展图元](LearnOpenGLES/LearnOpenGLES/Labs/Submission.m) | [Flat.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Flat.vsh) · [Flat.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Flat.fsh) | 从一组锚点生成房屋的墙面和屋顶。ES 3.0 没有几何着色器，这里在 CPU 上展开顶点后一次提交。 | [Geometry Shader](https://learnopengl.com/Advanced-OpenGL/Geometry-Shader) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/40.png" width="72" alt="实例化绘制"> | [40 实例化绘制](LearnOpenGLES/LearnOpenGLES/Labs/Submission.m) | [Instance.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Instance.vsh) · [Flat.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Flat.fsh) | 每个风车只存一份叶片几何。每实例属性提供位置、大小和相位，在一次绘制中生成不同转速。 | [Instancing](https://learnopengl.com/Advanced-OpenGL/Instancing) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/41.png" width="72" alt="多重采样抗锯齿"> | [41 多重采样抗锯齿](LearnOpenGLES/LearnOpenGLES/Labs/Submission.m) | [Flat.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Flat.vsh) · [Copy.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Copy.fsh) | 左侧每像素单采样，右侧用多采样渲染缓冲再解析到单采样颜色纹理。比较细长斜线的台阶。 | [Anti Aliasing](https://learnopengl.com/Advanced-OpenGL/Anti-Aliasing) |

### 高级光照 · 阴影与表面

| 画面 | 示例与源码 | 着色器或相关实现 | 观察或动手试试 | 教程 |
| --- | --- | --- | --- | --- |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/42.png" width="72" alt="两种高光模型"> | [42 两种高光模型](LearnOpenGLES/LearnOpenGLES/Labs/Surface.m) | [Gloss.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Gloss.fsh) | 同一组光照参数下，左球用反射向量，右球用半程向量。观察高光范围和移动轨迹。 | [Advanced Lighting](https://learnopengl.com/Advanced-Lighting/Advanced-Lighting) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/43.png" width="72" alt="在线性空间计算光照"> | [43 在线性空间计算光照](LearnOpenGLES/LearnOpenGLES/Labs/Surface.m) | [Gamma.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Gamma.fsh) | 上排直接在编码值上乘亮度，下排先解码、在线性空间计算再编码。比较暗部的层次。 | [Gamma Correction](https://learnopengl.com/Advanced-Lighting/Gamma-Correction) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/44.png" width="72" alt="平行光阴影"> | [44 平行光阴影](LearnOpenGLES/LearnOpenGLES/Labs/Shadows.m) | [Depth.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Depth.fsh) · [Shadow.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Shadow.fsh) | 先从光源视角记录最近深度，再从相机视角比较。调整偏移量，观察自阴影和阴影悬浮的取舍。 | [Shadow Mapping](https://learnopengl.com/Advanced-Lighting/Shadows/Shadow-Mapping) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/45.png" width="72" alt="点光源阴影"> | [45 点光源阴影](LearnOpenGLES/LearnOpenGLES/Labs/Shadows.m) | [Depth.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Depth.fsh) · [Shadow.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Shadow.fsh) | 依次渲染立方体贴图的六个面。用片元到灯的距离和对应方向上的最近遮挡距离比较。 | [Point Shadows](https://learnopengl.com/Advanced-Lighting/Shadows/Point-Shadows) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/46.png" width="72" alt="法线贴图"> | [46 法线贴图](LearnOpenGLES/LearnOpenGLES/Labs/Surface.m) | [Brick.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Brick.fsh) | 左侧使用几何法线，右侧采样砖墙法线贴图。观察光源经过砖缝时的明暗变化。 | [Normal Mapping](https://learnopengl.com/Advanced-Lighting/Normal-Mapping) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/47.png" width="72" alt="视差遮蔽映射"> | [47 视差遮蔽映射](LearnOpenGLES/LearnOpenGLES/Labs/Surface.m) | [Brick.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Brick.fsh) | 左侧只改变法线，右侧沿切线空间视线穿过多层高度，观察砖缝相对表面的位移。 | [Parallax Mapping](https://learnopengl.com/Advanced-Lighting/Parallax-Mapping) |

### 高级光照 · 多遍渲染

| 画面 | 示例与源码 | 着色器或相关实现 | 观察或动手试试 | 教程 |
| --- | --- | --- | --- | --- |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/48.png" width="72" alt="高动态范围"> | [48 高动态范围](LearnOpenGLES/LearnOpenGLES/Labs/Glow.m) | [Neon.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Neon.fsh) · [Tone.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Tone.fsh) | 同一张高亮场景，左半直接截断，右半按曝光做色调映射，观察灯芯附近的颜色。 | [HDR](https://learnopengl.com/Advanced-Lighting/HDR) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/49.png" width="72" alt="泛光"> | [49 泛光](LearnOpenGLES/LearnOpenGLES/Labs/Glow.m) | [Blur.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Blur.fsh) · [Tone.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Tone.fsh) | 从 HDR 颜色中提取亮部，先横向、再纵向模糊，最后和原图相加。左半保留无泛光结果。 | [Bloom](https://learnopengl.com/Advanced-Lighting/Bloom) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/50.png" width="72" alt="延迟着色"> | [50 延迟着色](LearnOpenGLES/LearnOpenGLES/Labs/Deferred.m) | [GBuffer.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/GBuffer.fsh) · [Deferred.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Deferred.fsh) | 几何阶段同时写出颜色、法线和位置。左边展示三张中间结果，右边在屏幕空间累加多盏点光源。 | [Deferred Shading](https://learnopengl.com/Advanced-Lighting/Deferred-Shading) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/51.png" width="72" alt="屏幕空间环境光遮蔽"> | [51 屏幕空间环境光遮蔽](LearnOpenGLES/LearnOpenGLES/Labs/Deferred.m) | [GBuffer.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/GBuffer.fsh) · [Occlusion.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Occlusion.fsh) | 在观察空间沿法线半球采样并重新投影。左边显示遮蔽因子，右边把遮蔽应用到环境光，留意接触面。 | [SSAO](https://learnopengl.com/Advanced-Lighting/SSAO) |

### PBR · 材质与环境光

| 画面 | 示例与源码 | 着色器或相关实现 | 观察或动手试试 | 教程 |
| --- | --- | --- | --- | --- |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/52.png" width="72" alt="金属度与粗糙度"> | [52 金属度与粗糙度](LearnOpenGLES/LearnOpenGLES/Labs/PBR.m) | [BRDF.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/BRDF.fsh) | 每一列向右增加粗糙度，每一行向上增加金属度。比较介电材质的漫反射与金属的有色反射。 | [Theory](https://learnopengl.com/PBR/Theory) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/53.png" width="72" alt="微表面直接光照"> | [53 微表面直接光照](LearnOpenGLES/LearnOpenGLES/Labs/PBR.m) | [BRDF.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/BRDF.fsh) | 左右两盏灯照亮不同材质的球体。比较法线分布、几何遮蔽和菲涅耳项如何共同塑造高光。 | [Lighting](https://learnopengl.com/PBR/Lighting) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/54.png" width="72" alt="漫反射环境光"> | [54 漫反射环境光](LearnOpenGLES/LearnOpenGLES/Labs/PBR.m) | [IBL.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/IBL.fsh) · [LSEnvironment.m](LearnOpenGLES/LearnOpenGLES/Labs/LSEnvironment.m) | 按法线方向对环境贴图做余弦加权积分。球的上半部受天空影响，下半部接收地面反射光。 | [Diffuse irradiance](https://learnopengl.com/PBR/IBL/Diffuse-irradiance) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/55.png" width="72" alt="镜面环境光"> | [55 镜面环境光](LearnOpenGLES/LearnOpenGLES/Labs/PBR.m) | [IBL.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/IBL.fsh) · [LSEnvironment.m](LearnOpenGLES/LearnOpenGLES/Labs/LSEnvironment.m) | 按粗糙度选择预过滤环境的 mip 层，再按视角和粗糙度查询 BRDF 积分表。比较反射从清晰到模糊的变化。 | [Specular IBL](https://learnopengl.com/PBR/IBL/Specular-IBL) |

### 实战 · 调试与文字

| 画面 | 示例与源码 | 着色器或相关实现 | 观察或动手试试 | 教程 |
| --- | --- | --- | --- | --- |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/56.png" width="72" alt="定位绘制错误"> | [56 定位绘制错误](LearnOpenGLES/LearnOpenGLES/Labs/Practice.m) | [Solid.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.fsh) · [Batch.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Batch.fsh) | 左边显示正确设置的状态，右边演示一次无效枚举被捕获并清除。下方图形验证之后的绘制仍能完成。 | [Debugging](https://learnopengl.com/In-Practice/Debugging) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/57.png" width="72" alt="文字渲染"> | [57 文字渲染](LearnOpenGLES/LearnOpenGLES/Labs/Practice.m) | [LSBatch.m](LearnOpenGLES/LearnOpenGLES/Labs/LSBatch.m) · [Batch.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Batch.fsh) | 把字体栅格化为单通道图集，按字形的基线和前进量排版。放大观察大字和小字共用的透明边缘。 | [Text Rendering](https://learnopengl.com/In-Practice/Text-Rendering) |

### 实战 · 星港巡航

| 画面 | 示例与源码 | 着色器或相关实现 | 观察或动手试试 | 教程 |
| --- | --- | --- | --- | --- |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/58.png" width="72" alt="星港巡航"> | [58 星港巡航](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitView.m) | [LSOrbitGame.m](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitGame.m) · [LSOrbitAssets.m](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitAssets.m) | 左右拖动飞船接住能量球，点亮所有信标。碰到边界时球会反弹，漏接会失去一格能量。结束后轻触重开。 | [Breakout](https://learnopengl.com/In-Practice/2D-Game/Breakout) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/59.png" width="72" alt="搭建固定步长循环"> | [59 搭建固定步长循环](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitView.m) | [LSOrbitGame.m](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitGame.m) | 拖动飞船。绘制时钟与逻辑时钟分开，模拟以每秒 120 步更新。背景星点展示世界坐标到屏幕的映射。 | [Setting up](https://learnopengl.com/In-Practice/2D-Game/Setting-up) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/60.png" width="72" alt="绘制精灵"> | [60 绘制精灵](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitAssets.m) | [Batch.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Batch.vsh) · [Batch.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Batch.fsh) | 飞船、信标和能量球取自同一张程序生成的图集，使用不同 UV 区域。观察它们的尺寸、朝向和透明边缘。 | [Rendering Sprites](https://learnopengl.com/In-Practice/2D-Game/Rendering-Sprites) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/61.png" width="72" alt="读取关卡"> | [61 读取关卡](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitGame.m) | [Orbits.json](LearnOpenGLES/LearnOpenGLES/Labs/Models/Orbits.json) | 轻触切换弧线与双翼星阵。两种布局从同一份关卡文件载入，用归一化坐标定位信标。 | [Levels](https://learnopengl.com/In-Practice/2D-Game/Levels) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/62.png" width="72" alt="能量球运动"> | [62 能量球运动](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitGame.m) | [LSOrbitView.m](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitView.m) | 左右拖动飞船，观察球沿速度方向运动。在边界只反转法向分量，切向速度保持不变。 | [Ball](https://learnopengl.com/In-Practice/2D-Game/Collisions/Ball) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/63.png" width="72" alt="检测碰撞"> | [63 检测碰撞](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitGame.m) | [LSOrbitView.m](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitView.m) | 能量球与信标重叠时信标变亮。本课保留穿透，便于看清碰撞检测与响应的分工。 | [Collision detection](https://learnopengl.com/In-Practice/2D-Game/Collisions/Collision-detection) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/64.png" width="72" alt="碰撞响应"> | [64 碰撞响应](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitGame.m) | [LSOrbitView.m](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitView.m) | 碰撞后点亮信标并反射速度。调整接球位置，可以改变球离开飞船的角度。 | [Collision resolution](https://learnopengl.com/In-Practice/2D-Game/Collisions/Collision-resolution) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/65.png" width="72" alt="粒子尾迹"> | [65 粒子尾迹](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitGame.m) | [Batch.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Batch.fsh) | 沿运动轨迹发射粒子。每颗粒子有自己的出生时间和漂移速度，透明度随剩余寿命递减。 | [Particles](https://learnopengl.com/In-Practice/2D-Game/Particles) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/66.png" width="72" alt="离屏后处理"> | [66 离屏后处理](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitView.m) | [Orbit.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Orbit.fsh) | 先把星港绘制到离屏纹理，再通过全屏片元着色器添加扫描线与暗角。观察边缘和中央的亮度。 | [Postprocessing](https://learnopengl.com/In-Practice/2D-Game/Postprocessing) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/67.png" width="72" alt="收集增益"> | [67 收集增益](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitGame.m) | [LSOrbitView.m](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitView.m) | 用飞船接住下落的绿色芯片。增益会暂时扩宽接球范围，倒计时结束后恢复。 | [Powerups](https://learnopengl.com/In-Practice/2D-Game/Powerups) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/68.png" width="72" alt="碰撞音效"> | [68 碰撞音效](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitAssets.m) | [LSOrbitView.m](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitView.m) | 轻触打开音效，左右拖动接球。碰撞和收集使用不同的短音效，再次轻触关闭。默认静音。 | [Audio](https://learnopengl.com/In-Practice/2D-Game/Audio) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/69.png" width="72" alt="绘制计分板"> | [69 绘制计分板](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitView.m) | [LSBatch.m](LearnOpenGLES/LearnOpenGLES/Labs/LSBatch.m) · [Batch.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Batch.fsh) | 左上角显示已点亮的信标，右上显示剩余能量。文字最后绘制，不受场景后处理影响。 | [Render text](https://learnopengl.com/In-Practice/2D-Game/Render-text) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/70.png" width="72" alt="星港巡航 · 完整挑战"> | [70 星港巡航 · 完整挑战](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitView.m) | [LSOrbitGame.m](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitGame.m) · [Orbit.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Orbit.fsh) | 拖动飞船控制反弹角，接住增益并点亮两关的全部信标。轻触切换音效，胜利或能量耗尽后轻触重新开始。 | [Final thoughts](https://learnopengl.com/In-Practice/2D-Game/Final-thoughts) |

### 专题 · 透明与骨骼

| 画面 | 示例与源码 | 着色器或相关实现 | 观察或动手试试 | 教程 |
| --- | --- | --- | --- | --- |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/71.png" width="72" alt="透明物体的顺序依赖"> | [71 透明物体的顺序依赖](LearnOpenGLES/LearnOpenGLES/Labs/Transparency.m) | [Layers.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Layers.fsh) | 两组相同的半透明面片按相反顺序提交。对比交叠处的颜色，观察普通 Alpha 混合的顺序依赖。 | [Introduction](https://learnopengl.com/Guest-Articles/2020/OIT/Introduction) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/72.png" width="72" alt="加权混合透明"> | [72 加权混合透明](LearnOpenGLES/LearnOpenGLES/Labs/Transparency.m) | [Layers.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Layers.fsh) · [Composite.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Composite.fsh) | 用两个绘制阶段分别累积加权颜色与透射率。左右两组采用相反提交顺序，应产生一致的混合结果。 | [Weighted Blended](https://learnopengl.com/Guest-Articles/2020/OIT/Weighted-Blended) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/73.png" width="72" alt="骨骼蒙皮"> | [73 骨骼蒙皮](LearnOpenGLES/LearnOpenGLES/Labs/Skin.m) | [Skin.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Skin.vsh) · [Flat.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Flat.fsh) | 两节骨骼带动一条柔性尾鳍。观察关节附近的顶点如何按权重混合两套骨骼矩阵。 | [Skeletal Animation](https://learnopengl.com/Guest-Articles/2020/Skeletal-Animation) |

### 专题 · 场景与曲面

| 画面 | 示例与源码 | 着色器或相关实现 | 观察或动手试试 | 教程 |
| --- | --- | --- | --- | --- |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/74.png" width="72" alt="级联阴影"> | [74 级联阴影](LearnOpenGLES/LearnOpenGLES/Labs/Shadows.m) | [Depth.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Depth.fsh) · [Shadow.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Shadow.fsh) | 近处和远处使用不同覆盖范围的光源矩阵与深度纹理。用冷暖色标出相机深度分区。 | [CSM](https://learnopengl.com/Guest-Articles/2021/CSM) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/75.png" width="72" alt="场景图"> | [75 场景图](LearnOpenGLES/LearnOpenGLES/Labs/Scene.m) | [Solid.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.vsh) · [Solid.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.fsh) | 行星绕恒星运动，卫星继承行星的平移。自转和公转使用独立节点，避免缩放传递到子轨道。 | [Scene Graph](https://learnopengl.com/Guest-Articles/2021/Scene/Scene-Graph) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/76.png" width="72" alt="视锥剔除"> | [76 视锥剔除](LearnOpenGLES/LearnOpenGLES/Labs/Scene.m) | [Frustum.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Frustum.fsh) · [Solid.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.fsh) | 左边从上方显示候选物体与相机视锥，右边只提交与视锥相交的物体。观察边界处包围球的判断。 | [Frustum Culling](https://learnopengl.com/Guest-Articles/2021/Scene/Frustum-Culling) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/77.png" width="72" alt="高度场地形"> | [77 高度场地形](LearnOpenGLES/LearnOpenGLES/Labs/Terrain.m) | [Terrain.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Terrain.vsh) · [Terrain.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Terrain.fsh) | 对规则网格的顶点采样高度场，用相邻样本估算法线。观察山脊和海岸线的起伏。 | [Height map](https://learnopengl.com/Guest-Articles/2021/Tessellation/Height-map) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/78.png" width="72" alt="自适应曲面细分"> | [78 自适应曲面细分](LearnOpenGLES/LearnOpenGLES/Labs/Terrain.m) | [Terrain.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Terrain.vsh) · [Terrain.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Terrain.fsh) | ES 3.0 没有曲面细分阶段。在 CPU 按高度变化细分三角形，叠加线框观察不同区域的密度。 | [Tessellation](https://learnopengl.com/Guest-Articles/2021/Tessellation/Tessellation) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/79.png" width="72" alt="隔离绑定状态"> | [79 隔离绑定状态](LearnOpenGLES/LearnOpenGLES/Labs/Parallel.m) | [Flat.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Flat.vsh) · [Flat.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Flat.fsh) | ES 3.0 没有桌面直接状态访问。更新第二个缓冲时保存并恢复绑定，让两组曲线拥有独立的数据。 | [DSA](https://learnopengl.com/Guest-Articles/2021/DSA) |

### 专题 · 并行计算与光照

| 画面 | 示例与源码 | 着色器或相关实现 | 观察或动手试试 | 教程 |
| --- | --- | --- | --- | --- |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/80.png" width="72" alt="并行更新二维网格"> | [80 并行更新二维网格](LearnOpenGLES/LearnOpenGLES/Labs/Parallel.m) | [Wave.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Wave.fsh) · [Water.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Water.fsh) | ES 3.0 没有计算着色器。每个片元读取上一张纹理的相邻网格，将波动方程的下一步写入另一张纹理。 | [Introduction](https://learnopengl.com/Guest-Articles/2022/Compute-Shaders/Introduction) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/81.png" width="72" alt="多尺度泛光"> | [81 多尺度泛光](LearnOpenGLES/LearnOpenGLES/Labs/Glow.m) | [Blur.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Blur.fsh) · [Tone.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Tone.fsh) | 用多个分辨率的纹理形成金字塔，逐层恢复并叠加能量。对比左侧原图与右侧的宽光晕。 | [Phys. Based Bloom](https://learnopengl.com/Guest-Articles/2022/Phys.-Based-Bloom) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/82.png" width="72" alt="矩形面光源"> | [82 矩形面光源](LearnOpenGLES/LearnOpenGLES/Labs/Parallel.m) | [Area.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Area.fsh) | 将矩形光源划分成小块，按各自的距离、朝向和可见性积分。观察物体的半影随遮挡距离变化。 | [Area Lights](https://learnopengl.com/Guest-Articles/2022/Area-Lights) |

## 从哪一层看代码

- [课程表](LearnOpenGLES/LearnOpenGLES/LSLesson.m) 把课号、视图类和观察提示放在一起。[详情页](LearnOpenGLES/LearnOpenGLES/LSTestViewController.m) 负责布局与播放控制。
- [渲染基类](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Base/LSBaseDisplayLinkView.m) 管理 EAGLContext、颜色与深度缓冲、像素视口和 CADisplayLink。每个示例在 `prepareGL` 里准备资源，在 `drawAtTime:` 里绘制。静态页面只在布局变化或交互时重绘。
- [着色器工具](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Tool/LSShaderTool.m) 在链接前将 position 绑定到 0 号槽。找不到文件、编译或链接失败时，页面与控制台会显示原因。
- [纹理矩形](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Base/LSQuadView.m) 演示交错存放位置和 UV。[立方体](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Base/LSCubeView.m) 追加法线，复用顶点缓冲绘制箱子和光源。法线变换假设模型只有旋转和平移，引入非等比缩放时需要使用法线矩阵。
- [进阶示例公用代码](LearnOpenGLES/LearnOpenGLES/Labs/LSLabView.m) 提供网格上传、离屏目标和全屏三角形。一个文件有多个例子时，可从课程表复制类名，在源码中查找 `@implementation`。例如第 50 课的 `LSDeferredView` 和第 51 课的 `LSSSAOView` 共用几何阶段，观察各自选择的片元着色器。
- [游戏逻辑](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitGame.m) 用每秒 120 步的时钟更新碰撞、粒子、拾取和胜负。[游戏视图](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitView.m) 负责手势、绘制、音效和各课的功能开关。关卡坐标在 [Orbits.json](LearnOpenGLES/LearnOpenGLES/Labs/Models/Orbits.json) 中。

## 验证全部示例

在 Xcode 按 **⌘U**，或在仓库根目录执行以下命令。脚本需要 Python 3 和支持 `xcresulttool get test-results` 的 Xcode 命令行工具。

```bash
./scripts/verify.sh
```

默认优先使用已启动的 iPhone 模拟器。也可运行 `xcrun simctl list devices available`，再用 `./scripts/verify.sh <UDID>` 指定 iPhone 或 iPad 模拟器。

### 在真机上验证

在 Xcode 的 **Devices and Simulators** 中确认设备型号和 UDID。连接并解锁已启用开发者模式的 iPhone 或 iPad，确保 Xcode 已有可用于该设备的开发证书和描述文件。测试目标要求 iOS 17 或更高版本。将下方两个占位值换成本机的团队 ID 和设备 UDID。

```bash
DEVELOPMENT_TEAM="<Team ID>" ./scripts/verify.sh --device "<UDID>"
```

脚本会在指定设备上安装并启动测试应用。团队 ID 仅传给这次构建。运行结束会核对测试报告中的平台与设备 ID。

### 查看结果

每次运行会在 `build/verify.*/` 下保留独立的 `Tests.xcresult`、`summary.json`、`xcodebuild.log` 和按课号排列的 `frames/`。断言失败时也会导出已生成的画面。

[RenderTests.m](LearnOpenGLES/LearnOpenGLESTests/RenderTests.m) 包含 82 个渲染测试和 9 个辅助测试。

- 逐课加载真实资源，检查帧缓冲、GL 错误和提交结果。在提交前用 `glReadPixels` 读取 320 × 320 的画面，保存为 XCTest 附件。第 01 课应为纯绿色，其余课必须有可见内容。
- 用动画时间 0.38 秒的画面对照 [Previews](LearnOpenGLES/LearnOpenGLES/Previews)。任一 RGB 通道相差超过 20 就记作差异像素，占比达到 1.5% 时失败。动画还会对比 1.2 秒的画面。另有图元面积、渐变色、滑块端点、相机移动与复位、深度遮挡、正面和背面、透明顺序依赖、关卡切换和音效开关检查。
- 辅助测试覆盖目录完整性、翻课及暂停继续、缓冲区缩放与视图释放、着色器缺失、视锥边界，以及游戏的碰撞检测、反射、增益、胜负和重开。测试失败、跳过，或课号、参考图与实际出图不一致时，脚本以非零状态退出。音效检查覆盖音频解码、事件和开关，未做扬声器听感判断。

做练习时，主动改变画面可能让图像比对失败。先在测试报告里查看输出，确认改变符合预期，再决定是否更新对应的基准图。验证脚本不会覆盖基准图。不同 GPU 的边缘采样可能略有差异。第 31 课可以先看两个箱子的重叠处，左侧应由后画的蓝箱子覆盖，右侧应看到近处的珊瑚色箱子。

## 参考

教程作者为 Joey de Vries。可查看 [LearnOpenGL 原站](https://learnopengl.com/)、[原教程代码与资源](https://github.com/JoeyDeVries/LearnOpenGL) 和 [中文翻译](https://learnopengl-cn.github.io/)。本仓库保留原有 [LICENSE](LICENSE)，使用第三方素材时请一并核对原作者的许可说明。
