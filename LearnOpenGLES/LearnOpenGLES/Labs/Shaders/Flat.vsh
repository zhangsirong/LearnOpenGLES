#version 300 es
layout(location = 0) in vec2 point;
layout(location = 1) in vec3 paint;
out vec3 color;

void main() {
    gl_Position = vec4(point, 0, 1);
    color = paint;
}
