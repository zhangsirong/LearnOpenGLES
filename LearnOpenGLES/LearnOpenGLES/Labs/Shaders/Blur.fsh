#version 300 es
precision highp float;
in vec2 uv;
out vec4 frag;
uniform highp sampler2D source;
uniform vec3 axis;

vec3 sampleLight(vec2 p) {
    vec3 c = texture(source, p).rgb;
    return axis.z > .5 ? c * smoothstep(.85, 1.5, max(c.r, max(c.g, c.b))) : c;
}

void main() {
    vec3 sum = vec3(0);
    if (axis.x * axis.y > .5) {
        // 3×3 帐篷核，中心权重 4，边缘 2，四角 1。
        vec2 texel = 1.0 / vec2(textureSize(source, 0));
        for (int x = -1; x <= 1; x++)
            for (int y = -1; y <= 1; y++) {
                sum += sampleLight(uv + texel * vec2(x, y)) * float((2 - abs(x)) * (2 - abs(y))) / 16.0;
            }
    } else {
        float weight = 0.0;
        for (int i = -7; i <= 7; i++) {
            float w = exp(-float(i * i) / 21.0);
            sum += w * sampleLight(uv + float(i) * axis.xy / 112.0);
            weight += w;
        }
        sum /= weight;
    }
    frag = vec4(sum, 1);
}
