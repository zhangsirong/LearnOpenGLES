#version 300 es
precision highp float;
in vec2 uv;
out vec4 frag;
uniform float time;
const vec3 center = vec3(0, .68, 0);
const float radius = .68;

float hitSphere(vec3 origin, vec3 dir) {
    vec3 q = origin - center;
    float b = dot(dir, q), d = b * b - dot(q, q) + radius * radius;
    return d < 0.0 ? -1.0 : -b - sqrt(d);
}

void main() {
    vec3 eye = vec3(0, 1.65, 4.2), ray = normalize(vec3((uv - .5) * vec2(1.35, 1.18) - vec2(0, .17), -1));
    vec3 light = vec3(-1.24 * cos(time), 2.74, -.48);
    float t = hitSphere(eye, ray);
    vec3 pos, n, base;
    if (t > 0.0) {
        pos = eye + t * ray;
        n = normalize(pos - center);
        base = vec3(.91, .23, .065);
    } else if (ray.y < -.001) {
        pos = eye - ray * eye.y / ray.y;
        n = vec3(0, 1, 0);
        base = vec3(.36, .51, .63) * (.84 + .16 * mod(floor(pos.x * 2.0) + floor(pos.z * 2.0), 2.0));
    } else {
        vec3 q = eye + ray * ((light.y - eye.y) / ray.y) - light;
        frag = abs(q.x) < .92 && abs(q.z) < .51 ? vec4(1, .97, .82, 1) : vec4(.048, .082, .15, 1);
        return;
    }
    // 在水平矩形上均匀取样，光源余弦和接收面余弦分别计算。
    float sum = 0.0;
    for (int i = 0; i < 8; i++)
        for (int j = 0; j < 8; j++) {
            vec3 delta = light + vec3((float(i) - 3.5) * 1.84 / 8.0, 0, (float(j) - 3.5) * 1.02 / 8.0) - pos;
            vec3 L = normalize(delta);
            float block = hitSphere(pos + .002 * n, L);
            if (block > 0.0 && block < length(delta))
                continue;
            sum += max(0.0, dot(n, L)) * max(0.0, L.y) / dot(delta, delta);
        }
    vec3 c = base * (.064 + sum * (1.84 * 1.02 / 64.0) * 6.2);
    frag = vec4(pow(c, vec3(1.0 / 2.2)), 1);
}
