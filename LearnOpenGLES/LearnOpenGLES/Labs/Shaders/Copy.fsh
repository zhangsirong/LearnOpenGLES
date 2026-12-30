#version 300 es
precision highp float;
uniform sampler2D picture;
in vec2 uv;
out vec4 frag;

void main() {
    frag = texture(picture, uv);
}
