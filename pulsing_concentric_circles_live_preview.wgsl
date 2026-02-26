// Built for the "WGSL Live Preview" VS Code extension.
// Uses injected `wgsl_globals`.

@vertex
fn vs_main(@location(0) position: vec2f) -> @builtin(position) vec4f {
  return vec4f(position, 0.0, 1.0);
}

@fragment
fn fs_main(@builtin(position) frag_coord: vec4f) -> @location(0) vec4f {
  let uv = frag_coord.xy / wgsl_globals.resolution;
  let p = uv * 2.0 - 1.0;
  let aspect = wgsl_globals.resolution.x / wgsl_globals.resolution.y;
  let centered = vec2f(p.x * aspect, p.y);

  let r = length(centered);
  let wave_count = 18.0;
  let speed = 0.7;

  // Rings move outward over time; parity creates alternating black/white bands.
  let phase = fract(r * wave_count - wgsl_globals.time * speed);
  let ring = step(0.5, phase);

  // Slow global pulse that modulates ring contrast.
  let pulse = 0.5 + 0.5 * sin(wgsl_globals.time * 3.0);
  let bw = mix(0.15, 1.0, ring);
  let value = mix(0.5, bw, 0.6 + 0.4 * pulse);

  return vec4f(vec3f(value), 1.0);
}
