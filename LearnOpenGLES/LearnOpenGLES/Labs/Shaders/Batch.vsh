#version 300 es
layout(location = 0) in vec4 xyuv;
layout(location = 1) in vec4 tint;
out vec2 uv;
out vec4 color;

void main() {
    gl_Position = vec4(xyuv.xy * 2.0 - 1.0, 0, 1);
    uv = xyuv.zw;
    color = tint;
}
