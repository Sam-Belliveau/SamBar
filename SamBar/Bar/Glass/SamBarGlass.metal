#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// SamBar Glass: Liquid Glass-style refraction of the screen behind a pill.
//
// The pill is described by a signed distance field (negative inside). Near the
// rim the backdrop is sampled from further out along the edge normal, so the
// glass appears to bend light like a lens; the three colour channels bend by
// slightly different amounts (dispersion); the sample is frosted with a small
// ring blur whose rotation and radius come from a blue-noise texture, so the
// blur reads as fine even grain rather than banding; and a specular rim lit
// from the top left gives the edge its shine.

namespace sambar {

/// Signed distance from `p` to a rounded rectangle centred on the origin.
float roundedBox(float2 p, float2 halfSize, float radius) {
    float2 q = abs(p) - halfSize + radius;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
}

/// The blue-noise value (0…1) for a pixel; the texture tiles across the bar.
float blueNoise(texture2d<half> noise, float2 position) {
    constexpr sampler tiled(coord::normalized, address::repeat, filter::nearest);
    float2 tile = float2(noise.get_width(), noise.get_height());
    return float(noise.sample(tiled, position / tile).r);
}

/// The backdrop around `point` (in backdrop points), blurred over `radius`.
/// The sample ring is rotated, and its radius jittered, by `jitter` (0…1).
half3 frosted(texture2d<half> backdrop, float2 point, float2 backdropSize, float radius, float jitter) {
    constexpr sampler linear(coord::normalized, address::clamp_to_edge, filter::linear);
    half3 sum = backdrop.sample(linear, point / backdropSize).rgb;
    const int ring = 8;
    float turn = jitter * (2.0 * M_PI_F / float(ring));
    float reach = radius * (0.65 + 0.7 * fract(jitter * 1.61803398875));
    for (int i = 0; i < ring; i++) {
        float angle = turn + float(i) * (2.0 * M_PI_F / float(ring));
        float2 offset = float2(cos(angle), sin(angle)) * reach;
        sum += backdrop.sample(linear, (point + offset) / backdropSize).rgb;
    }
    return sum / half(ring + 1);
}

}  // namespace sambar

[[ stitchable ]] half4 samBarGlass(
    float2 position,
    SwiftUI::Layer layer,
    texture2d<half> backdrop,
    texture2d<half> noise,  // tileable blue noise, one value per pixel
    float2 origin,        // pill's top-left in the backdrop, in points
    float2 size,          // pill size, in points
    float2 backdropSize,  // area the backdrop image covers, in points
    float radius,         // corner radius
    float notch,          // 1 when the pill grows out of the bottom screen edge
    float refraction,     // 0…1: how strongly the rim bends the backdrop
    float frost,          // blur radius, in points
    float highlight,      // 0…1: brightness of the specular rim
    float dispersion,     // 0…1: colour separation near the rim
    half4 tint            // colour mixed over the glass by its alpha
) {
    // Notch pills extend below the screen edge so their bottom corners stay square.
    float extend = notch > 0.5 ? radius + 2.0 : 0.0;
    float2 halfSize = float2(size.x, size.y + extend) * 0.5;
    float2 p = position - halfSize;
    float r = min(radius, min(halfSize.x, halfSize.y));
    float d = sambar::roundedBox(p, halfSize, r);
    if (d > 1.0) {
        return half4(0.0);
    }

    // Outward normal of the shape, from the distance field's gradient.
    const float e = 0.5;
    float2 gradient = float2(
        sambar::roundedBox(p + float2(e, 0), halfSize, r) - sambar::roundedBox(p - float2(e, 0), halfSize, r),
        sambar::roundedBox(p + float2(0, e), halfSize, r) - sambar::roundedBox(p - float2(0, e), halfSize, r)
    );
    float2 normal = gradient / max(length(gradient), 1e-4);

    // Lensing: strongest at the rim, fading out over the bezel width.
    float depth = max(-d, 0.0);
    float bezel = max(min(r, min(halfSize.x, halfSize.y)), 2.0);
    float rim = 1.0 - clamp(depth / bezel, 0.0, 1.0);
    float2 bend = normal * (rim * rim) * refraction * bezel;
    float2 point = origin + position;
    float jitter = sambar::blueNoise(noise, point);

    half3 colour;
    if (dispersion > 0.001) {
        float spread = dispersion * 0.6;
        colour.r = sambar::frosted(backdrop, point + bend * (1.0 + spread), backdropSize, frost, jitter).r;
        colour.g = sambar::frosted(backdrop, point + bend, backdropSize, frost, jitter).g;
        colour.b = sambar::frosted(backdrop, point + bend * (1.0 - spread), backdropSize, frost, jitter).b;
    } else {
        colour = sambar::frosted(backdrop, point + bend, backdropSize, frost, jitter);
    }
    colour = mix(colour, tint.rgb, tint.a);

    // Specular rim lit from the top left, with a softer bounce opposite.
    float2 light = normalize(float2(-0.45, -1.0));
    float facing = pow(max(dot(normal, light), 0.0), 2.0) + 0.35 * pow(max(dot(normal, -light), 0.0), 2.0);
    float edgeLine = 1.0 - smoothstep(0.0, 1.6, depth);
    float sheen = (1.0 - smoothstep(0.0, bezel * 1.4, depth)) * max(-normal.y, 0.0);
    colour += half(highlight * (edgeLine * (0.3 + 0.7 * facing) + 0.12 * sheen));

    float alpha = clamp(0.5 - d, 0.0, 1.0);
    return half4(min(colour, half3(1.0)) * alpha, alpha);
}
