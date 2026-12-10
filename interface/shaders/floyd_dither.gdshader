shader_type canvas_item;

const float lookupSize = 64.0;
const float errorCarry = 0.5;
uniform bool use_screen = true;
uniform bool enabled = true;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

vec3 getColor(vec2 coords, vec2 iResolution){
	vec2 uv = coords / iResolution.xy;
	vec3 color = texture(screen_texture, uv).rgb;
	return vec3(1.0) - color;
}

void fragment() {
	vec2 iResolution = 1.0 / SCREEN_PIXEL_SIZE;
	int topGapY = int(iResolution.y - FRAGCOORD.y);
	
	int cornerGapX = int((FRAGCOORD.x < 10.0) ? FRAGCOORD.x : iResolution.x - FRAGCOORD.x);
	int cornerGapY = int((FRAGCOORD.y < 10.0) ? FRAGCOORD.y : iResolution.y - FRAGCOORD.y);
	int cornerThreshhold = ((cornerGapX == 0) || (topGapY == 0)) ? 5 : 4;
	// Place fragment code here.
		if (cornerGapX+cornerGapY < cornerThreshhold) {
				
		COLOR = vec4(0,0,0,1);
		
	} else if (topGapY < 0) {
		
			if (topGapY == 19) {
				COLOR = vec4(0,0,0,1);
			} 
			else {
				COLOR = vec4(1,1,1,1);
			}
	}
	else {
		
		vec3 xErrc = vec3(0.0);
		for (float xLook = 0.0; xLook<lookupSize; xLook++) {
			vec3 color;
			if (use_screen == true) {
				color = getColor(FRAGCOORD.xy + vec2(-lookupSize + xLook, 0), iResolution);
			}
			else {
				color = COLOR.rgb;
			}
			color += xErrc;
			vec3 bits;
			bits.r = color.r >= 0.5 ? 1.0 : 0.0;
			bits.g = color.g >= 0.5 ? 1.0 : 0.0;
			bits.b = color.b >= 0.5 ? 1.0 : 0.0;
			xErrc = (color - bits) * errorCarry;
		}
		
		vec3 yErrc = vec3(0.0);
		for (float yLook = 0.0; yLook<lookupSize; yLook++) {
			vec3 color;
			if (use_screen == true) {
				color = getColor(FRAGCOORD.xy + vec2(0, -lookupSize + yLook), iResolution);
			}
			else {
				color = COLOR.rgb;
			}
			color += yErrc;
			vec3 bits;
			bits.r = color.r >= 0.5 ? 1.0 : 0.0;
			bits.g = color.g >= 0.5 ? 1.0 : 0.0;
			bits.b = color.b >= 0.5 ? 1.0 : 0.0;
			yErrc = (color - bits) * errorCarry;
		}
		
		vec3 finalColor;
			if (use_screen == true) {
				finalColor = getColor(FRAGCOORD.xy, iResolution);
			}
			else {
				finalColor = COLOR.rgb;
			}
		finalColor += xErrc * 0.5 + yErrc * 0.5;
		vec3 finalBits;
		finalBits.r = finalColor.r >= 0.5 ? 1.0 : 0.0;
		finalBits.g = finalColor.g >= 0.5 ? 1.0 : 0.0;
		finalBits.b = finalColor.b >= 0.5 ? 1.0 : 0.0;
		yErrc = (finalColor - finalBits) * errorCarry;
		
		if (enabled == true) {
			COLOR = vec4(finalBits, 1.0);
		}
		else {
			COLOR = vec4(0.0);
		}
	}
	
}