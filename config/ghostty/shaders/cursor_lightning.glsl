// Ghostty cursor storm shader.
//
// On each strike a random number of jagged lightning bolts fall from the top
// of the window and converge on the cursor at the same instant, with a short
// decaying screen shake on impact. Layers on top of any other custom shader
// (each shader gets the previous output in iChannel0).
//
// Easy on/off:
//   - Set ENABLE_BOLT / ENABLE_SHAKE to 0 to disable either part.
//   - Or comment out the custom-shader line in config.ghostty.
//
// NOTE: Ghostty only recompiles a custom shader when its configured *path*
// changes. After editing this file, fully restart Ghostty (or point the
// config at a new filename) to pick up the changes.
//
// Coordinate note: this assumes OpenGL (Y up). On Metal set Y_IS_DOWN to 1.

#define ENABLE_BOLT 1
#define ENABLE_SHAKE 1
#define Y_IS_DOWN 0

#if Y_IS_DOWN
const float Y_SIGN = -1.0;
#else
const float Y_SIGN = 1.0;
#endif

// ---------------------------------------------------------------------------
// Strike tuning
// ---------------------------------------------------------------------------
const float STRIKE_PERIOD = 0.0;  // seconds between auto strikes; 0 = only on move
const float STRIKE_LIFE   = 0.30; // seconds a strike lasts
const float FOCUS_GRACE   = 0.30; // ignore cursor changes this soon after focus gain
const int   MIN_BOLTS     = 1;    // fewest bolts per strike
const int   MAX_BOLTS     = 5;    // most bolts per strike
const int   BOLT_SEGS     = 14;   // jagged segments per bolt
const float BOLT_CORE_PX  = 0.7;  // bolt core width in pixels
const float BOLT_GLOW_PX  = 4.0;  // inner glow width in pixels
const float BOLT_HALO_PX  = 14.0; // soft outer halo width in pixels
const float BOLT_HALO_GAIN = 0.35;// outer halo brightness
const float BOLT_JITTER   = 0.07; // sideways jitter as fraction of bolt length
const float BOLT_GAIN     = 1.6;  // brightness
const vec3  BOLT_CORE_COLOR = vec3(0.90, 0.96, 1.00);
const vec3  BOLT_GLOW_COLOR = vec3(0.45, 0.65, 1.00);
const float IMPACT_GLOW_PX = 16.0;

// ---------------------------------------------------------------------------
// Shake tuning
// ---------------------------------------------------------------------------
const float SHAKE_AMP     = 0.15; // amplitude in cursor heights
const float SHAKE_FALLOFF = 20.0; // higher = shake dies faster
const float SHAKE_FREQ    = 45.0; // jitter updates per second

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------
float hash11(float p) {
    p = fract(p * 0.1031);
    p *= p + 33.33;
    p *= p + p;
    return fract(p);
}

float hash21(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

float sdSegment(vec2 p, vec2 a, vec2 b) {
    vec2 pa = p - a;
    vec2 ba = b - a;
    float h = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-6), 0.0, 1.0);
    return length(pa - ba * h);
}

