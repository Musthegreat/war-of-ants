shader_type canvas_item;

uniform sampler2D screen: hint_screen_texture;

uniform float grain_amount: hint_range(0.0, 1.0, 0.01) = 0.5;
uniform sampler2D noise;

void fragment() {
	COLOR = vec4(mix(texture(screen, UV).rgb, texture(noise, UV).rgb, grain_amount), 1.0);
}