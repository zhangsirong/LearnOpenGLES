#version 300 es
precision highp float;
in vec2 uv;
out vec4 frag;
uniform highp sampler2D grid;
uniform float stepID;

// R 存 h(t)，G 存 h(t-1)。系数小于二维显式差分的稳定上限 0.5。
void main() {
    vec2 h = texture(grid, uv).rg;
    float lap = textureOffset(grid, uv, ivec2(-1, 0)).r + textureOffset(grid, uv, ivec2(1, 0)).r +
                textureOffset(grid, uv, ivec2(0, -1)).r + textureOffset(grid, uv, ivec2(0, 1)).r - 4.0 * h.r;
    float next = h.r + .993 * (h.r - h.g) + .42 * lap;
    if (mod(stepID, 26.0) == 0.0) {
        vec2 d = uv - .5 - vec2(.23 * sin(stepID), .16 * cos(stepID * .31));
        next += .52 * exp(-dot(d, d) * 1600.0);
    }
    frag = vec4(next, h.r, 0, 1);
}
