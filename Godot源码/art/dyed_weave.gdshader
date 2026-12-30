shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D base_tex: source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D bump: hint_normal,filter_linear_mipmap_anisotropic;
uniform sampler2D orm: hint_default_white,filter_linear_mipmap_anisotropic;
uniform int role;
uniform int period=1;
void fragment(){
 vec3 c=texture(base_tex,UV).rgb;
 vec3 pack=texture(orm,UV).rgb;
 float head=COLOR.r;
 float warm=smoothstep(.3,.66,c.r)*(1.-smoothstep(.0,.14,c.b-c.r));
 vec2 px=UV*1580.;
 float lod=1.-smoothstep(.24,1.2,max(fwidth(px.x),fwidth(px.y)));
 float grain=cos(6.283*px.x)*sin(6.283*px.y);
 float light=dot(c,vec3(.31,.54,.15));
 float blues=smoothstep(.08,.32,(c.b-c.r)/max(.13,c.b));
 float rust=smoothstep(.11,.36,(c.r-c.b)/max(.13,c.r));
 float hair=(1.-smoothstep(.12,.35,light))*head;
 float textile=(1.-head)*(1.-warm);
 vec3 dye=vec3(.91,1.035,1.12);
 if(role==3)dye=vec3(1.1,.91,.78);
 vec3 fabric=c*dye;
 if(role==1){
  fabric=mix(c,light*vec3(.83,.262,.467)+vec3(.087,.005,.033),blues);
  fabric=mix(fabric,light*vec3(.42,.147,.299),blues*COLOR.b*.42);
  fabric=mix(fabric,light*vec3(.54,.23,.355),.21);
 }else if(role==2){
  vec3 indigo=c*vec3(.58,.76,.87);
  fabric=mix(fabric,indigo,blues*.84);
 }else if(role==5){
  fabric=mix(c,light*vec3(.445,.65,.574),blues);
  fabric=mix(fabric,vec3(.91,.811,.69)*light,.27);
 }else if(role==4){
  fabric=mix(c,light*vec3(.335,.229,.393),rust);
  fabric*=vec3(.9,.879,1.06);
 }
 if(role==6)fabric=light*vec3(.84,.56,.29);
 if(role==7)fabric=mix(c,light*vec3(.34,.95,.74),blues);
 if(role==8)fabric=light*vec3(.55,.68,.87);
 if(role>1 && period!=1){
  vec3 tint=vec3(1.);
  if(role==2)tint=period==0?vec3(.16,.76,.73):vec3(.86,.47,.18);
  if(role==3)tint=period==0?vec3(.27,.31,.51):vec3(.51,.55,.56);
  if(role==4)tint=period==0?vec3(.32,.18,.45):vec3(.44,.105,.07);
  if(role==5)tint=period==0?vec3(.56,.29,.49):vec3(.39,.43,.65);
  if(role>=6)tint=period==0?vec3(.31,.56,.51):vec3(.67,.39,.28);
  fabric=mix(fabric,tint*light,(role==3||role==4?rust:blues)*.93);
 }
 vec3 skin=c*vec3(1.,.98,.968);
 if(role==1)skin=mix(c*vec3(1.,.95,.971),vec3(.61,.343,.257),warm*.113);
 if(role==5 || role==8)skin=mix(skin,vec3(.142,.15,.16)+light*.65,hair*smoothstep(.33,.8,COLOR.g));
 if(role==1 && head>.8){
  float cheek=length((abs(UV2)-vec2(.043,.032))*vec2(38.,64.));
  float mouth=length((UV2-vec2(0.,.0005))*vec2(41.,203.));
  skin=mix(skin,vec3(.75,.173,.19),.19*(1.-smoothstep(.04,1.,cheek))*warm);
  skin*=mix(vec3(1.),vec3(.95,.62,.69),1.-smoothstep(.37,1.07,mouth));
 }
 vec3 col=mix(skin,fabric,textile);
 ALBEDO=col*(1.+.083*lod*grain*textile);
 NORMAL_MAP=texture(bump,UV).rgb;
 NORMAL_MAP_DEPTH=mix(.55,.185,head);
 ROUGHNESS=mix(clamp(pack.g,.4,.88),.68,head);
 METALLIC=min(.49,pack.b)*(1.-head);
 RIM=.083;
 RIM_TINT=.23;
}
