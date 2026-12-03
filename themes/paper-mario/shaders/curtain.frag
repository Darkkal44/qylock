#version 440
layout(location = 0) in vec2 uv;
layout(location = 1) in float cloth;
layout(location = 2) in float gather;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float progress;
    float mirrored;
};
layout(binding = 1) uniform sampler2D source;

void main() {
    vec4 c = texture(source, uv);
    float folds = 1.0 - gather * 0.16 * (0.5 + 0.5 * sin(cloth * 44.0));
    float edge = 1.0 - min(progress * 8.0, 1.0) * 0.32 * smoothstep(0.86, 1.0, cloth);
    fragColor = vec4(c.rgb * folds * edge, c.a) * qt_Opacity;
}
