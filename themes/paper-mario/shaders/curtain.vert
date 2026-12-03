#version 440
layout(location = 0) in vec4 qt_Vertex;
layout(location = 1) in vec2 qt_MultiTexCoord0;
layout(location = 0) out vec2 uv;
layout(location = 1) out float cloth;
layout(location = 2) out float gather;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float progress;
    float mirrored;
};

float profile(float v) {
    if (v < 0.18) return 0.55;
    if (v < 0.64) return mix(0.55, 1.0, (v - 0.18) / 0.46);
    return mix(1.0, 0.66, (v - 0.64) / 0.36);
}

void main() {
    float v = qt_MultiTexCoord0.y;
    float s = mirrored > 0.5 ? 1.0 - qt_MultiTexCoord0.x : qt_MultiTexCoord0.x;
    float inner = 960.0 - progress * 2300.0 * profile(v);
    float width = clamp(inner, 240.0, 960.0);
    float x = inner - (1.0 - s) * width;
    vec4 p = qt_Vertex;
    p.x = mirrored > 0.5 ? 960.0 - x : x;
    uv = qt_MultiTexCoord0;
    cloth = s;
    gather = 1.0 - width / 960.0;
    gl_Position = qt_Matrix * p;
}
