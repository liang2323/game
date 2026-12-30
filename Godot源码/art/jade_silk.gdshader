shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D fabric: source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D weave: hint_normal,filter_linear_mipmap_anisotropic;
void fragment(){
	vec3 rgb=texture(fabric,UV).rgb;
	float blue=smoothstep(0.018,0.082,(rgb.b-rgb.r)/max(0.25,rgb.b));
	vec3 jade=vec3(rgb.r*.76,rgb.g*1.34,rgb.b*1.18);
	ALBEDO=mix(rgb,jade,blue);
	ROUGHNESS=mix(.60,.76,blue);
	NORMAL_MAP=texture(weave,UV).rgb;
	NORMAL_MAP_DEPTH=.82;
	RIM=.12;
	RIM_TINT=.22;
}
