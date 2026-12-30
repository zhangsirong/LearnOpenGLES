attribute vec3 position;
attribute vec3 normal;
attribute vec2 texCoord;

varying mediump vec3 Normal;
varying mediump vec3 FragPos;
varying mediump vec2 TexCoords;

uniform mat4 model;
uniform mat4 view;
uniform mat4 projection;

void main(void) {

    FragPos = vec3(model * vec4(position, 1.0));
    // 模型仅旋转和平移，法线也要进入世界空间。非等比缩放时改用逆转置矩阵。
    Normal = mat3(model) * normal;
    TexCoords = vec2(texCoord.x, 1.0 - texCoord.y);


    gl_Position = projection * view * model * vec4(position,1.0);
}
