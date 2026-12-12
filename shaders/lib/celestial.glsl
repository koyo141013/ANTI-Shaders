#include "/lib/night-events.glsl"
// Procedural night sky; no external star/galaxy textures.
vec2 starCube(vec3 d,out float face){
    vec3 a=abs(d);
    if(a.x>=a.y && a.x>=a.z){face=d.x>0.0?0.0:1.0;return d.yz/max(a.x,0.0001);}
    if(a.y>=a.z){face=d.y>0.0?2.0:3.0;return d.xz/max(a.y,0.0001);}
    face=d.z>0.0?4.0:5.0;return d.xy/max(a.z,0.0001);
}
vec3 starLayer(vec3 direction,float scale,float probability,float radius,float time){
    float face;vec2 p=starCube(direction,face)*scale;
    vec2 cell=floor(p);
    float seed=hash31(vec3(cell,face*91.7));
    vec2 center=vec2(hash31(vec3(cell+3.1,face)),hash31(vec3(cell-7.3,face)))*0.6+0.2;
    vec2 q=fract(p)-center;
    float width=max(radius,length(fwidth(p))*0.40);
    float core=exp(-dot(q,q)/(width*width))*radius*radius/(width*width);
    float halo=exp(-length(q)*11.0)*0.028;
    float twinkle=0.95+0.05*sin(time*0.9+seed*731.0);
    vec3 tint=mix(vec3(0.72,0.85,1.0),vec3(1.0,0.94,0.83),hash31(vec3(cell+19.0,face)));
    return tint*(core+halo)*step(1.0-probability,seed)*twinkle;
}
vec3 blueGalaxy(vec3 w){
    vec3 axis=normalize(vec3(0.35,0.72,0.60));
    float lane=dot(w,axis);
    float broad=exp(-lane*lane*18.0),core=exp(-lane*lane*160.0);
    vec3 p=w*8.0;
    float structure=noise3(p)*0.48+noise3(p*2.07+3.8)*0.30+noise3(p*4.13)*0.15+noise3(p*8.11)*0.07;
    float dust=smoothstep(0.38,0.68,noise3(w*22.0+4.1));
    float filaments=smoothstep(0.26,0.74,structure);
    vec3 nebula=vec3(0.012,0.034,0.082)*broad*filaments;
    nebula+=vec3(0.032,0.065,0.125)*core*filaments*(0.25+0.75*dust);
    return nebula*(0.35+0.65*dust)*MILKY_WAY;
}
vec3 celestialSky(vec3 w,vec3 sun,vec3 base,float time,float rain,int phase){
    vec3 sky=atmosphereSky(w,sun,base,rain);
    float night=1.0-smoothstep(-0.18,0.02,sun.y);
    float horizon=smoothstep(-0.02,0.14,w.y);
    if(night>0.001 && horizon>0.0){
        vec3 stars=starLayer(w,190.0,0.035*STAR_DENSITY,0.07,time)*1.2;
        stars+=starLayer(w,64.0,0.009*STAR_DENSITY,0.10,time)*1.6;
        sky+=(stars*STAR_STRENGTH+blueGalaxy(w)+auroraCurtains(w,time)+meteorTrail(w,time))*night*horizon*(1.0-rain);
        vec3 moon=-sun;
        float radius=0.012*MOON_SIZE;
        float disc=smoothstep(cos(radius),cos(radius*0.79),dot(w,moon));
        vec3 tangent=normalize(cross(moon,vec3(0.0,1.0,0.001)));
        float u=dot(w,tangent)/radius;
        float phaseValue=float(phase);
#if MOON_STYLE == 1
        phaseValue=3.0;
#endif
        float angle=phaseValue*0.785398163;
        float litSide=smoothstep(-0.035,0.035,sqrt(max(0.0,1.0-u*u))*cos(angle)+u*sin(angle));
        float craters=0.86+noise3(w*1200.0)*0.14;
        sky+=vec3(0.65,0.79,1.0)*disc*(0.015+litSide)*craters*night*(1.0-rain*0.85);
        sky+=vec3(0.025,0.052,0.11)*pow(max(dot(w,moon),0.0),900.0)*MOON_GLOW*night*(1.0-rain);
    }
    return sky*mix(1.0,NIGHT_SKY_BRIGHTNESS,night);
}
