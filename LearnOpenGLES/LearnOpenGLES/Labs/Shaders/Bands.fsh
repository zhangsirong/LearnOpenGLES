#version 300 es
precision highp float;
in vec3 color;
out vec4 frag;

void main() {
    float stripe = step(.42, fract((gl_FragCoord.x + gl_FragCoord.y) / 14.));
    frag = vec4(mix(color, vec3(1, .43, .22), .45 + .55 * stripe), 1);
}
