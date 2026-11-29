shader_type canvas_item;

uniform float aspect = 1.78;
uniform float hole : hint_range(0.0, 1.0) = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float stars(vec2 p) {
	vec2 g = p * 60.0;
	vec2 id = floor(g);
	vec2 f = fract(g) - 0.5;
	float h = hash(id);
	return step(0.97, h) * smoothstep(0.3, 0.0, length(f)) * (0.6 + 0.4 * sin(TIME * 2.0 + h * 50.0));
}

void fragment() {
	vec2 p = (UV - 0.5) * vec2(aspect, 1.0);
	float r = length(p);
	float rs = max(0.11 * hole, 0.0005);

	// gravitational lensing: displace star lookup near the hole
	vec2 lp = p * (1.0 + (0.06 * hole) / (r * r + 0.015));
	vec3 col = vec3(0.01, 0.01, 0.03) + vec3(stars(lp + 0.5));

	// accretion disk (tilted ellipse)
	vec2 q = vec2(p.x, p.y * 3.5);
	float rr = length(q);
	float ang = atan(q.y, q.x) + TIME * 1.5;
	float disk = smoothstep(rs * 1.3, rs * 1.9, rr) * (1.0 - smoothstep(rs * 2.0, rs * 4.5, rr)) * hole;
	vec3 outer = mix(vec3(0.6, 0.3, 1.0), vec3(0.2, 0.5, 1.0), 0.5 + 0.5 * sin(ang * 3.0));
	vec3 dc = mix(vec3(1.0), outer, smoothstep(rs * 1.5, rs * 3.5, rr));
	col += dc * disk * (0.7 + 0.3 * sin(ang * 6.0 - rr * 40.0));

	// photon ring + event horizon
	float ring = exp(-pow((r - rs * 1.15) / (rs * 0.1), 2.0)) * hole;
	col += vec3(0.8, 0.85, 1.0) * ring;
	col *= smoothstep(rs * 0.98, rs * 1.02, r);

	COLOR = vec4(col, 1.0);
}
