shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture, filter_linear, repeat_disable;
uniform vec2 palms[2];
uniform vec2 origin;
uniform vec2 chest;
uniform vec2 target;
uniform float t;

float bell(float x) { return exp(-x*x); }
float hash(vec2 v){
	vec3 p=fract(v.xyx*vec3(.1031,.1030,.0973));
	p+=dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}
float mist(vec2 v){
	vec2 i=floor(v);
	vec2 u=fract(v);
	u=u*u*(3.-2.*u);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),u.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),u.x),u.y);
}
float fog(vec2 v){
	return mist(v)*.55+mist(v*2.1)*.27+mist(v*4.3)*.13+mist(v*9.)*.05;
}
float haze(float x,float width){return bell(x/width)+.21*bell(x/(width*3.));}
void fragment(){
	vec2 p=UV*vec2(1280.,960.);
	vec2 mid=(palms[0]+palms[1])*.5;
	vec2 h=p-mid;
	vec2 body=p-chest;
	float shroud=smoothstep(.04,.51,t)*(1.-smoothstep(.74,.963,t));
	float wind=smoothstep(.066,.35,t)*(1.-smoothstep(.612,.726,t));
	float ball=smoothstep(.395,.59,t)*(1.-smoothstep(.633,.69,t));
	float flight=smoothstep(.627,.675,t)*(1.-smoothstep(.796,.879,t));
	float progress=clamp((t-.628)/.172,0.,1.);
	float a=clamp((t-.80)/.197,0.,1.);
	float shock=smoothstep(.8,.809,t)*(1.-smoothstep(.05,1.,a));
	vec2 dir=normalize(target-origin);
	vec2 perp=vec2(-dir.y,dir.x);
	vec2 along=vec2(dot(p-origin,dir),dot(p-origin,perp));
	float length_jet=max(1.,distance(target,origin));
	float u=along.x/length_jet;
	float amp=min(1.,length_jet/340.);
	float track=sin(3.14159*clamp(u,0.,1.))*(19.+26.*sin(8.2*u-19.*t))*amp;
	float y=along.y-track;
	float x=length_jet*progress-along.x;
	vec2 d=p-target;
	float r=length(d);
	float ring=r-325.*(1.-pow(1.-a,2.7));
	vec2 bend=d/max(1.,r)*shock*(14.*bell(ring/16.)-6.*bell((ring+24.)/28.));
	float smoke=0.;
	float light=0.;
	float shine=0.;
	if(wind>0. && dot(body,body)<52000.){
		float radius=length(h);
		vec2 q=vec2(body.x,body.y*1.23);
		float noise=fog(q*.031+vec2(0.,t*10.));
		float wake=length(q)-97.+21.*(noise-.5)+sin(t*31.)*8.;
		bend+=q/max(1.,length(q))*wind*bell(wake/22.)*(noise*7.-1.);
		smoke+=.22*wind*bell(wake/19.)*noise;
		bend+=h/max(1.,radius)*sin(.12*radius-65.*t)*bell(radius/49.)*(1.8+2.*ball)*wind;
		for(int i=0;i<2;i++){
			float radius_hand=length(p-palms[i]);
			light+=wind*(.19*bell(radius_hand/24.)+.08*bell(radius_hand/8.));
		}
		light+=ball*(.11*bell(radius/41.)+.34*haze(radius-17.-noise*5.,3.7)*noise);
		shine+=ball*bell(radius/13.)*.23;
	}
	if(flight>0. && along.x>-45. && x>-145. && abs(y)<160.){
		float distance_front=length(vec2(x,y));
		float bow=length(vec2(x+28.,y*.81))-52.;
		float open=smoothstep(-16.,9.,along.x)*(1.-smoothstep(.78,.841,t)*(1.-smoothstep(.04,.98,u)));
		vec2 q=vec2(x*.011-t*12.,y*.041);
		float v=fog(q+vec2(t*4.,0.));
		float n=fog(q*1.65+3.8*v);
		float warp=(v-.5)*23.+(n-.5)*12.;
		float tail=smoothstep(21.,89.,x)*open*(1.-smoothstep(.808,.88,t));
		float air=haze(bow+warp*.37,5.3);
		bend+=flight*((perp*y-dir*(x+23.))/max(32.,distance_front)*7.*air+perp*(v-.5)*11.*bell(y/37.)*tail);
		smoke+=flight*(.15*air+.53*tail*bell((y+warp)/42.)*n);
		float plume=bell((y+warp)/23.)+1.3*bell((y+warp)/8.);
		light+=flight*tail*plume*(.038+.39*n*n);
		shine+=flight*tail*haze(y+warp*.6+sin(x*.042-57.*t)*7.,1.9)*n*n*.83;
		// Only hints of a long muzzle, brow and two swept-back horns in turbulent vapour.
		if(x<145.){
			float b=clamp(x/62.,0.,1.);
			float nose=y+warp*.24+3.3*sin(b*5.)-6.*b;
			float mask=smoothstep(-4.,5.,x)*(1.-smoothstep(51.,117.,x));
			float jaw=haze(nose-3.-b*9.+2.3*sin(x*.15),1.68)+.65*haze(nose+3.+b*8.,1.47);
			float breath=haze(nose+4.+b*8.+sin(.095*x+t*26.)*4.,1.31);
			float wisp=haze(nose-10.-b*5.+sin(.067*x+28.*t)*11.,1.38);
			float mane=haze(nose-9.-.28*(x-17.)-3.*sin(.12*x+24.*t),1.65)*smoothstep(16.,56.,x);
			float crest=haze(nose-4.-.39*(x-20.)-5.*sin(.086*x),1.9)*smoothstep(24.,52.,x);
			float whisker=haze(nose+6.+.19*x+7.*sin(.068*x-34.*t),1.4)*smoothstep(8.,38.,x);
			light+=flight*mask*(.41*jaw+.35*crest+.31*whisker+.18*bell(nose/13.)+.21*mane+.17*wisp+.16*breath)*(.48+n);
			shine+=flight*mask*(.23*jaw+.23*crest+.15*whisker+.12*mane+.91*bell((x-31.)/7.)*bell((nose-4.)/2.));
			light+=flight*.27*bell(distance_front/48.);
		}
	}
	vec3 col=texture(scene,SCREEN_UV+bend/vec2(1280.,960.)).rgb;
	col*=1.-shroud*vec3(.37,.32,.24)*(.53+.76*length((p-vec2(640.,490.))/vec2(770.,590.)));
	vec3 scatter=smoke*vec3(.77,.71,.52)+light*vec3(1.,.67,.19)+shine*vec3(1.,.89,.65);
	col+=scatter/(1.+.65*scatter);
	col+=shock*vec3(1.,.83,.53)*(.092*bell(ring/18.)+.58*bell(r/130.)*bell(a*6.));
	COLOR=vec4(col,1.);
}
