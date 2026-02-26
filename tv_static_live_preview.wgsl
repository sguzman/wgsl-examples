// Built for the "WGSL Live Preview" VS Code extension.
// This shader relies on injected `wgsl_globals` and should not redeclare it.

@vertex
fn vs_main(@location(0) position: vec2f) -> @builtin(position) vec4f {
  return vec4f(position, 0.0, 1.0);
}

fn hash12(p: vec2f) -> f32 {
  let p3 = fract(vec3f(p.x, p.y, p.x) * 0.1031);
  let p3_yzx = vec3f(p3.y, p3.z, p3.x);
  let q = p3 + dot(p3, p3_yzx + 33.33);
  return fract((q.x + q.y) * q.z);
}

@fragment
fn fs_main(@builtin(position) frag_coord: vec4f) -> @location(0) vec4f {
  let uv = frag_coord.xy / wgsl_globals.resolution;
  let stepped_time = floor(wgsl_globals.time * 30.0) / 30.0;
  let slow_time = stepped_time * 0.35;
  let slow_frame = floor(stepped_time * 12.0);

  let line = floor(frag_coord.y * 0.5);
  let jitter = (hash12(vec2f(slow_frame, line)) - 0.5) * 4.0;
  let sample_coord = floor(frag_coord.xy + vec2f(jitter, 0.0));

  let base_noise = hash12(sample_coord + vec2f(slow_time * 240.0, slow_time * 97.0));
  let scanline = 0.85 + 0.15 * sin((frag_coord.y + slow_time * 120.0) * 3.14159265);
  let flicker = 0.9 + 0.1 * hash12(vec2f(slow_frame * 0.37, 17.0));

  let speckle = step(0.9985, hash12(sample_coord + vec2f(slow_time * 500.0, 11.0)));
  let vignette = 1.0 - 0.25 * length((uv - 0.5) * 1.5);

  let static_value = max(base_noise * scanline * flicker * vignette, speckle);
  return vec4f(vec3f(static_value), 1.0);
}
