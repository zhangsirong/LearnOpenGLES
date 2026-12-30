#version 300 es
precision highp float;
in vec2 uv;
out vec4 frag;
uniform float time, pairMode;
const float pi = 3.14159265;

float geometry(float nd, float k) {
    return nd / (nd * (1.0 - k) + k);
}

vec3 direct(vec3 n, vec3 l, vec3 base, float metal, float rough) {
    vec3 v = vec3(0, 0, 1), h = normalize(v + l);
    float nv = max(n.z, .001), nl = max(dot(n, l), 0.0), nh = max(dot(n, h), 0.0);
    float a = rough * rough, d = nh * nh * (a * a - 1.0) + 1.0;
    float D = a * a / (pi * d * d);
    float k = (rough + 1.0) * (rough + 1.0) / 8.0;
    float G = geometry(nv, k) * geometry(nl, k);
    vec3 f0 = mix(vec3(.04), base, metal);
    vec3 F = f0 + (1.0 - f0) * pow(1.0 - h.z, 5.0);
    vec3 spec = D * G * F / max(.0001, 4.0 * nv * nl);
    return ((1.0 - F) * (1.0 - metal) * base / pi + spec) * nl;
}

void main() {
    bool pair = pairMode > .5;
    vec2 cell = floor(uv * 5.0);
    vec2 q = pair ? vec2(fract(uv.x * 2.0) - .5, (uv.y - .5) * 2.0) * 2.27 : (fract(uv * 5.0) - .5) * 2.37;
    float r2 = dot(q, q);
    vec3 c = mix(vec3(.003, .008, .022), vec3(.035, .054, .081), uv.y);
    if (r2 < 1.0) {
        vec3 n = vec3(q, sqrt(1.0 - r2));
        vec3 base = pair ? (uv.x < .5 ? vec3(.04, .42, .48) : vec3(.97, .47, .094)) : vec3(.81, .18, .065);
        float metal = pair ? step(.5, uv.x) : cell.y * .25;
        float rough = pair ? .29 : .12 + cell.x * .21;
        c = base * .046;
        for (int i = 0; i < 2; i++) {
            vec3 delta =
                vec3(i == 0 ? -1.1 : 1.1, .76 + .45 * sin(time * 2.0 + float(i)), 1.4) - vec3(uv - .5, 0);
            vec3 radiance = (i == 0 ? vec3(17, 18, 20) : vec3(16, 12, 9)) / dot(delta, delta);
            c += radiance * direct(n, normalize(delta), base, metal, rough);
        }
    }
    frag = vec4(pow(c / (1.0 + c), vec3(1.0 / 2.2)), 1);
}
