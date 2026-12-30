shader_type canvas_item;
render_mode unshaded;
void fragment(){
	vec4 ink=texture(TEXTURE, UV);
	if (ink.a>0.01){
		// Warm key from the clearing, cool shade on the forest side.
		vec2 p=TEXTURE_PIXEL_SIZE;
		float top=texture(TEXTURE,UV-vec2(0.0,2.0)*p).a;
		float light=texture(TEXTURE,UV+vec2(2.0,-1.5)*p).a;
		float rim=clamp(1.0-0.5*(top+light),0.0,1.0);
		float far=1.0-smoothstep(.31,.66,UV.y);
		float lum=dot(ink.rgb,vec3(.299,.587,.114));
		vec3 c=mix(vec3(lum),ink.rgb,1.045);
		c=c*vec3(1.035,1.006,.973)+vec3(.005,.009,.012);
		c+=vec3(.137,.101,.053)*rim;
		c=mix(c,vec3(.58,.548,.462),.082*far);
		ink.rgb=c;
	}
	COLOR=ink;
}
