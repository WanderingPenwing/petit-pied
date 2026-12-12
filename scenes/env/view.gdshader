shader_type canvas_item;

uniform vec4 color_0 : source_color = vec4(1,1,1,1);
uniform vec4 color_1 : source_color = vec4(0.4117647058823529,0.5490196078431373,1,1);
uniform vec4 color_2 : source_color = vec4(0.07058823529411765,0.07058823529411765,0.07058823529411765,1);
uniform vec4 color_3 : source_color = vec4(0.07058823529411765,0.07058823529411765,0.07058823529411765,1);
uniform vec4 color_4 : source_color = vec4(0.07058823529411765,0.07058823529411765,0.07058823529411765,1);



vec3 rgb_to_yuv(vec4 rgba) {
    float R = rgba.r;
	float G = rgba.g;
	float B = rgba.b;
    float Y = 0.299 * R + 0.587 * G + 0.114 * B;
    float U = -0.147 * R - 0.289 * G + 0.436 * B;
    float V = 0.615 * R - 0.515 * G - 0.100 * B;
    return vec3(Y, U, V);
}

void fragment() {
	vec4 colors[5] = {color_0,color_1,color_2,color_3,color_4};
	float min_diff = 1000.0;
	vec4 min_color = vec4(0.0, 0.0, 0.0, 1.0);
	vec4 temp = texture(TEXTURE, UV, 0.0);

	for (int i = 0; i < colors.length(); i++) {
		float curr_dist = distance(rgb_to_yuv(colors[i]), rgb_to_yuv(temp));
		if (curr_dist < min_diff) {
			min_diff = curr_dist;
			min_color = colors[i];
		}
	}
	
	COLOR.rgb = min_color.rgb;
}
