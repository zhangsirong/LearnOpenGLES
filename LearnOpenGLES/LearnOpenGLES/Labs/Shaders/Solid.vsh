#version 300 es
layout(location = 0) in vec3 position;
layout(location = 1) in vec3 normal;
layout(location = 2) in vec3 color;
uniform mat4 vp, model;
uniform vec3 tint;
out vec3 N, world, albedo;

void main() {
    world = (model * vec4(position, 1)).xyz;
    N = normalize(transpose(inverse(mat3(model))) * normal);
    albedo = tint * color;
    gl_Position = vp * vec4(world, 1);
}