// Map pixels into the same resolution-independent space the cursor uses.
vec2 toNorm(vec2 px, float isPosition) {
    return (px * 2.0 - iResolution.xy * isPosition) / iResolution.y;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = clamp(fragCoord.xy / iResolution.xy, 0.0, 1.0);
    vec4 base = texture(iChannel0, uv);

    // No cursor info yet: pass through.
    if (iCurrentCursor.z <= 0.0 || iCurrentCursor.w <= 0.0) {
        fragColor = base;
        return;
    }

    vec2 corner = toNorm(iCurrentCursor.xy, 1.0);
    vec2 csize = toNorm(iCurrentCursor.zw, 0.0);
    vec2 center = corner + vec2(csize.x * 0.5, -csize.y * 0.5);

    // Decide which strike (if any) is currently active.
    float moveAge = max(iTime - iTimeCursorChange, 0.0);
    float perAge = 1e9;
    float perSid = 0.0;
    if (STRIKE_PERIOD > 0.0) {
        float cyc = iTime / STRIKE_PERIOD;
        perSid = floor(cyc);
        perAge = fract(cyc) * STRIKE_PERIOD;
    }

    float age;
    float sid;
    if (perAge < STRIKE_LIFE) {
        age = perAge;
        sid = perSid;
    } else {
        age = moveAge;
        sid = floor(iTimeCursorChange * 13.0) + 3.0;
    }

    bool focused = iFocus > 0;
    float sinceFocus = max(iTime - iTimeFocus, 0.0);

    // Never render bolts while the window is unfocused. This removes any
    // in-flight strike (and its shake) the moment focus is lost, instead of
    // letting it fade out over the unfocused window.
    if (!focused) {
        fragColor = base;
        return;
    }

    // Don't strike in the moment right after gaining focus. Cursor changes
    // caused by the prompt redrawing on focus are ignored during this grace
    // window.
    if (sinceFocus < FOCUS_GRACE) {
        fragColor = base;
        return;
    }

    if (age >= STRIKE_LIFE) {
        fragColor = base;
        return;
    }

    // Screen shake while the strike is active.
    vec2 jitterPx = vec2(0.0);
#if ENABLE_SHAKE
    float decay = exp(-age * SHAKE_FALLOFF);
    float ampNorm = SHAKE_AMP * csize.y * decay;
    float tick = floor(iTime * SHAKE_FREQ);
    vec2 jitterNorm = (vec2(hash11(tick + 1.0), hash11(tick + 37.0)) - 0.5) * 2.0 * ampNorm;
    jitterPx = jitterNorm * (iResolution.y * 0.5);
    base = texture(iChannel0, clamp((fragCoord.xy + jitterPx) / iResolution.xy, 0.0, 1.0));
#endif

    vec3 col = base.rgb;

#if ENABLE_BOLT
    float aspect = iResolution.x / iResolution.y;
    float life = clamp(age / STRIKE_LIFE, 0.0, 1.0);
    float fade = 1.0 - smoothstep(0.35, 1.0, life);

    // Random number of bolts for this strike (inclusive range).
    float boltCount = float(MIN_BOLTS)
        + floor(hash11(sid * 7.13 + 2.0) * float(MAX_BOLTS - MIN_BOLTS + 1));
    boltCount = clamp(boltCount, 1.0, float(MAX_BOLTS));

    float px = 2.0 / iResolution.y;
    float coreW = BOLT_CORE_PX * px;
    float glowW = BOLT_GLOW_PX * px;
    float haloW = BOLT_HALO_PX * px;

    vec2 p = toNorm(fragCoord.xy + jitterPx, 1.0);
    vec2 end = center;

    float accCore = 0.0;
    float accGlow = 0.0;
    float accHalo = 0.0;

    for (int b = 0; b < MAX_BOLTS; b++) {
        if (float(b) >= boltCount) break;
        float fb = float(b);

        // Each bolt starts at the top of the window near the cursor's x.
        float startX = center.x + (hash21(vec2(sid * 3.1 + fb, 7.0 + fb)) - 0.5) * 1.2;
        startX = clamp(startX, -aspect, aspect);
        vec2 start = vec2(startX, Y_SIGN);

        vec2 delta = end - start;
        float segLen = length(delta);
        vec2 dir = delta / max(segLen, 1e-6);
        vec2 perp = vec2(-dir.y, dir.x);

        vec2 prev = start;
        for (int s = 1; s <= BOLT_SEGS; s++) {
            float tt = float(s) / float(BOLT_SEGS);
            float env = sin(tt * 3.14159265); // pin jitter to 0 at both ends
            float off = (hash21(vec2(sid * 1.7 + fb * 13.0, float(s) * 2.3 + fb)) - 0.5)
                      * 2.0 * BOLT_JITTER * segLen * env;
            vec2 pt = mix(start, end, tt) + perp * off;

            float d = sdSegment(p, prev, pt);
            accCore = max(accCore, 1.0 - smoothstep(0.0, coreW, d));
            accGlow = max(accGlow, 1.0 - smoothstep(0.0, glowW, d));
            float halo = 1.0 - smoothstep(0.0, haloW, d);
            accHalo = max(accHalo, halo * halo);
            prev = pt;
        }
    }

    vec3 bolt = BOLT_CORE_COLOR * accCore * 1.3
              + BOLT_GLOW_COLOR * accGlow * 0.9
              + BOLT_GLOW_COLOR * accHalo * BOLT_HALO_GAIN;
    col += bolt * fade * BOLT_GAIN;

    // Impact glow where the bolts hit the cursor.
    float impactW = IMPACT_GLOW_PX * px;
    float idist = length(p - end);
    float impact = 1.0 - smoothstep(0.0, impactW, idist);
    float impactHalo = 1.0 - smoothstep(0.0, impactW * 2.0, idist);
    col += BOLT_CORE_COLOR * impact * fade * 0.9;
    col += BOLT_GLOW_COLOR * impactHalo * impactHalo * fade * 0.35;
#endif

    fragColor = vec4(col, base.a);
}
