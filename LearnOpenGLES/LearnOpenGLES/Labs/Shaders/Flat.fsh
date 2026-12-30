#version 300 es
precision highp float;
in vec3 color;
out vec4 frag;

void main() {
    frag = vec4(color, 1);
}
