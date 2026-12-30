#version 300 es

layout(std140) uniform Transform {
    mat4 spin;
};

uniform vec2 offset;
out vec3 color;

void main() {
    vec2 points[3] = vec2[3](vec2(0, .45), vec2(-.38, -.29), vec2(.38, -.29));
    gl_Position = spin * vec4(points[gl_VertexID], 0, 1) + vec4(offset, 0, 0);
    color = vec3(.19, .84, .81);
}
