# LearnOpenGLES

用 Objective-C 和 OpenGL ES 3.0 学习 [LearnOpenGL](https://learnopengl.com/Introduction)。同一份工程可在 iPhone、iPad 和搭载 Apple 芯片的 Mac 上运行。**82 个示例**按原站的 8 个章节排列，对应 68 篇教程。每课都有真机渲染图、核心知识点和源码，可配合 [中文译本](https://learnopengl-cn.github.io/) 阅读。

[运行项目](#运行) · [Mac 直接运行](#在-mac-上直接运行) · [逐课看图](#学习路线) · [桌面版与 ES 的差异](#桌面教程在-ios-上的对应做法) · [代码导读](#从哪一层看代码) · [验证全部示例](#验证全部示例)

## 章节目录

| 课号 | LearnOpenGL 章节 | 跳到示例 |
| --- | --- | --- |
| 01–17 | 入门 · Getting started | [01 图元与着色器](#图元与着色器) · [08 纹理与变换](#纹理与变换) · [13 三维空间与摄像机](#三维空间与摄像机) |
| 18–27 | 光照 · Lighting | [18 材质与光照贴图](#材质与光照贴图) · [23 光源与场景](#光源与场景) |
| 28–30 | 模型加载 · Model Loading | [28 从 OBJ 线框到风车动画](#模型加载) |
| 31–41 | 高级 OpenGL · Advanced OpenGL | [31 测试与混合](#高级-opengl--测试与混合) · [37 数据与绘制](#高级-opengl--数据与绘制) |
| 42–51 | 高级光照 · Advanced Lighting | [42 阴影与表面](#高级光照--阴影与表面) · [48 多遍渲染](#高级光照--多遍渲染) |
| 52–55 | 基于物理的渲染 · PBR | [52 材质与环境光](#pbr--材质与环境光) |
| 56–70 | 实战 · In Practice | [56 调试与文字](#实战--调试与文字) · [58 星港巡航](#实战--星港巡航) |
| 71–82 | 技术专题 · Guest Articles | [71 透明与骨骼](#专题--透明与骨骼) · [74 场景与曲面](#专题--场景与曲面) · [80 并行计算与光照](#专题--并行计算与光照) |

## 学习路线

[82 张真机渲染图](docs/iphone) 均由 **iPhone 15 Pro Max（iOS 26.5）** 在同一次 XCTest 运行中生成，82 个渲染测试和 9 个辅助测试全部通过。每张图都取自提交前的帧缓冲，动画统一取第 0.38 秒。点击图片可查看 320 × 320 原图。

每课标题旁的英文链接打开原版教程。第一次阅读建议从第 02 课的顶点和片元着色器开始，再对比第 03、04 课。两张图里的矩形完全相同，差别在于如何向 GPU 提交顶点。

### 图元与着色器

| 真机图 | 示例、教程与核心知识点 |
| :---: | --- |
| [<img src="docs/iphone/01.png" alt="01 整块绿色画布">](docs/iphone/01.png) | **01 第一个窗口** · [Hello Window](https://learnopengl.com/Getting-started/Hello-Window)<br><br>**清空颜色缓冲**　`glClearColor` 设置清屏色，`glClear` 才把绿色写入当前帧缓冲。只改清屏色的红色分量，看看整张画布怎么变。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/FirstView/LSFirstView.m) |
| [<img src="docs/iphone/02.png" alt="02 绿色背景上的橙色三角形">](docs/iphone/02.png) | **02 第一个三角形** · [Hello Triangle](https://learnopengl.com/Getting-started/Hello-Triangle)<br><br>**从顶点到图元**　把三个位置存进顶点缓冲（VBO），用 `glDrawArrays` 画一个三角形。把顶角的 y 从 0.5 调到 1，尖角就会碰到视口上沿。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/LSTriangleView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/Triangle.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/Triangle.fsh) |
| [<img src="docs/iphone/03.png" alt="03 两个三角形拼出的橙色矩形">](docs/iphone/03.png) | **03 用六个顶点画矩形** · [Hello Triangle](https://learnopengl.com/Getting-started/Hello-Triangle)<br><br>**三角形装配**　`GL_TRIANGLES` 每三个顶点组成一个三角形。矩形只有四个角，找找共享对角线的两个端点各写了几次。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/LSRectangleView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/Triangle.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/Triangle.fsh) |
| [<img src="docs/iphone/04.png" alt="04 四个顶点通过索引拼出同样的矩形">](docs/iphone/04.png) | **04 用索引画矩形** · [Hello Triangle](https://learnopengl.com/Getting-started/Hello-Triangle)<br><br>**索引绘制**　索引缓冲（EBO）用六个索引引用四个顶点。`glDrawElements` 的数量参数填索引数，改成 3 就只剩半个矩形。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/LSRectangleIndexView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/Triangle.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/Triangle.fsh) |
| [<img src="docs/iphone/05.png" alt="05 左侧橙色线框和右侧黄色实心三角形">](docs/iphone/05.png) | **05 两种三角形** · [Hello Triangle](https://learnopengl.com/Getting-started/Hello-Triangle)<br><br>**图元模式与着色器**　左侧用 `GL_LINE_LOOP` 连起轮廓，右侧用 `GL_TRIANGLES` 填满内部。只改左边的图元模式，填充后仍是橙色。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/LSTwoTriangleView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/Triangle.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/Triangle.fsh) · [黄色片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Triangle/Triangle2.fsh) |
| [<img src="docs/iphone/06.png" alt="06 绿色通道随时间变化的三角形">](docs/iphone/06.png) | **06 随时间变色** · [Shaders](https://learnopengl.com/Getting-started/Shaders)<br><br>**每帧更新 uniform**　顶点不动，`glUniform4f` 把绿色通道设为 `0.5 + 0.5 × sin(t)`。暂停动画，检查颜色是否停在当前值。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/AnimationColorTriangle/LSAnimationColorView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/AnimationColorTriangle/AnimationTriangle.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/AnimationColorTriangle/AnimationTriangle.fsh) |
| [<img src="docs/iphone/07.png" alt="07 蓝色顶角向左下绿色和右下红色过渡">](docs/iphone/07.png) | **07 三色渐变** · [Shaders](https://learnopengl.com/Getting-started/Shaders)<br><br>**顶点属性插值**　三个顶点分别携带红、绿、蓝。光栅化时，三角形内部的颜色按重心坐标插值，重心处三种分量相等。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/GradientTriangle/LSGradientTriangleView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/GradientTriangle/GradientTriangle.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/GradientTriangle/GradientTriangle.fsh) |

### 纹理与变换

| 真机图 | 示例、教程与核心知识点 |
| :---: | --- |
| [<img src="docs/iphone/08.png" alt="08 四角染上不同颜色的木箱">](docs/iphone/08.png) | **08 纹理与顶点色** · [Textures](https://learnopengl.com/Getting-started/Textures)<br><br>**UV 与纹理采样**　片元着色器用插值后的 UV 采样木箱，再乘上顶点色。去掉乘法可以看清四角的色差来自哪里。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/SampleTexture/LSSampleTextureView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/SampleTexture/SampleTexture.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/SampleTexture/SampleTexture.fsh) |
| [<img src="docs/iphone/09.png" alt="09 木箱上叠着半透明笑脸">](docs/iphone/09.png) | **09 混合两张纹理** · [Textures](https://learnopengl.com/Getting-started/Textures)<br><br>**多纹理与线性插值**　两个采样器分别读纹理单元 0 和 1。`mix` 的权重为 0.2，木箱占 80%，笑脸占 20%。交换输入会怎样？<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/BlendTexture/LSBlendTextureView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/BlendTexture/BlendTexture.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/BlendTexture/BlendTexture.fsh) |
| [<img src="docs/iphone/10.png" alt="10 四个重复的笑脸和拉伸的木箱边缘">](docs/iphone/10.png) | **10 纹理环绕** · [Textures](https://learnopengl.com/Getting-started/Textures)<br><br>**纹理环绕模式**　UV 从 0 延伸到 2。木箱用 `CLAMP_TO_EDGE` 拉伸边缘，笑脸用 `REPEAT` 平铺成四份。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/BlendTexture/LSFourFaceTextureView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/BlendTexture/BlendTexture.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/BlendTexture/BlendTexture.fsh) |
| [<img src="docs/iphone/11.png" alt="11 滑块初值下木箱与笑脸的混合结果">](docs/iphone/11.png) | **11 调节混合比例** · [Textures](https://learnopengl.com/Getting-started/Textures)<br><br>**交互控制混合权重**　滑块把比例传给片元着色器的 uniform。拖到 0 或 1 可单看一张纹理，回到 0.2 可复现第 09 课。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/FlexableMixTexture/LSFlexableMixTextureView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/FlexableMixTexture/FlexableMixTexture.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/FlexableMixTexture/FlexableMixTexture.fsh) |
| [<img src="docs/iphone/12.png" alt="12 绕中心旋转的方形木箱">](docs/iphone/12.png) | **12 二维旋转** · [Transformations](https://learnopengl.com/Getting-started/Transformations)<br><br>**矩阵乘法的顺序**　绕 Z 轴旋转让木箱在平面内转动。给它加一段平移，交换平移和旋转的顺序，比较自转与绕原点公转。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/SampleTransformation/LSSampleTransformationView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/SampleTransformation/SampleTransformation.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/SampleTransformation/SampleTransformation.fsh) |

### 三维空间与摄像机

| 真机图 | 示例、教程与核心知识点 |
| :---: | --- |
| [<img src="docs/iphone/13.png" alt="13 倾斜后远边变短的纹理平面">](docs/iphone/13.png) | **13 进入三维空间** · [Coordinate Systems](https://learnopengl.com/Getting-started/Coordinate-Systems)<br><br>**模型、观察与投影矩阵**　按 `P × V × M × 位置` 从右向左读变换。平面绕 X 轴倾斜后，透视除法让远边看起来更短。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/3DCoordLinate/LS3DCoordinateView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/3DCoordLinate/3DCoordinate.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/3DCoordLinate/3DCoordinate.fsh) |
| [<img src="docs/iphone/14.png" alt="14 可以同时看到三个面的旋转木箱">](docs/iphone/14.png) | **14 旋转的立方体** · [Coordinate Systems](https://learnopengl.com/Getting-started/Coordinate-Systems)<br><br>**深度缓冲**　立方体的六个面由十二个三角形构成。每帧清空深度缓冲，让近处的面挡住远处的面。关闭深度测试再看转角。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/3DCube/LS3DCubeView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/3DCube/3DCube.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/3DCube/3DCube.fsh) |
| [<img src="docs/iphone/15.png" alt="15 远近不同、姿态各异的十个木箱">](docs/iphone/15.png) | **15 多个立方体** · [Coordinate Systems](https://learnopengl.com/Getting-started/Coordinate-Systems)<br><br>**复用几何数据**　十个箱子共用一份顶点数据，每次绘制前更新模型矩阵。找出循环里决定哪些箱子随时间旋转的条件。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/More3DCube/LSMore3DCubeView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/More3DCube/More3DCube.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/More3DCube/More3DCube.fsh) |
| [<img src="docs/iphone/16.png" alt="16 从环绕轨道上看到的木箱群">](docs/iphone/16.png) | **16 环绕摄像机** · [Camera](https://learnopengl.com/Getting-started/Camera)<br><br>**观察矩阵与圆周运动**　用正弦和余弦更新视点的 x、z 坐标，`LookAt` 的目标固定在原点。箱子不动，远近关系随相机改变。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/3DCubeCamera/LS3DCubeCameraView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/3DCubeCamera/3DCubeCamera.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/3DCubeCamera/3DCubeCamera.fsh) |
| [<img src="docs/iphone/17.png" alt="17 平移前的初始视角，中央木箱正面朝向相机">](docs/iphone/17.png) | **17 手势移动摄像机** · [Camera](https://learnopengl.com/Getting-started/Camera)<br><br>**移动视点与视差**　水平拖动改变相机的 x，近处箱子在屏幕上移动得更快。上下拖动改变 z，双击回到初始视点。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MoveCamera/LSMoveCameraView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MoveCamera/MoveCamera.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MoveCamera/MoveCamera.fsh) |

[返回章节目录](#章节目录)

### 材质与光照贴图

| 真机图 | 示例、教程与核心知识点 |
| :---: | --- |
| [<img src="docs/iphone/18.png" alt="18 粉色光源和红色立方体">](docs/iphone/18.png) | **18 物体颜色与光色** · [Colors](https://learnopengl.com/Lighting/Colors)<br><br>**光色与反射率**　物体颜色和光源颜色按 RGB 分量相乘。小方块显示光色，调高光源的绿色分量，比较两块颜色各自的变化。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/ColorScene/LSColorSceneView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/ColorScene/ColorScene.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/ColorScene/ColorScene.fsh) |
| [<img src="docs/iphone/19.png" alt="19 顶面明亮、侧面较暗的立方体">](docs/iphone/19.png) | **19 基础光照** · [Basic Lighting](https://learnopengl.com/Lighting/Basic-Lighting)<br><br>**Phong 光照**　环境光保留暗部，法线和光线方向的点积控制漫反射，视线与反射方向越接近，高光越亮。试着单独输出每一项。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/BaseLighting/LSBaseLightingView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/BaseLighting/BaseLighting.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/BaseLighting/BaseLighting.fsh) |
| [<img src="docs/iphone/20.png" alt="20 彩色光源照亮的红棕色立方体">](docs/iphone/20.png) | **20 材质** · [Materials](https://learnopengl.com/Lighting/Materials)<br><br>**材质参数**　材质分别定义环境、漫反射和镜面反射系数。保持光源运动不变，增大 `shininess`，观察高光如何收窄。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Materials/LSMaterialView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Materials/Material.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Materials/Material.fsh) |
| [<img src="docs/iphone/21.png" alt="21 带金属包边的木箱与白色光源">](docs/iphone/21.png) | **21 光照贴图** · [Lighting maps](https://learnopengl.com/Lighting/Lighting-maps)<br><br>**逐片元材质**　漫反射贴图给出底色，镜面贴图决定各处的高光强度。光源移动时，比较木板和金属边框的反光。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/LightingMaps/LSLightingMapView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/LightingMaps/LightingMap.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/LightingMaps/LightingMap.fsh) |
| [<img src="docs/iphone/22.png" alt="22 暗色木箱表面的绿色发光字符">](docs/iphone/22.png) | **22 发光文字** · [Lighting maps](https://learnopengl.com/Lighting/Lighting-maps)<br><br>**自发光贴图**　第三张纹理的颜色直接加到光照结果上，不乘入射光强度。当光源移开时，暗面上的绿色字符仍然清晰。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/LightingText/LSLightingTextView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/LightingText/LightingText.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/LightingText/LightingText.fsh) |

### 光源与场景

| 真机图 | 示例、教程与核心知识点 |
| :---: | --- |
| [<img src="docs/iphone/23.png" alt="23 平行光下的多组木箱">](docs/iphone/23.png) | **23 平行光** · [Light casters](https://learnopengl.com/Lighting/Light-casters)<br><br>**平行光的方向**　所有片元使用同一个入射方向，光强不随光源距离衰减。拖动相机，比较远近箱子上朝向相同的面。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/DirectionalLight/LSDirectionalLightView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/DirectionalLight/DirectionalLight.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/DirectionalLight/DirectionalLight.fsh) |
| [<img src="docs/iphone/24.png" alt="24 白色点光源照亮附近的箱子">](docs/iphone/24.png) | **24 点光源** · [Light casters](https://learnopengl.com/Lighting/Light-casters)<br><br>**点光源的距离衰减**　由灯和片元的位置差求方向与距离 d，再用 `1 / (常数项 + 一次项 × d + 二次项 × d²)` 缩放光强。增大二次项会让远处更暗。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/PointLight/LSPointLightView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/PointLight/PointLight.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/PointLight/PointLight.fsh) |
| [<img src="docs/iphone/25.png" alt="25 中央木箱正面出现圆形光斑">](docs/iphone/25.png) | **25 手电筒** · [Light casters](https://learnopengl.com/Lighting/Light-casters)<br><br>**聚光锥的柔和边缘**　点积给出光线与灯轴夹角的余弦。`smoothstep` 在内外锥之间平滑过渡，拉开两个角度可以拓宽光斑边缘。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/FlashLight/LSFlashLightView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/FlashLight/FlashLight.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/FlashLight/FlashLight.fsh) |
| [<img src="docs/iphone/26.png" alt="26 手电光斑和分布在箱子间的点光源">](docs/iphone/26.png) | **26 多光源** · [Multiple lights](https://learnopengl.com/Lighting/Multiple-lights)<br><br>**多光源叠加**　分别计算平行光、点光和聚光的贡献再相加。拖动视点，手电筒跟着相机移动，场景里的点光源位置保持不变。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MultiLight/LSMultiLightView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MultiLight/MultiLight.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MultiLight/MultiLight.fsh) |
| [<img src="docs/iphone/27.png" alt="27 暖色背景中环绕彩色点光源的木箱">](docs/iphone/27.png) | **27 暖色多光源场景** · [Multiple lights](https://learnopengl.com/Lighting/Multiple-lights)<br><br>**灯光配色与环绕相机**　四盏点光源各有自己的颜色，暖色平行光铺底。左右拖动改变方位，上下拖动改变半径，观察不同颜色的高光。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MultipleLight/LSMultipleLightView.m) · [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MultipleLight/MultipleLight.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MultipleLight/MultipleLight.fsh) |

[返回章节目录](#章节目录)

### 模型加载

| 真机图 | 示例、教程与核心知识点 |
| :---: | --- |
| [<img src="docs/iphone/28.png" alt="28 三角形线框勾出的风车和塔身">](docs/iphone/28.png) | **28 解读模型文件** · [Assimp](https://learnopengl.com/Model-Loading/Assimp)<br><br>**OBJ 导入与三角化**　解析 `v` 和 `f`，把从 1 开始的顶点编号减一。以首顶点为扇心拆分凸多边形，风车线框里能看到新增的对角线。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/LSModelLoadingView.m#L61) · [Solid.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.vsh) · [Solid.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.fsh) |
| [<img src="docs/iphone/29.png" alt="29 不同朝向的风车表面显示不同颜色">](docs/iphone/29.png) | **29 网格与索引** · [Mesh](https://learnopengl.com/Model-Loading/Mesh)<br><br>**顶点共享与硬边**　一个索引同时选中位置、法线和颜色。面内可以复用顶点，跨硬边时同一位置要存多份法线。图中颜色表示法线方向。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/LSModelLoadingView.m#L19) · [Solid.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.vsh) · [Solid.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.fsh) |
| [<img src="docs/iphone/30.png" alt="30 有材质颜色的塔身和旋转叶片">](docs/iphone/30.png) | **30 组合模型** · [Model](https://learnopengl.com/Model-Loading/Model)<br><br>**子网格与局部变换**　用 MTL 的 `Kd` 给部件着色。塔身保持原位，叶片先绕自身原点旋转再移到轮轴，两个部件共用观察和投影矩阵。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/LSModelLoadingView.m#L112) · [Solid.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.vsh) · [Solid.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.fsh) |

[返回章节目录](#章节目录)

### 高级 OpenGL · 测试与混合

| 真机图 | 示例、教程与核心知识点 |
| :---: | --- |
| [<img src="docs/iphone/31.png" alt="31 左侧蓝箱遮挡前景，右侧珊瑚色箱子在前">](docs/iphone/31.png) | **31 深度测试** · [Depth testing](https://learnopengl.com/Advanced-OpenGL/Depth-testing)<br><br>**深度比较与写入**　先画近处的珊瑚色箱子，再画远处的蓝箱子。左侧关闭深度测试，蓝色盖住前景。右侧用 `GL_LESS`，重叠处保留更近的珊瑚色。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Pipeline.m#L9) · [Solid.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.vsh) · [Solid.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.fsh) |
| [<img src="docs/iphone/32.png" alt="32 青色立方体外沿的金色描边">](docs/iphone/32.png) | **32 模板描边** · [Stencil testing](https://learnopengl.com/Advanced-OpenGL/Stencil-testing)<br><br>**模板测试**　第一遍把可见表面的模板值写成 1。第二遍放大模型，用 `GL_NOTEQUAL` 跳过原物体覆盖的像素，只留下金色外轮廓。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Pipeline.m#L41) · [Solid.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.vsh) · [Solid.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.fsh) |
| [<img src="docs/iphone/33.png" alt="33 三片半透明彩色玻璃与不透明方块交叠">](docs/iphone/33.png) | **33 半透明叠加** · [Blending](https://learnopengl.com/Advanced-OpenGL/Blending)<br><br>**Alpha 混合与深度写入**　先画不透明箱子。画玻璃时保留深度测试、关闭深度写入，按从远到近的顺序混合。第 71 课展示调换顺序的后果。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Pipeline.m#L82) · [Solid.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.vsh) · [Solid.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.fsh) |
| [<img src="docs/iphone/34.png" alt="34 左半显示外壁，右半显示内壁">](docs/iphone/34.png) | **34 正面和背面** · [Face culling](https://learnopengl.com/Advanced-OpenGL/Face-culling)<br><br>**顶点绕序与面剔除**　把逆时针定义为正面。左半用 `glCullFace` 剔除背面，看到外壁。右半剔除正面，能看到内壁。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Pipeline.m#L131) · [Solid.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.vsh) · [Faces.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Faces.fsh) |
| [<img src="docs/iphone/35.png" alt="35 左侧为箱子原图，右侧为青色边缘">](docs/iphone/35.png) | **35 帧缓冲与卷积** · [Framebuffers](https://learnopengl.com/Advanced-OpenGL/Framebuffers)<br><br>**离屏渲染与 Sobel 卷积**　先把场景画到帧缓冲对象（FBO）的颜色纹理。右半读取 3 × 3 邻域，合并水平和垂直亮度梯度，提取左图中的物体边缘。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Pipeline.m#L159) · [Solid.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.fsh) · [Edges.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Edges.fsh) |
| [<img src="docs/iphone/36.png" alt="36 镜面球映出天空、地平线和棋盘地面">](docs/iphone/36.png) | **36 天空盒与反射** · [Cubemaps](https://learnopengl.com/Advanced-OpenGL/Cubemaps)<br><br>**立方体贴图采样**　背景用视线方向查询环境，球面用 `reflect` 算出的反射方向查询同一张贴图。跟踪地平线在球面上的弯曲。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Pipeline.m#L187) · [Screen.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Screen.vsh) · [Sky.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Sky.fsh) |

### 高级 OpenGL · 数据与绘制

| 真机图 | 示例、教程与核心知识点 |
| :---: | --- |
| [<img src="docs/iphone/37.png" alt="37 从青色到黄色的波形带">](docs/iphone/37.png) | **37 分段更新缓冲** · [Advanced Data](https://learnopengl.com/Advanced-OpenGL/Advanced-Data)<br><br>**局部映射顶点缓冲**　位置和颜色在同一个缓冲里分段存放。`glMapBufferRange` 每帧只映射位置段，波形在动，颜色数据无需重传。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Submission.m#L11) · [Flat.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Flat.vsh) · [Flat.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Flat.fsh) |
| [<img src="docs/iphone/38.png" alt="38 同角度的纯色和条纹三角形">](docs/iphone/38.png) | **38 共享变换** · [Advanced GLSL](https://learnopengl.com/Advanced-OpenGL/Advanced-GLSL)<br><br>**共享 uniform 缓冲**　两个程序把相同布局的矩阵块绑定到同一个 UBO。每帧只更新一次旋转矩阵，纯色和条纹三角形就同步旋转。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Submission.m#L61) · [Block.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Block.vsh) · [Bands.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Bands.fsh) |
| [<img src="docs/iphone/39.png" alt="39 三行三列的小房子">](docs/iphone/39.png) | **39 从点扩展图元** · [Geometry Shader](https://learnopengl.com/Advanced-OpenGL/Geometry-Shader)<br><br>**从锚点生成三角形**　ES 3.0 没有几何着色器。CPU 在每个锚点用两个三角形拼出墙面，再加一个三角形作屋顶，一次提交 9 座房屋的 81 个顶点。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Submission.m#L109) · [Flat.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Flat.vsh) · [Flat.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Flat.fsh) |
| [<img src="docs/iphone/40.png" alt="40 九行九列大小和朝向不同的风车">](docs/iphone/40.png) | **40 实例化绘制** · [Instancing](https://learnopengl.com/Advanced-OpenGL/Instancing)<br><br>**实例属性**　一套叶片顶点配 81 组位置、缩放和相位。`glVertexAttribDivisor` 让属性按实例更新，一次绘制就能让整片风车以不同速度转动。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Submission.m#L135) · [Instance.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Instance.vsh) · [Flat.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Flat.fsh) |
| [<img src="docs/iphone/41.png" alt="41 从中心向两侧辐射的单采样和多采样细线">](docs/iphone/41.png) | **41 多重采样抗锯齿** · [Anti Aliasing](https://learnopengl.com/Advanced-OpenGL/Anti-Aliasing)<br><br>**多重采样与解析**　左侧每像素采一个样本，右侧用 4× MSAA，再由 `glBlitFramebuffer` 合成单采样纹理。放大对比斜线的台阶。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Submission.m#L173) · [Flat.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Flat.vsh) · [Copy.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Copy.fsh) |

[返回章节目录](#章节目录)

### 高级光照 · 阴影与表面

| 真机图 | 示例、教程与核心知识点 |
| :---: | --- |
| [<img src="docs/iphone/42.png" alt="42 同一指数下左球高光小、右球高光大">](docs/iphone/42.png) | **42 两种高光模型** · [Advanced Lighting](https://learnopengl.com/Advanced-Lighting/Advanced-Lighting)<br><br>**Phong 与 Blinn–Phong**　左球比较反射向量和视线，右球比较法线和半程向量。两边的高光指数都为 32，右球的高光范围更大。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Surface.m#L2) · [Gloss.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Gloss.fsh) |
| [<img src="docs/iphone/43.png" alt="43 上下两排色阶中暗部的差异">](docs/iphone/43.png) | **43 在线性空间计算光照** · [Gamma Correction](https://learnopengl.com/Advanced-Lighting/Gamma-Correction)<br><br>**sRGB 与线性光照**　上排直接将编码值乘以光强，下排先解码到线性空间，计算后再编码。看同一列的暗部，哪一排还分得清色阶？<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Surface.m#L22) · [Gamma.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Gamma.fsh) |
| [<img src="docs/iphone/44.png" alt="44 三个箱子沿相同方向投影">](docs/iphone/44.png) | **44 平行光阴影** · [Shadow Mapping](https://learnopengl.com/Advanced-Lighting/Shadows/Shadow-Mapping)<br><br>**阴影贴图与 PCF**　从光源视角记录最近深度，再把相机看到的片元投回光源空间。在 3 × 3 邻域内对深度比较结果取平均，阴影边缘就会变柔和。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Shadows.m#L49) · [Depth.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Depth.fsh) · [Shadow.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Shadow.fsh) |
| [<img src="docs/iphone/45.png" alt="45 三个箱子的阴影从点光源向外散开">](docs/iphone/45.png) | **45 点光源阴影** · [Point Shadows](https://learnopengl.com/Advanced-Lighting/Shadows/Point-Shadows)<br><br>**全向深度比较**　从点光源向六个方向逐面绘制，把到灯的距离写进深度立方体贴图。沿灯到片元的方向查表，判断光路上是否有更近的表面。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Shadows.m#L60) · [Depth.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Depth.fsh) · [Shadow.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Shadow.fsh) |
| [<img src="docs/iphone/46.png" alt="46 左侧平坦的砖面与右侧有凹凸感的砖缝">](docs/iphone/46.png) | **46 法线贴图** · [Normal Mapping](https://learnopengl.com/Advanced-Lighting/Normal-Mapping)<br><br>**切线空间与 TBN**　以切线、副切线和法线为基底，把光线变换到切线空间。左侧用平面法线，右侧把贴图的 RGB 解码成局部法线，砖缝随光源移动出现明暗变化。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Surface.m#L71) · [Brick.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Brick.fsh) |
| [<img src="docs/iphone/47.png" alt="47 右侧砖缝相对左侧发生视差偏移">](docs/iphone/47.png) | **47 视差遮蔽映射** · [Parallax Mapping](https://learnopengl.com/Advanced-Lighting/Parallax-Mapping)<br><br>**高度场步进**　左侧只有法线变化。右侧沿切线空间的视线分层搜索高度场，用交点修正 UV，斜看时砖缝会相对砖面偏移。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Surface.m#L89) · [Brick.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Brick.fsh) |

### 高级光照 · 多遍渲染

| 真机图 | 示例、教程与核心知识点 |
| :---: | --- |
| [<img src="docs/iphone/48.png" alt="48 同一组霓虹灯环左右两侧的高亮细节">](docs/iphone/48.png) | **48 高动态范围** · [HDR](https://learnopengl.com/Advanced-Lighting/HDR)<br><br>**HDR 与色调映射**　用半浮点纹理保留超过 1 的亮度。左侧直接截断，右侧用曝光参数压缩高亮，比较灯芯附近还剩多少颜色层次。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Glow.m#L37) · [Neon.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Neon.fsh) · [Tone.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Tone.fsh) |
| [<img src="docs/iphone/49.png" alt="49 右侧灯环向暗背景扩散出光晕">](docs/iphone/49.png) | **49 泛光** · [Bloom](https://learnopengl.com/Advanced-Lighting/Bloom)<br><br>**亮部提取与高斯模糊**　筛出高亮像素，先横向再纵向模糊，最后在色调映射前加回场景。对比左右两侧小灯周围的光晕。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Glow.m#L42) · [Blur.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Blur.fsh) · [Tone.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Tone.fsh) |
| [<img src="docs/iphone/50.png" alt="50 左列展示底色、法线和位置，右侧为多光源结果">](docs/iphone/50.png) | **50 延迟着色** · [Deferred Shading](https://learnopengl.com/Advanced-Lighting/Deferred-Shading)<br><br>**多渲染目标与 G-buffer**　几何阶段同时写出底色、法线和观察空间位置，左侧从上到下依次显示这三张纹理。右侧用它们计算 14 盏灯的贡献。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Deferred.m#L22) · [GBuffer.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/GBuffer.fsh) · [Deferred.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Deferred.fsh) |
| [<img src="docs/iphone/51.png" alt="51 左侧灰度遮蔽图和右侧带接触阴影的箱子">](docs/iphone/51.png) | **51 屏幕空间环境光遮蔽** · [SSAO](https://learnopengl.com/Advanced-Lighting/SSAO)<br><br>**屏幕空间遮蔽**　沿法线半球取 32 个样本，投回屏幕比较深度。左图越暗代表遮蔽越强，右图只衰减环境光，注意箱子与地面的接缝。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Deferred.m#L68) · [GBuffer.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/GBuffer.fsh) · [Occlusion.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Occlusion.fsh) |

[返回章节目录](#章节目录)

### PBR · 材质与环境光

| 真机图 | 示例、教程与核心知识点 |
| :---: | --- |
| [<img src="docs/iphone/52.png" alt="52 五行五列不同金属度和粗糙度的球">](docs/iphone/52.png) | **52 金属度与粗糙度** · [Theory](https://learnopengl.com/PBR/Theory)<br><br>**漫反射与镜面反射的能量分配**　向右增加粗糙度，高光逐渐散开。向上增加金属度，漫反射减弱，基色逐渐主导镜面反射。沿一行或一列单独比较。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/PBR.m#L96) · [BRDF.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/BRDF.fsh) |
| [<img src="docs/iphone/53.png" alt="53 青色非金属球与金色金属球">](docs/iphone/53.png) | **53 微表面直接光照** · [Lighting](https://learnopengl.com/PBR/Lighting)<br><br>**Cook–Torrance 反射模型**　GGX 描述微表面法线分布，几何项估计遮挡，菲涅耳项决定反射比例。对比两盏灯在左侧非金属球和右侧金属球上的高光。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/PBR.m#L110) · [BRDF.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/BRDF.fsh) |
| [<img src="docs/iphone/54.png" alt="54 环境光照亮的哑光球体">](docs/iphone/54.png) | **54 漫反射环境光** · [Diffuse irradiance](https://learnopengl.com/PBR/IBL/Diffuse-irradiance)<br><br>**半球积分与辐照度贴图**　先按余弦权重对环境光做半球积分，运行时用表面法线查询辐照度贴图。球的上下两侧分别受到天空和地面颜色的影响。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/PBR.m#L13) · [IBL.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/IBL.fsh) · [LSEnvironment.m](LearnOpenGLES/LearnOpenGLES/Labs/LSEnvironment.m) |
| [<img src="docs/iphone/55.png" alt="55 三个金属球的倒影从左到右逐渐模糊">](docs/iphone/55.png) | **55 镜面环境光** · [Specular IBL](https://learnopengl.com/PBR/IBL/Specular-IBL)<br><br>**预过滤与 BRDF 查找表**　反射方向决定采样位置，粗糙度决定预过滤贴图的 mip 层。再按视角和粗糙度查询 BRDF 积分表，观察三个球上的倒影从清晰到模糊。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/PBR.m#L69) · [IBL.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/IBL.fsh) · [LSEnvironment.m](LearnOpenGLES/LearnOpenGLES/Labs/LSEnvironment.m) |

[返回章节目录](#章节目录)

### 实战 · 调试与文字

| 真机图 | 示例、教程与核心知识点 |
| :---: | --- |
| [<img src="docs/iphone/56.png" alt="56 绿色 0x0000、橙色 0x0500 和下方的蓝色立方体">](docs/iphone/56.png) | **56 定位绘制错误** · [Debugging](https://learnopengl.com/In-Practice/Debugging)<br><br>**检查错误状态**　左侧在合法调用后读到 `GL_NO_ERROR`。右边故意传入无效枚举，立即用 `glGetError` 读出并清除 `0x0500`。下方立方体验证后续绘制正常。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Practice.m#L4) · [Solid.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.fsh) · [Batch.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Batch.fsh) |
| [<img src="docs/iphone/57.png" alt="57 不同字号的 Aa、Gg、英文与数字">](docs/iphone/57.png) | **57 文字渲染** · [Text Rendering](https://learnopengl.com/In-Practice/Text-Rendering)<br><br>**字形图集与排版**　Core Text 将字形栅格化到单通道纹理。基线决定上下位置，前进量决定下一个字形的起点。放大看看小写 g 如何伸到基线下方。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Practice.m#L48) · [LSBatch.m](LearnOpenGLES/LearnOpenGLES/Labs/LSBatch.m#L66) · [Batch.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Batch.fsh) |

### 实战 · 星港巡航

这里用原创小游戏“星港巡航”练习原教程的 2D 游戏技术。先玩第 58 课了解目标，再从第 59 课逐步加入关卡、碰撞和特效，第 70 课串起两关。

| 真机图 | 示例、教程与核心知识点 |
| :---: | --- |
| [<img src="docs/iphone/58.png" alt="58 星空中的飞船、能量球和弧形信标阵列">](docs/iphone/58.png) | **58 星港巡航** · [Breakout](https://learnopengl.com/In-Practice/2D-Game/Breakout)<br><br>**输入、更新与绘制**　横向拖动飞船，接住能量球并点亮全部信标。先体验一关，留意接球、漏接和胜利分别改变了哪些游戏状态。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitView.m#L92) · [LSOrbitGame.m](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitGame.m) · [LSOrbitAssets.m](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitAssets.m) |
| [<img src="docs/iphone/59.png" alt="59 星空下方可拖动的青色横条">](docs/iphone/59.png) | **59 搭建固定步长循环** · [Setting up](https://learnopengl.com/In-Practice/2D-Game/Setting-up)<br><br>**固定时间步长**　把经过的秒数乘以 120 并向下取整，得到目标步数。每帧补齐缺少的逻辑步，再画星空和可拖动的横条，让更新节奏独立于刷新率。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitView.m#L181) · [LSOrbitGame.m](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitGame.m) |
| [<img src="docs/iphone/60.png" alt="60 从上到下分别是信标、能量球和飞船">](docs/iphone/60.png) | **60 绘制精灵** · [Rendering Sprites](https://learnopengl.com/In-Practice/2D-Game/Rendering-Sprites)<br><br>**精灵与图集**　信标、能量球和飞船共用一张程序生成的纹理。用不同的 UV 区域选图，再用矩形控制屏幕位置和尺寸，透明混合保留轮廓。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitAssets.m#L48) · [Batch.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Batch.vsh) · [Batch.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Batch.fsh) |
| [<img src="docs/iphone/61.png" alt="61 按关卡坐标排列的蓝紫色信标">](docs/iphone/61.png) | **61 读取关卡** · [Levels](https://learnopengl.com/In-Practice/2D-Game/Levels)<br><br>**关卡数据与坐标**　从 `Orbits.json` 读取归一化坐标，同一套绘制代码就能摆出两种星阵。轻触画面，在弧线与双翼布局之间切换。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitGame.m#L15) · [Orbits.json](LearnOpenGLES/LearnOpenGLES/Labs/Models/Orbits.json) |
| [<img src="docs/iphone/62.png" alt="62 飞船上方正在移动的能量球">](docs/iphone/62.png) | **62 能量球运动** · [Ball](https://learnopengl.com/In-Practice/2D-Game/Collisions/Ball)<br><br>**速度积分与边界反弹**　每一步把速度乘以步长，加到球的位置上。撞到侧墙时只翻转水平速度，观察球的竖直运动是否连续。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitGame.m#L142) · [LSOrbitView.m](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitView.m) |
| [<img src="docs/iphone/63.png" alt="63 能量球与信标重叠，交点处亮起星光">](docs/iphone/63.png) | **63 检测碰撞** · [Collision detection](https://learnopengl.com/In-Practice/2D-Game/Collisions/Collision-detection)<br><br>**圆与矩形相交**　把球心坐标限制在信标矩形内，得到最近点。距离不超过半径即命中。这一课只点亮信标，球仍能穿过它。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitGame.m#L100) · [LSOrbitView.m](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitView.m) |
| [<img src="docs/iphone/64.png" alt="64 点亮信标后反弹的能量球">](docs/iphone/64.png) | **64 碰撞响应** · [Collision resolution](https://learnopengl.com/In-Practice/2D-Game/Collisions/Collision-resolution)<br><br>**穿透修正与反射**　先沿接触法线把球推出信标。球仍朝信标运动时，翻转速度的法向分量。用飞船中央和边缘分别接球，比较离开的角度。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitGame.m#L122) · [LSOrbitView.m](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitView.m) |
| [<img src="docs/iphone/65.png" alt="65 能量球身后逐渐淡出的星点">](docs/iphone/65.png) | **65 粒子尾迹** · [Particles](https://learnopengl.com/In-Practice/2D-Game/Particles)<br><br>**粒子生命周期**　循环复用粒子数组，沿球的轨迹发射寿命为 0.33 秒的星点。粒子各自漂移，越接近寿命终点就越小、越透明。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitGame.m#L192) · [Batch.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Batch.fsh) |
| [<img src="docs/iphone/66.png" alt="66 带扫描线和暗角的游戏画面">](docs/iphone/66.png) | **66 离屏后处理** · [Postprocessing](https://learnopengl.com/In-Practice/2D-Game/Postprocessing)<br><br>**全屏后处理**　将星空、飞船和球画到离屏纹理。全屏着色器按纵坐标生成扫描线，按到中心的距离压暗四角。与第 65 课比较。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitView.m#L203) · [Orbit.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Orbit.fsh) |
| [<img src="docs/iphone/67.png" alt="67 飞船上方下落的绿色芯片">](docs/iphone/67.png) | **67 收集增益** · [Powerups](https://learnopengl.com/In-Practice/2D-Game/Powerups)<br><br>**拾取与限时状态**　接住绿色芯片后，飞船的显示宽度和接球范围一起变大。逻辑时钟倒数 5 秒后恢复原宽，试试贴边接球。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitGame.m#L180) · [LSOrbitView.m](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitView.m) |
| [<img src="docs/iphone/68.png" alt="68 左下角的 SFX OFF 表示音效关闭">](docs/iphone/68.png) | **68 碰撞音效** · [Audio](https://learnopengl.com/In-Practice/2D-Game/Audio)<br><br>**事件驱动的音效**　逻辑层分别发出碰撞和拾取事件，视图用 `AVAudioPlayer` 播放对应短音效。默认静音，轻触切换，左下角显示开关状态。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitAssets.m#L67) · [LSOrbitView.m](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitView.m#L193) |
| [<img src="docs/iphone/69.png" alt="69 顶端的信标计数和剩余能量">](docs/iphone/69.png) | **69 绘制计分板** · [Render text](https://learnopengl.com/In-Practice/2D-Game/Render-text)<br><br>**独立绘制计分板**　把点亮数量和剩余能量排成字形批次，最后画在场景上。左上角的 LIT 和右上角的 HP 不受扫描线和暗角影响。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitView.m#L149) · [LSBatch.m](LearnOpenGLES/LearnOpenGLES/Labs/LSBatch.m) · [Batch.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Batch.fsh) |
| [<img src="docs/iphone/70.png" alt="70 飞船、信标、增益和顶部关卡编号">](docs/iphone/70.png) | **70 星港巡航 · 完整挑战** · [Final thoughts](https://learnopengl.com/In-Practice/2D-Game/Final-thoughts)<br><br>**关卡与胜负状态**　第一关全部点亮后载入第二关，通关或能量耗尽时停止更新。观察顶部关卡编号，结束后轻触重开，检查能量和信标是否复位。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitGame.m#L131) · [LSOrbitView.m](LearnOpenGLES/LearnOpenGLES/Labs/LSOrbitView.m) · [Orbit.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Orbit.fsh) |

[返回章节目录](#章节目录)

### 专题 · 透明与骨骼

| 真机图 | 示例、教程与核心知识点 |
| :---: | --- |
| [<img src="docs/iphone/71.png" alt="71 相反顺序叠加的三层面片中央颜色不同">](docs/iphone/71.png) | **71 透明物体的顺序依赖** · [OIT · Introduction](https://learnopengl.com/Guest-Articles/2020/OIT/Introduction)<br><br>**透明混合的顺序依赖**　左右各画相同的红、黄、青三层半透明面片，只把提交顺序反过来。普通 Alpha 混合会让后画的颜色占比更高，重点看三层重叠处。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Transparency.m#L21) · [Layers.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Layers.fsh) |
| [<img src="docs/iphone/72.png" alt="72 加权混合后的左右重叠区域颜色一致">](docs/iphone/72.png) | **72 加权混合透明** · [OIT · Weighted Blended](https://learnopengl.com/Guest-Articles/2020/OIT/Weighted-Blended)<br><br>**加权混合 OIT**　第一遍累加加权颜色和权重，第二遍累乘透射率，最后与背景合成。对比第 71 课，左右顺序相反也能得到近似一致的颜色。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Transparency.m#L35) · [Layers.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Layers.fsh) · [Composite.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Composite.fsh) |
| [<img src="docs/iphone/73.png" alt="73 青色到橙色渐变的弯曲尾鳍">](docs/iphone/73.png) | **73 骨骼蒙皮** · [Skeletal Animation](https://learnopengl.com/Guest-Articles/2020/Skeletal-Animation)<br><br>**线性混合蒙皮**　两节骨骼分别变换同一个顶点，再按权重混合两份位置。颜色从青色过渡到橙色，标出了关节附近受两节骨骼共同影响的区域。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Skin.m#L3) · [Skin.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Skin.vsh) · [Flat.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Flat.fsh) |

### 专题 · 场景与曲面

| 真机图 | 示例、教程与核心知识点 |
| :---: | --- |
| [<img src="docs/iphone/74.png" alt="74 暖色近景和冷色远景中的两级阴影">](docs/iphone/74.png) | **74 级联阴影** · [Cascaded Shadow Maps](https://learnopengl.com/Guest-Articles/2021/CSM)<br><br>**级联阴影贴图**　按相机深度把场景分为近、远两段，各用一张阴影贴图。暖色近区覆盖范围小，单位面积分到更多纹素，冷色远区覆盖范围大。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Shadows.m#L69) · [Depth.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Depth.fsh) · [Shadow.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Shadow.fsh) |
| [<img src="docs/iphone/75.png" alt="75 恒星、行星和跟随行星移动的卫星">](docs/iphone/75.png) | **75 场景图** · [Scene Graph](https://learnopengl.com/Guest-Articles/2021/Scene/Scene-Graph)<br><br>**场景图与父子变换**　递归传递公转和位移矩阵，绘制天体时再追加自转和缩放。卫星跟着行星移动，行星半径不会放大卫星轨道。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Scene.m#L31) · [Solid.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.vsh) · [Solid.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.fsh) |
| [<img src="docs/iphone/76.png" alt="76 左侧俯视视锥和候选物体，右侧为相机画面">](docs/iphone/76.png) | **76 视锥剔除** · [Frustum Culling](https://learnopengl.com/Guest-Articles/2021/Scene/Frustum-Culling)<br><br>**包围球与视锥平面**　逐一检查包围球和六个平面的关系。球完全落在任一平面外才剔除。左边俯视候选物体，右边看边界上的箱子何时消失。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Scene.m#L72) · [Frustum.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Frustum.fsh) · [Solid.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Solid.fsh) |
| [<img src="docs/iphone/77.png" alt="77 蓝色水面环绕的海岛和山峰">](docs/iphone/77.png) | **77 高度场地形** · [Height map](https://learnopengl.com/Guest-Articles/2021/Tessellation/Height-map)<br><br>**高度场与法线**　在 65 × 65 的规则网格上用高度决定顶点位置，用相邻采样点的高度差估算法线。比较平坦海面和起伏山脊的明暗。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Terrain.m#L34) · [Terrain.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Terrain.vsh) · [Terrain.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Terrain.fsh) |
| [<img src="docs/iphone/78.png" alt="78 覆盖山坡的三角网格比海面更密">](docs/iphone/78.png) | **78 自适应曲面细分** · [Tessellation](https://learnopengl.com/Guest-Articles/2021/Tessellation/Tessellation)<br><br>**自适应细分与接缝**　CPU 按边两端的高度差把边分成 1、2 或 4 段。相邻地块共用同一判据来避免裂缝，线框显示山坡比海面更密。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Terrain.m#L57) · [Terrain.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Terrain.vsh) · [Terrain.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Terrain.fsh) |
| [<img src="docs/iphone/79.png" alt="79 上下两条独立更新的青色和橙色波形">](docs/iphone/79.png) | **79 隔离绑定状态** · [Direct State Access](https://learnopengl.com/Guest-Articles/2021/DSA)<br><br>**保存和恢复绑定**　用 ES 3.0 模拟直接状态访问（DSA）的更新方式。更新橙色曲线前先保存缓冲绑定，结束后恢复，后续写入才能落到青色曲线上。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Parallel.m#L4) · [Flat.vsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Flat.vsh) · [Flat.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Flat.fsh) |

### 专题 · 并行计算与光照

| 真机图 | 示例、教程与核心知识点 |
| :---: | --- |
| [<img src="docs/iphone/80.png" alt="80 网格中央向外扩散的水波">](docs/iphone/80.png) | **80 并行更新二维网格** · [Compute Shaders · Introduction](https://learnopengl.com/Guest-Articles/2022/Compute-Shaders/Introduction)<br><br>**纹理双缓冲与并行更新**　用片元着色器代替计算着色器。每个网格点读取上一张纹理中的两帧高度和四邻域，写入另一张纹理，再交换读写角色。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Parallel.m#L58) · [Wave.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Wave.fsh) · [Water.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Water.fsh) |
| [<img src="docs/iphone/81.png" alt="81 霓虹灯环右半边的宽光晕">](docs/iphone/81.png) | **81 多尺度泛光** · [Phys. Based Bloom](https://learnopengl.com/Guest-Articles/2022/Phys.-Based-Bloom)<br><br>**降采样与逐层合成**　亮部依次降采样到五层纹理，再从小到大逐层上采样并相加。与第 49 课的单尺度模糊对照，留意外圈光晕能延伸多远。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Glow.m#L45) · [Blur.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Blur.fsh) · [Tone.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Tone.fsh) |
| [<img src="docs/iphone/82.png" alt="82 矩形灯下橙色球体投在地面的柔和阴影">](docs/iphone/82.png) | **82 矩形面光源** · [Area Lights](https://learnopengl.com/Guest-Articles/2022/Area-Lights)<br><br>**面光源积分与半影**　在矩形灯上均匀取 8 × 8 个样本。跳过被球挡住的样本，其余按两端的朝向加权，再除以距离的平方。只能看到部分光源的位置就形成了半影。<br><br>[源码](LearnOpenGLES/LearnOpenGLES/Labs/Parallel.m#L102) · [Area.fsh](LearnOpenGLES/LearnOpenGLES/Labs/Shaders/Area.fsh) |

[返回章节目录](#章节目录)

## 运行

1. 用 Xcode 打开 [LearnOpenGLES.xcodeproj](LearnOpenGLES/LearnOpenGLES.xcodeproj)，选中 `LearnOpenGLES` Scheme 和 iPhone 或 iPad 模拟器。工程不需要安装第三方依赖。
2. 按 **⌘R** 打开目录。用右上角的“章节”跳转，也可以在课内点“上一课”和“下一课”。动画页右上角可以暂停和继续。第 11 课有混合滑块，第 17、23–27 课支持拖动相机和双击复位。第 17、23–26 课使用 64° 的初始垂直视野，方便在同一构图中比较不同光源。第 27 课的环绕相机离箱子更远，使用 45° 视野。
3. 单独调试时，在 **Edit Scheme → Run → Arguments Passed On Launch** 中添加 `-Lesson 14`，即可直达旋转的立方体。这个参数仅在 Debug 构建生效。

应用的最低部署版本为 iOS 15，测试目标为 iOS 17。运行需要支持 OpenGL ES 3.0 的环境。工程保留已弃用的 OpenGL ES 接口，方便逐行对照教程。使用真机时需在 Xcode 中配置自己的签名团队。

### 在 Mac 上直接运行

搭载 Apple 芯片的 Mac 可以[直接运行 iPad 版](https://developer.apple.com/documentation/apple-silicon/running-your-ios-apps-in-macos)，沿用同一套 UIKit 界面和 OpenGL ES 渲染代码，无需启动模拟器或启用 Mac Catalyst。

1. 打开工程，选择 `LearnOpenGLES` Scheme，把运行目标切换到 **My Mac (Designed for iPad, iPhone)**。
2. 在 **Signing & Capabilities** 选择自己的开发团队。首次运行时，如果 Xcode 提示注册这台 Mac，先确认团队的[设备名额](https://developer.apple.com/help/account/devices/devices-overview/)，再完成注册并更新描述文件。
3. 按 **⌘R** 打开课程目录。宽窗口左侧显示正方形画布，右侧显示讲解和操作按钮。窗口较窄时，讲解会移到画布下方。

| 操作 | 键盘、鼠标或触控板 |
| --- | --- |
| 翻到上一课或下一课 | **←** 或 **→** |
| 暂停或继续动画 | **空格** |
| 返回课程目录 | **Esc** |
| 调整第 11 课的纹理混合比例 | 拖动滑块 |
| 移动第 17、23–27 课的相机 | 在画布上拖动、滚动鼠标滚轮或用触控板双指滚动，双击复位 |

## 桌面教程在 iOS 上的对应做法

01–27 保留 GLSL ES 1.00 写法。28 起使用 GLSL ES 3.00，顶点属性由 `layout(location = ...)` 指定。原教程使用桌面 OpenGL，以下示例按 ES 3.0 的能力调整了实现。

- **模型与纹理**　28–30 课用[自制风车](LearnOpenGLES/LearnOpenGLES/Labs/Models/Windmill.obj)学习导入流程。解析器只支持本例的 OBJ 正索引凸多边形、对象和 MTL 漫反射色，法线按面生成。环境光示例从[程序生成的天空和地面](LearnOpenGLES/LearnOpenGLES/Labs/LSEnvironment.m)获取线性辐射值。所有资源随应用打包。
- **管线差异**　39 课在 CPU 展开图元，45 课逐面绘制点光源的六张深度图，72 课分两遍累积颜色和透射率。78 课在 CPU 自适应细分三角形，79 课保存和恢复缓冲绑定，80 课用片元着色器在两张纹理间交替更新网格。这些课演示桌面版对应的算法，代码只调用 ES 3.0 接口。
- **渲染精度**　部分多遍渲染示例需要可用作颜色附件的半浮点纹理。48、49、81 课共享一个高亮场景，便于比较曝光、可分离模糊与金字塔滤波。54、55 课在 CPU 预积分小尺寸贴图，82 课用 8 × 8 个样本对矩形光源做数值积分。
- **实战素材**　57 课用 Core Text 生成可打印 ASCII 字形图集。58–70 课是原创小游戏“星港巡航”，用飞船和两组信标练习教程中的 2D 技术。拖动飞船控制反弹方向，绿色芯片可临时增加宽度。第 61 课轻触切换布局，第 68 课起轻触开关短音效，默认静音。第 70 课通关或耗尽能量后轻触重开。

## 从哪一层看代码

- [课程表](LearnOpenGLES/LearnOpenGLES/LSLesson.m) 把课号、视图类和观察提示放在一起。[详情页](LearnOpenGLES/LearnOpenGLES/LSTestViewController.m) 负责布局与播放控制。
- [渲染基类](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Base/LSBaseDisplayLinkView.m) 管理 EAGLContext、颜色与深度缓冲、像素视口和 CADisplayLink。每个示例在 `prepareGL` 里准备资源，在 `drawAtTime:` 里绘制。静态页面只在布局变化或交互时重绘。
- [着色器工具](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Tool/LSShaderTool.m) 在链接前将 position 绑定到 0 号槽。找不到文件、编译或链接失败时，页面与控制台会显示原因。
- [纹理矩形](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Base/LSQuadView.m) 演示交错存放位置和 UV。[立方体](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Base/LSCubeView.m) 追加法线，复用顶点缓冲绘制箱子和光源。法线变换假设模型只有旋转和平移，引入非等比缩放时需要使用法线矩阵。
- [进阶示例公用代码](LearnOpenGLES/LearnOpenGLES/Labs/LSLabView.m) 提供网格上传、离屏目标和全屏三角形。第 28 课起，表格中的“源码”链接会跳到对应的类或关键步骤。第 50 课和第 51 课共用几何阶段，可以对照两个片元着色器怎样使用同一组纹理。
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

### 在 Mac 上验证 iPad 版

按[上面的步骤](#在-mac-上直接运行)完成签名并成功运行一次后，保持 Mac 运行目标，按 **⌘U**。也可以在仓库根目录执行以下命令。

```bash
DEVELOPMENT_TEAM="<Team ID>" ./scripts/verify.sh --mac
```

脚本使用已有的签名和描述文件，不会自动注册设备。Mac 构建单独保存在 `build/MacDerivedData/`，脚本会核对测试报告中的平台为 macOS、架构为 arm64。

### 查看结果

每次运行会在 `build/verify.*/` 下保留独立的 `Tests.xcresult`、`summary.json`、`xcodebuild.log` 和按课号排列的 `frames/`。断言失败时也会导出已生成的画面。

[RenderTests.m](LearnOpenGLES/LearnOpenGLESTests/RenderTests.m) 包含 82 个渲染测试和 11 个辅助测试。

- 逐课加载真实资源，检查帧缓冲、GL 错误和提交结果。在提交前用 `glReadPixels` 读取 320 × 320 的画面，保存为 XCTest 附件。第 01 课应为纯绿色，其余课必须有可见内容。
- 用动画时间 0.38 秒的画面对照 [Previews](LearnOpenGLES/LearnOpenGLES/Previews)。任一 RGB 通道相差超过 20 就记作差异像素，占比达到 1.5% 时失败。动画还会对比 1.2 秒的画面。另有图元面积、渐变色、滑块端点、相机移动与复位、深度遮挡、正面和背面、透明顺序依赖、关卡切换和音效开关检查。
- 辅助测试覆盖目录完整性、翻课及暂停继续、键盘快捷键、宽窄窗口切换、缓冲区缩放与视图释放、着色器缺失、视锥边界，以及游戏的碰撞检测、反射、增益、胜负和重开。测试失败、跳过，或课号、参考图与实际出图不一致时，脚本以非零状态退出。音效检查覆盖音频解码、事件和开关，未做扬声器听感判断。

做练习时，主动改变画面可能让图像比对失败。先在测试报告里查看输出，确认改变符合预期，再决定是否更新对应的基准图。验证脚本把新图写到本次运行的 `frames/`，不会覆盖测试基准图或 README 的[真机渲染图](docs/iphone)。不同 GPU 的边缘采样可能略有差异。第 31 课可以先看两个箱子的重叠处，左侧应由后画的蓝箱子覆盖，右侧应看到近处的珊瑚色箱子。

## 参考

教程作者为 Joey de Vries。可查看 [LearnOpenGL 原站](https://learnopengl.com/)、[原教程代码与资源](https://github.com/JoeyDeVries/LearnOpenGL) 和 [中文翻译](https://learnopengl-cn.github.io/)。本仓库保留原有 [LICENSE](LICENSE)，使用第三方素材时请一并核对原作者的许可说明。
