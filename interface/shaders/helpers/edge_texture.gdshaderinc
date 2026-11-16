uniform float add : hint_range(0.0, 0.002, 0.0001);
uniform float threshold : hint_range(0.0, 1.0, 0.001);
uniform float threshold2 : hint_range(0.0, 1.0, 0.001);
uniform vec4 edgeColour : source_color;
uniform vec4 edgeColour2 : source_color;
uniform vec4 nonEdgeColour : source_color;

vec3 rgb2hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	
	float d = q.x - min(q.w, q.y);
	float e = 1.0e-10;
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}

vec3 hsv2rgb(vec3 c) {
	vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
	return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

vec4 getEdgeTex2D(sampler2D tex, vec2 screen_uv) {
	vec3 up = rgb2hsv((texture(tex, vec2(screen_uv.x, screen_uv.y + add))).rgb);
	vec3 down = rgb2hsv((texture(tex, vec2(screen_uv.x, screen_uv.y - add))).rgb);
	vec3 left = rgb2hsv((texture(tex, vec2(screen_uv.x - add, screen_uv.y))).rgb);
	vec3 right = rgb2hsv((texture(tex, vec2(screen_uv.x + add, screen_uv.y))).rgb);
	vec3 real = rgb2hsv((texture(tex, screen_uv)).rgb);
	
	vec4 out_tex = vec4(0);
	
	if(abs(real.z - up.z) > threshold || abs(real.z - down.z) > threshold || abs(real.z - left.z) > threshold || abs(real.z - right.z) > threshold){
		out_tex.rgb = edgeColour.rgb;
	} else if(abs(real.z - up.z) > threshold2 || abs(real.z - down.z) > threshold2 || abs(real.z - left.z) > threshold2 || abs(real.z - right.z) > threshold2){
		out_tex.rgb = edgeColour2.rgb;
	} else {
		out_tex.rgb = nonEdgeColour.rgb;
	}
	return out_tex;
}