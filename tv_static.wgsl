struct Globals {
  time: f32,
  _pad0: f32,
  resolution: vec2<f32>,
}

@group(0) @binding(0) var<uniform> globals: Globals;

@vertex
fn vs_main(@builtin(vertex_index) vertex_index: u32) -> @builtin(position) vec4<f32> {
  let pos = array<vec2<f32>, 3>(
    vec2<f32>(-1.0, -3.0),
    vec2<f32>(-1.0, 1.0),
    vec2<f32>(3.0, 1.0),
  );
  return vec4<f32>(pos[vertex_index], 0.0, 1.0);
}

fn hash12(p: vec2<f32>) -> f32 {
  let p3 = fract(vec3<f32>(p.x, p.y, p.x) * 0.1031);
  let p3_yzx = vec3<f32>(p3.y, p3.z, p3.x);
  let q = p3 + dot(p3, p3_yzx + 33.33);
  return fract((q.x + q.y) * q.z);
}

@fragment
fn fs_main(@builtin(position) frag_coord: vec4<f32>) -> @location(0) vec4<f32> {
  let uv = frag_coord.xy / globals.resolution;

  let frame = floor(globals.time * 60.0);
  let line = floor(frag_coord.y * 0.5);
  let horizontal_jitter = (hash12(vec2<f32>(frame, line)) - 0.5) * 6.0;

  let sample_coord = floor(frag_coord.xy + vec2<f32>(horizontal_jitter, 0.0));
  let base_noise = hash12(sample_coord + vec2<f32>(globals.time * 240.0, globals.time * 97.0));

  let scanline = 0.85 + 0.15 * sin((frag_coord.y + globals.time * 120.0) * 3.14159265);
  let flicker = 0.9 + 0.1 * hash12(vec2<f32>(frame * 0.37, 17.0));

  let speckle = step(0.997, hash12(sample_coord + vec2<f32>(globals.time * 1000.0, 11.0)));
  let vignette = 1.0 - 0.25 * length((uv - 0.5) * 1.5);

  let static_value = max(base_noise * scanline * flicker * vignette, speckle);
  let color = vec3<f32>(static_value);
  return vec4<f32>(color, 1.0);
}
