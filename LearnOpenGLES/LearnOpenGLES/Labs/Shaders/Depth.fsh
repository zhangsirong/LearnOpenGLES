#version 300 es
precision highp float;
in vec3 world;
uniform vec3 light;
uniform float radial;

void main() {
    gl_FragDepth = radial > .5 ? length(world - light) / 16.0 : gl_FragCoord.z;
}
