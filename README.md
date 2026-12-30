# LearnOpenGLES

用 Objective-C 和 OpenGL ES 3.0 在 iOS 上练习 [LearnOpenGL](https://learnopengl.com/) 的入门和光照两章。仓库有 27 个可运行示例，可以配合 [LearnOpenGL 中文版](https://learnopengl-cn.github.io/) 阅读。示例沿用 GLSL ES 1.00 的 `attribute`、`varying` 和 `texture2D` 写法。

## 运行

1. 用 Xcode 打开 [LearnOpenGLES.xcodeproj](LearnOpenGLES/LearnOpenGLES.xcodeproj)，选中 `LearnOpenGLES` Scheme 和 iPhone 或 iPad 模拟器。工程不需要安装第三方依赖。
2. 按 **⌘R** 打开目录。动画页右上角可以暂停和继续。第 11 课有混合滑块，第 17、23–27 课支持拖动相机和双击复位。
3. 单独调试时，在 **Edit Scheme → Run → Arguments Passed On Launch** 中添加 `-Lesson 14`，即可直达旋转的立方体。这个参数仅在 Debug 构建生效。

应用的最低部署版本为 iOS 15，测试目标为 iOS 17。运行需要支持 OpenGL ES 3.0 的环境。工程保留已弃用的 OpenGL ES 接口，方便逐行对照教程。使用真机时需在 Xcode 中配置自己的签名团队。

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
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/23.png" width="72" alt="平行光"> | [23 平行光](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/DirectionalLight/LSDirectionalLightView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/DirectionalLight/DirectionalLight.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/DirectionalLight/DirectionalLight.fsh) | 移动相机，观察平行光的方向。 | [Light casters](https://learnopengl.com/Lighting/Light-casters) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/24.png" width="72" alt="点光源"> | [24 点光源](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/PointLight/LSPointLightView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/PointLight/PointLight.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/PointLight/PointLight.fsh) | 比较不同距离的箱子受光强度。 | [Light casters](https://learnopengl.com/Lighting/Light-casters) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/25.png" width="72" alt="手电筒"> | [25 手电筒](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/FlashLight/LSFlashLightView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/FlashLight/FlashLight.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/FlashLight/FlashLight.fsh) | 观察内外锥角之间的柔和过渡。 | [Light casters](https://learnopengl.com/Lighting/Light-casters) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/26.png" width="72" alt="多光源"> | [26 多光源](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MultiLight/LSMultiLightView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MultiLight/MultiLight.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MultiLight/MultiLight.fsh) | 比较固定的点光源和跟随相机的手电筒。 | [Multiple lights](https://learnopengl.com/Lighting/Multiple-lights) |
| <img src="LearnOpenGLES/LearnOpenGLES/Previews/27.png" width="72" alt="暖色多光源场景"> | [27 暖色多光源场景](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MultipleLight/LSMultipleLightView.m) | [顶点](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MultipleLight/MultipleLight.vsh) · [片元](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/MultipleLight/MultipleLight.fsh) | 观察彩色点光源，拖动改变环绕角度和半径。 | [Multiple lights](https://learnopengl.com/Lighting/Multiple-lights) |

## 从哪一层看代码

- [课程表](LearnOpenGLES/LearnOpenGLES/LSLesson.m) 把课号、视图类和观察提示放在一起。[详情页](LearnOpenGLES/LearnOpenGLES/LSTestViewController.m) 负责布局与播放控制。
- [渲染基类](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Base/LSBaseDisplayLinkView.m) 管理 EAGLContext、颜色与深度缓冲、像素视口和 CADisplayLink。每个示例在 `prepareGL` 里准备资源，在 `drawAtTime:` 里绘制。静态页面只在布局变化或交互时重绘。
- [着色器工具](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Tool/LSShaderTool.m) 在链接前将 position 绑定到 0 号槽。找不到文件、编译或链接失败时，页面与控制台会显示原因。
- [纹理矩形](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Base/LSQuadView.m) 演示交错存放位置和 UV。[立方体](LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Base/LSCubeView.m) 追加法线，复用顶点缓冲绘制箱子和光源。法线变换假设模型只有旋转和平移，引入非等比缩放时需要使用法线矩阵。

## 验证全部示例

在 Xcode 按 **⌘U**，或在仓库根目录执行以下命令。脚本使用 Xcode、iOS 模拟器、Python 3 标准库和支持 `xcresulttool get test-results` 的 Xcode 命令行工具。

```bash
./scripts/verify.sh
```

默认优先使用已启动的 iPhone 模拟器。也可运行 `xcrun simctl list devices available`，再用 `./scripts/verify.sh <UDID>` 指定 iPhone 或 iPad 模拟器。每次运行会在 `build/verify.*/` 下保留独立的 `Tests.xcresult`、`summary.json`、`xcodebuild.log` 和按课号排列的 `frames/`。

[RenderTests.m](LearnOpenGLES/LearnOpenGLESTests/RenderTests.m) 包含 27 个渲染测试和 4 个辅助测试。

- 逐课加载真实资源，检查帧缓冲、GL 错误和提交结果。在提交前用 `glReadPixels` 读取 320 × 320 的画面，保存为 XCTest 附件。第 01 课应为纯绿色，其余课必须有可见内容。
- 用动画时间 0.38 秒的画面对照 [Previews](LearnOpenGLES/LearnOpenGLES/Previews)。任一 RGB 通道相差超过 20 就记作差异像素，占比达到 1.5% 时失败。动画还会对比 1.2 秒的画面。另有图元面积、渐变色、滑块端点、相机移动和复位检查。
- 辅助测试覆盖目录完整性、页面跳转及暂停继续、缓冲区缩放与视图释放，以及缺少着色器时的错误处理。测试失败、跳过或缺少渲染图时，脚本以非零状态退出。

做练习时，主动改变画面可能让图像比对失败。先在测试报告里查看输出，确认改变符合预期，再决定是否更新对应的基准图。验证脚本不会覆盖基准图。模拟器结果只代表相应运行环境，真机 GPU 表现需另行核对。

## 参考

教程作者为 Joey de Vries。可查看 [LearnOpenGL 原站](https://learnopengl.com/)、[原教程代码与资源](https://github.com/JoeyDeVries/LearnOpenGL) 和 [中文翻译](https://learnopengl-cn.github.io/)。本仓库保留原有 [LICENSE](LICENSE)，使用第三方素材时请一并核对原作者的许可说明。
