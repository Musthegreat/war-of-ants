shader_type spatial;
render_mode cull_disabled, shadows_disabled, unshaded, depth_prepass_alpha;

uniform float outline_size: hint_range(0.0, 1.0, 0.01) = 1;
uniform float outline_softnes: hint_range(0.0, 0.1, 0.001) = 0.001;

uniform float outer_diameter: hint_range(0.0, 1.0, 0.01) = 0.5;
uniform float inner_diameter: hint_range(0.0, 1.0, 0.01) = 0.4;

uniform vec3 color: source_color = vec3(1.0);

void fragment() {
	float d = distance(UV, vec2(0.5, 0.5));
	
	float i_d = inner_diameter * outline_size;
	float o_d = outer_diameter * outline_size;
	
	float circle = smoothstep(-o_d, -o_d + outline_softnes, -d) - smoothstep(-i_d, -i_d + outline_softnes, -d);
	
	ALBEDO = vec3(circle) * color;
	ALPHA = circle;
}
