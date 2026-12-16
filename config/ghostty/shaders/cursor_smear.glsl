// Ghostty cursor smearing shader.
//
// Draws a motion trail between the previous and current cursor position
// whenever the cursor jumps, fading out over DURATION seconds. The trail is a
// parallelogram connecting the old and new cursor cells, antialiased with a
// signed distance field.
//
// Tuning:
//   DURATION - how long the smear lives, in seconds (higher = longer smear).
//   OPACITY  - strength of the trail, 0.0..1.0.
//   SATURATE - color saturation boost applied to the trail.
//   MAX_TRAIL_ROWS - larger vertical jumps snap instead of crossing the screen.
//   MAX_TRAIL_COLUMNS - limit horizontal jumps and the trail's rendering area.
//   BOTTOM_UI_ROWS - don't smear vertical moves into/out of command/status rows.

const float DURATION = 0.10; // seconds; independent of distance and frame count
const float OPACITY = 0.60;  // 0.0..1.0
const float SATURATE = 2.50;
const float MAX_TRAIL_ROWS = 8.0;
const float MAX_TRAIL_COLUMNS = 40.0;
const float BOTTOM_UI_ROWS = 2.0;

// Signed distance to an axis-aligned rectangle.
float getSdfRectangle(in vec2 p, in vec2 xy, in vec2 b)
{
    vec2 d = abs(p - xy) - b;
    return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}

// Inigo Quilez 2D distance functions: https://iquilezles.org/articles/distfunctions2d/
float seg(in vec2 p, in vec2 a, in vec2 b, inout float s, float d) {
    vec2 e = b - a;
    vec2 w = p - a;
    // Horizontal/vertical moves can collapse an edge to a point.
    vec2 proj = a + e * clamp(dot(w, e) / max(dot(e, e), 1e-12), 0.0, 1.0);
    float segd = dot(p - proj, p - proj);
    d = min(d, segd);

    float c0 = step(0.0, p.y - a.y);
    float c1 = 1.0 - step(0.0, p.y - b.y);
    float c2 = 1.0 - step(0.0, e.x * w.y - e.y * w.x);
    float allCond = c0 * c1 * c2;
    float noneCond = (1.0 - c0) * (1.0 - c1) * (1.0 - c2);
    float flip = mix(1.0, -1.0, step(0.5, allCond + noneCond));
    s *= flip;
    return d;
}

float getSdfParallelogram(in vec2 p, in vec2 v0, in vec2 v1, in vec2 v2, in vec2 v3) {
    float s = 1.0;
    float d = dot(p - v0, p - v0);

    d = seg(p, v0, v3, s, d);
    d = seg(p, v1, v0, s, d);
    d = seg(p, v2, v1, s, d);
    d = seg(p, v3, v2, s, d);

    return s * sqrt(d);
}

// Map pixel coordinates into a resolution-independent space centered on the
// screen. Positions and sizes are normalized differently (see call sites).
vec2 norm(vec2 value, float isPosition) {
    return (value * 2.0 - (iResolution.xy * isPosition)) / iResolution.y;
}

float antialising(float distance) {
    return 1. - smoothstep(0., norm(vec2(2., 2.), 0.).x, distance);
}

// Choose whether the trail attaches to the left or right edge of the cursor
// based on the direction of travel.
float determineStartVertexFactor(vec2 a, vec2 b) {
    float condition1 = step(b.x, a.x) * step(a.y, b.y);
    float condition2 = step(a.x, b.x) * step(b.y, a.y);
    return 1.0 - max(condition1, condition2);
}

