#version 300 es
precision highp float;
in vec3 world, N, albedo;
uniform mat4 view;
layout(location = 0) out vec4 color;
layout(location = 1) out vec4 normal;
layout(location = 2) out vec4 position;

void main() {
    color = vec4(albedo, 1);
    normal = vec4(normalize(mat3(view) * N), 1);
    position = view * vec4(world, 1);
}
