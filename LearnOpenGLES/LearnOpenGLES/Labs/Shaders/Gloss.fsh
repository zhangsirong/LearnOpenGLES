#version 300 es
precision highp float;
in vec2 uv;
uniform float time;
out vec4 frag;

void main() {
    vec2 q = (vec2(fract(2.0 * uv.x) * .5, uv.y) - vec2(.25, .5)) * 4.55;
    float z = 1.0 - dot(q, q);
    vec3 c = mix(vec3(.026, .05, .1), vec3(.14, .23, .33), uv.y);
    if (z > 0.0) {
        vec3 N = vec3(q, sqrt(z)), V = vec3(0, 0, 1), L = normalize(vec3(sin(time * 1.6), .68, 1.0));
        float phong = max(dot(reflect(-L, N), V), 0.0);
        float blinn = max(dot(normalize(L + V), N), 0.0);
        c = vec3(.03, .46, .62) * (.14 + .86 * max(dot(N, L), 0.0));
        c += pow(uv.x < .5 ? phong : blinn, 32.0) * vec3(1, .91, .72);
    }
    frag = vec4(c, 1);
}
