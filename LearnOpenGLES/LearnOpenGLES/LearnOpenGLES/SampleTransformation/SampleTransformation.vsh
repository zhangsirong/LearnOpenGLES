attribute vec3 position;
attribute vec2 texCoord;

varying mediump vec2 TexCoord;

uniform mat4 transform;

void main(void) {
    TexCoord = vec2(texCoord.x, 1.0 - texCoord.y);
    gl_Position = transform * vec4(position, 1.0);
}
