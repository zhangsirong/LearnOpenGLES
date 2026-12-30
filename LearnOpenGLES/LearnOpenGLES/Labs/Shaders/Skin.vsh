#version 300 es
layout(location = 0) in vec3 pointWeight;
uniform mat4 boneA, boneB;
uniform float wire;
out vec3 color;

void main() {
    vec4 pos = vec4(pointWeight.xy, 0, 1);
    float w = pointWeight.z;
    gl_Position = mix(boneA * pos, boneB * pos, w);
    color = mix(vec3(.1, .87, .83), vec3(1, .58, .17), w);
    color *= 1.0 + pointWeight.y * .74 - .42 * wire;
}
