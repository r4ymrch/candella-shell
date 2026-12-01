#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 cardSize;
    float radius;
    float borderWidth;
    float topLeftAlpha;
    float bottomRightAlpha;
    float minRimAlpha;
    vec4 rimColor;
};

float sdRoundedBox(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + r;
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

void main() {
    vec2 pos = (qt_TexCoord0 - 0.5) * cardSize;
    vec2 halfSize = cardSize * 0.5;

    float r = min(radius, min(halfSize.x, halfSize.y));
    float dist = sdRoundedBox(pos, halfSize, r);

    vec2 normPos = pos / max(halfSize, vec2(1.0));
    vec2 dir = normalize(normPos + vec2(1e-5));
    float alignment = dot(dir, normalize(vec2(-1.0, -1.0)));

    float cornerFocus = pow(abs(alignment), 2.0);
    float targetAlpha = alignment >= 0.0 ? topLeftAlpha : bottomRightAlpha;
    float directionalIntensity = mix(minRimAlpha, targetAlpha, cornerFocus);

    float halfBorder = borderWidth * 0.5;
    float rim = 1.0 - smoothstep(0.0, halfBorder, abs(dist + halfBorder));

    float alpha = clamp(rim * directionalIntensity * rimColor.a, 0.0, 1.0);
    fragColor = vec4(rimColor.rgb * alpha, alpha) * qt_Opacity;
}
