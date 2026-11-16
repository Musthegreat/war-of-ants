shader_type spatial;
render_mode unshaded;
//#include "res://interface/shaders/helpers/edge_texture.gdshaderinc" 

//uniform sampler2D TexDepthBuffer: hint_depth_texture;
uniform sampler2D screen: hint_screen_texture;
uniform vec2 tex_size = vec2(1152, 648);

uniform int glare_count = 20;
uniform float glare_step_size = 0.4;
uniform float glare_strength: hint_range(0.01, 1.0, 0.01) = 0.6;

void fragment() {
	vec2 gdir = normalize(vec2(sqrt(0.5))) / tex_size.xy;
	vec2 gdir2 = normalize(vec2(-1, 1)) / tex_size.xy;
	
	vec3 glare = vec3(0);
	
	for (int i = -glare_count; i <= glare_count; i++) {
		float d = float(i) * glare_step_size;
		vec2 p = UV + gdir * d;
		vec2 p2 = UV + gdir2 * d;
		
		float sigma = float(glare_count) * glare_step_size * 0.45;
		float w = exp(-d*d / (sigma*sigma));
		
		glare += texture(screen, p).rgb * w;
		glare += texture(screen, p2).rgb * w;
	}
	vec3 col = mix(glare, texture(screen, UV).rgb, glare_strength);
	ALBEDO = col;
}