vec4 saturate(vec4 color, float factor) {
    float gray = dot(color, vec4(0.299, 0.587, 0.114, 0.));
    return mix(vec4(gray), color, factor);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    fragColor = texture(iChannel0, fragCoord.xy / iResolution.xy);

    // Keep Ghostty's rendered cursor authoritative. A terminal application can
    // briefly park its cursor on the command line while redrawing. Animating
    // those positions makes the cursor appear to dive down and bounce back.
    // Cursor coordinates are pixels, measured from the bottom-left corner.
    float rowHeight = max(iCurrentCursor.w, iPreviousCursor.w);
    float columnWidth = max(iCurrentCursor.z, iPreviousCursor.z);
    float elapsed = iTime - iTimeCursorChange;
    if (rowHeight <= 0.0 || iCurrentCursor.z <= 0.0 || iPreviousCursor.z <= 0.0 ||
        elapsed < 0.0 || elapsed >= DURATION) {
        return;
    }
    vec2 delta = iCurrentCursor.xy - iPreviousCursor.xy;
    float verticalRows = abs(delta.y) / rowHeight;
    float horizontalColumns = abs(delta.x) / columnWidth;
    float bottomEdge = min(iCurrentCursor.y - iCurrentCursor.w,
                           iPreviousCursor.y - iPreviousCursor.w);
    bool touchesBottomUI = bottomEdge < rowHeight * BOTTOM_UI_ROWS;
    if (length(delta) < 0.5 || verticalRows > MAX_TRAIL_ROWS ||
        horizontalColumns > MAX_TRAIL_COLUMNS ||
        (touchesBottomUI && verticalRows > 0.5)) {
        return;
    }

    // The trail only ever occupies this rectangle. Skip polygon distance
    // calculations for the rest of the screen, even while moving continuously.
    vec2 boundsMin = min(iCurrentCursor.xy - vec2(0.0, iCurrentCursor.w),
                         iPreviousCursor.xy - vec2(0.0, iPreviousCursor.w)) - vec2(2.0);
    vec2 boundsMax = max(iCurrentCursor.xy + vec2(iCurrentCursor.z, 0.0),
                         iPreviousCursor.xy + vec2(iPreviousCursor.z, 0.0)) + vec2(2.0);
    if (any(lessThan(fragCoord, boundsMin)) || any(greaterThan(fragCoord, boundsMax))) {
        return;
    }

    // Always use elapsed wall time, never frame count or accumulated feedback.
    // Fade the entire trail out instead of leaving it fully opaque until cut off.
    float progress = clamp(elapsed / DURATION, 0.0, 1.0);
    float remaining = 1.0 - progress;
    float opacity = OPACITY * remaining * remaining;

    // Normalize fragment coordinates to the same space as the cursor.
    vec2 vu = norm(fragCoord, 1.);
    vec2 offsetFactor = vec2(-.5, 0.5);

    vec4 currentCursor = vec4(norm(iCurrentCursor.xy, 1.), norm(iCurrentCursor.zw, 0.));
    vec4 previousCursor = vec4(norm(iPreviousCursor.xy, 1.), norm(iPreviousCursor.zw, 0.));
    // Retract the tail toward the real cursor with an ease-out curve.
    vec4 tail = mix(currentCursor, previousCursor, remaining * remaining);

    // Pick the cursor edge the trail should start from.
    float vertexFactor = determineStartVertexFactor(currentCursor.xy, previousCursor.xy);
    float invertedVertexFactor = 1.0 - vertexFactor;

    // Corners of the parallelogram connecting the two cursor cells.
    vec2 v0 = vec2(currentCursor.x + currentCursor.z * vertexFactor, currentCursor.y - currentCursor.w);
    vec2 v1 = vec2(currentCursor.x + currentCursor.z * invertedVertexFactor, currentCursor.y);
    vec2 v2 = vec2(tail.x + tail.z * invertedVertexFactor, tail.y);
    vec2 v3 = vec2(tail.x + tail.z * vertexFactor, tail.y - tail.w);

    float sdfCurrentCursor = getSdfRectangle(vu, currentCursor.xy - (currentCursor.zw * offsetFactor), currentCursor.zw * 0.5);
    if (sdfCurrentCursor <= 0.0) {
        return; // Never repaint or move Ghostty's actual cursor.
    }
    float sdfTrail = getSdfParallelogram(vu, v0, v1, v2, v3);
    vec3 trail = clamp(saturate(iCurrentCursorColor, SATURATE).rgb, 0.0, 1.0);
    float coverage = antialising(sdfTrail) * opacity;
    fragColor.rgb = mix(fragColor.rgb, trail, coverage);
}
