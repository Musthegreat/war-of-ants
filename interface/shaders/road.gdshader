shader_type spatial;
render_mode shadows_disabled;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec2 uv = UV;
	uv.y *= 2.0;
	
	float col = 0.5 - distance(uv.y, 0.5);
	ALBEDO = vec3(1.0);
	ALPHA = col;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
