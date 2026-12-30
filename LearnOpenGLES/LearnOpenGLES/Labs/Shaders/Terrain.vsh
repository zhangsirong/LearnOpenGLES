#version 300 es
layout(location = 0) in vec3 position;
layout(location = 1) in vec3 normal;
layout(location = 2) in vec3 tint;
uniform mat4 vp, model;
out vec3 color, bary;

void main() {
    gl_Position = vp * model * vec4(position, 1);
    vec3 n = mat3(model) * normal;
    color = tint * (.36 + .7 * max(dot(n, normalize(vec3(-.65, .87, .48))), 0.0));
    bary = vec3(0);
    bary[gl_VertexID % 3] = 1.0;
}
