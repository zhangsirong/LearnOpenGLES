#version 300 es
precision highp float;
in vec2 uv;
in vec4 color;
out vec4 frag;
uniform sampler2D atlas;

void main() {
    frag = color * texture(atlas, uv);
}
