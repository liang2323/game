shader_type spatial;
render_mode cull_disabled,diffuse_burley;
void fragment(){
	vec3 v=COLOR.rgb;
	float skin=smoothstep(.095,.255,v.r);
	vec3 base=mix(v,vec3(.82,.545,.425)*(.68+.46*v.r),skin*.7);
	ALBEDO=OUTPUT_IS_SRGB ? pow(base,vec3(.4545)):base;
	ROUGHNESS=.74;
}
