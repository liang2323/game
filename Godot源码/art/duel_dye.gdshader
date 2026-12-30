shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D atlas_tex : source_color,filter_linear,repeat_disable;
uniform float warmth = 1.;
void vertex() {
	vec3 s=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),1.);
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*s.x,INV_VIEW_MATRIX[1]*s.y,INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
	vec4 pigment=texture(atlas_tex,UV);
	vec3 c=pigment.rgb;
	float y=dot(c,vec3(.299,.587,.114));
	// The guard, launch and landing drawings use the same ink curve.
	float warm=smoothstep(.033,.14,c.r-c.b)*smoothstep(.016,.061,c.r-c.g);
	float skin=warm*smoothstep(.35,.60,y)*(1.-smoothstep(.24,.4,c.r-c.g));
	// Preserve dark leather, red silk and the color of the weapon.
	vec3 body=mix(vec3(y),c,1.26);
	body=(body-vec3(.24))*1.083+vec3(.232,.243,.251);
	vec3 flesh=c+vec3(.132,.107,.102)*smoothstep(.34,.66,y)*warmth;
	vec3 lightened=mix(body,flesh,skin);
	ALBEDO=clamp(lightened,vec3(.018),vec3(1.))*COLOR.rgb;
	ALPHA=pigment.a*COLOR.a;
}
