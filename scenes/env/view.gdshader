shader_type canvas_item;

uniform vec4 color_0 : source_color = vec4(0.19607843137254902,0,0.06666666666666667,1);
uniform vec4 color_1 : source_color = vec4(0.37254901960784315,0.22745098039215686,0.3764705882352941,1);
uniform vec4 color_2 : source_color = vec4(0.5294117647058824,0.4,0.4470588235294118,1);
uniform vec4 color_3 : source_color = vec4(0.7176470588235294,0.6392156862745098,0.615686274509804,1);
uniform vec4 color_4 : source_color = vec4(0.9254901960784314,0.9098039215686274,0.7607843137254902,1);
uniform vec4 color_5 : source_color = vec4(0.42745098039215684,0.7176470588235294,0.7647058823529411,1);
uniform vec4 color_6 : source_color = vec4(0.3686274509803922,0.5019607843137255,0.6980392156862745,1);
uniform vec4 color_7 : source_color = vec4(0.3843137254901961,0.4392156862745098,0.3411764705882353,1);
uniform vec4 color_8 : source_color = vec4(0.5529411764705883,0.6352941176470588,0.3058823529411765,1);
uniform vec4 color_9 : source_color = vec4(0.8235294117647058,0.796078431372549,0.24313725490196078,1);
uniform vec4 color_10 : source_color = vec4(0.9686274509803922,0.8352941176470589,0.32941176470588235,1);
uniform vec4 color_11 : source_color = vec4(0.9098039215686274,0.7490196078431373,0.5725490196078431,1);
uniform vec4 color_12 : source_color = vec4(0.9058823529411765,0.5490196078431373,0.3568627450980392,1);
uniform vec4 color_13 : source_color = vec4(0.7764705882352941,0.43529411764705883,0.3686274509803922,1);
uniform vec4 color_14 : source_color = vec4(0.7647058823529411,0.2196078431372549,0.27450980392156865,1);
uniform vec4 color_15 : source_color = vec4(0.5764705882352941,0.2235294117647059,0.25882352941176473,1);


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
	vec4 colors[16] = {color_0,color_1,color_2,color_3,color_4,color_5,color_6,color_7,color_8,color_9,color_10,color_11,color_12,color_13,color_14,color_15};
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
