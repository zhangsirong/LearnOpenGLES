#version 300 es
precision highp float;
in vec2 uv;
out vec4 frag;
uniform highp samplerCube sky, diffuseMap, prefilter;
uniform highp sampler2D brdf;
uniform float specular;

void main() {
    vec2 p = uv * 2.0 - 1.0;
    vec3 c = texture(sky, normalize(vec3(p, -1.35))).rgb;
    bool glossy = specular > .5;
    vec2 q = glossy ? vec2(fract(uv.x * 3.0) * 2.0 - 1.0, p.y * 3.0) * 1.06 : p * 1.49;
    if (dot(q, q) < 1.0) {
        vec3 n = vec3(q, sqrt(1.0 - dot(q, q)));
        vec3 base = glossy ? vec3(.96, .65, .27) : vec3(.89, .87, .8);
        float metal = glossy ? .94 : 0.0;
        float rough = glossy ? .04 + floor(uv.x * 3.0) * .39 : .65;
        vec3 f0 = mix(vec3(.04), base, metal);
        vec3 F = f0 + (max(vec3(1.0 - rough), f0) - f0) * pow(1.0 - n.z, 5.0);
        c = (1.0 - F) * (1.0 - metal) * base * texture(diffuseMap, n).rgb;
        if (glossy) {
            vec3 R = reflect(vec3(0, 0, -1), n);
            vec3 env = textureLod(prefilter, R, rough * 5.0).rgb;
            vec2 coeff = texture(brdf, vec2(n.z, rough)).rg;
            c += env * (f0 * coeff.x + coeff.y);
        }
    }
    frag = vec4(pow(c / (1.0 + c), vec3(1.0 / 2.2)), 1);
}
