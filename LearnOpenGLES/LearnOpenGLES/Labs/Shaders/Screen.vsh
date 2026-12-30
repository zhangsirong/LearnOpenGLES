#version 300 es
// 全屏大三角形，裁剪后 uv 范围为 0 到 1。
out vec2 uv;

void main() {
    uv = vec2((gl_VertexID << 1) & 2, gl_VertexID & 2);
    gl_Position = vec4(uv * 2.0 - 1.0, 0, 1);
}
