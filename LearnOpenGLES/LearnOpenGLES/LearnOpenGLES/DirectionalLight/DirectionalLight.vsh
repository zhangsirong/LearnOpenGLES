attribute vec3 position;
attribute vec3 normal;
attribute vec2 texCoord;

varying mediump vec3 Normal;
varying mediump vec3 FragPos;
varying mediump vec2 TexCoords;

uniform mat4 model;
uniform mat4 view;
uniform mat4 projection;

// 相机复位后，相同输入必须产生一致的裁剪空间坐标。
invariant gl_Position;

void main(void) {

    // 光照和投影使用同一个高精度世界坐标。
    highp vec4 world = model * vec4(position, 1.0);
    FragPos = world.xyz;
    // 模型仅旋转和平移，法线也要进入世界空间。非等比缩放时改用逆转置矩阵。
    Normal = mat3(model) * normal;
    TexCoords = vec2(texCoord.x, 1.0 - texCoord.y);

    gl_Position = projection * (view * world);
}
