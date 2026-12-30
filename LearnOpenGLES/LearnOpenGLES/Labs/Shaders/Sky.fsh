#version 300 es
precision highp float;
uniform samplerCube sky;
uniform float time;
in vec2 uv;
out vec4 frag;

void main() {
    vec2 pos = uv * 2. - 1.;
    float r2 = dot(pos, pos);
    vec3 ray = normalize(vec3(pos, -1.55));
    if (r2 < .43) {
        vec3 normal = normalize(vec3(pos, sqrt(.43 - r2)));
        ray = reflect(ray, normal);
    }
    float a = time * .35;
    ray.xz = mat2(cos(a), sin(a), -sin(a), cos(a)) * ray.xz;
    vec3 linear = texture(sky, ray).rgb;
    frag = vec4(pow(linear / (linear + .65), vec3(.4545)), 1);
}
