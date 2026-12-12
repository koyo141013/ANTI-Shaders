// Inexpensive field for volume marching; do not run cellular searches per step.
float waterCausticsFast(vec3 world,float time){
    vec2 p=world.xz*1.8;
    float a=sin(p.x+sin(p.y*0.83+time*0.71)+time*0.9);
    float b=sin(p.y+sin(p.x*0.71-time*0.83)-time*0.67);
    return pow(clamp(1.0-abs(a+b)*0.75,0.0,1.0),9.0);
}
float causticCells(vec2 p,float time){
    vec2 cell=floor(p),local=fract(p);
    float nearest=8.0,second=8.0;
    for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){
        vec2 grid=vec2(float(x),float(y));
        vec2 seed=vec2(hash31(vec3(cell+grid,17.0)),hash31(vec3(cell+grid,43.0)));
        vec2 point=grid+0.5+0.28*sin(seed*6.283185+time*vec2(0.72,-0.58))-local;
        float d=dot(point,point);
        if(d<nearest){second=nearest;nearest=d;}else second=min(second,d);
    }
    // Bright connected ridges follow the boundaries between refracted light cells.
    return exp(-max(sqrt(second)-sqrt(nearest),0.0)*21.0);
}
float waterCaustics(vec3 world,float time){
#if CAUSTIC_QUALITY == 0
    return waterCausticsFast(world*CAUSTIC_SCALE,time);
#else
    vec2 p=world.xz*1.45*CAUSTIC_SCALE;
    p+=vec2(sin(p.y*0.61+time*0.30),cos(p.x*0.57-time*0.26))*0.22;
    return causticCells(p,time);
#endif
}
vec3 causticSpectrum(vec3 world,float time){
    float center=waterCaustics(world,time);
    if(CAUSTIC_DISPERSION<=0.0)return vec3(center);
#if CAUSTIC_QUALITY == 0
    return vec3(center);
#else
    vec3 offset=vec3(0.028,0.0,-0.018)*CAUSTIC_DISPERSION/max(CAUSTIC_SCALE,0.1);
    return vec3(waterCaustics(world+offset,time),center,waterCaustics(world-offset,time));
#endif
}
vec3 causticLight(vec3 world,vec3 sun,float time,float visibility,float rain){
    float daylight=smoothstep(0.02,0.18,sun.y);
    if(daylight*visibility*WATER_CAUSTICS<=0.001)return vec3(0.0);
    vec3 projected=vec3(world.xz-sun.xz*world.y/max(sun.y,0.12),0.0).xzy;
    return causticSpectrum(projected,time)*vec3(0.24,0.37,0.29)*daylight*clamp(visibility,0.0,1.0)*(1.0-rain)*WATER_CAUSTICS;
}
float crestFoam(vec3 wave,vec3 world,float time){
    if(WATER_WHITE_CAPS<=0.0 || WATER_WAVES<=0.0 || WATER_WAVE_HEIGHT<=0.0)return 0.0;
    float crest=smoothstep(0.58,1.18,wave.x/max(WATER_WAVE_HEIGHT*WATER_WAVES,0.001));
    float steep=smoothstep(0.12,0.42,length(wave.yz));
    float breakup=smoothstep(0.38,0.72,noise3(world*2.0+vec3(time*0.12,0.0,-time*0.16)));
    return crest*steep*breakup*WATER_WHITE_CAPS;
}
float shorelineFoam(vec3 world,float thickness,float time){
    float edge=1.0-smoothstep(0.06,0.85,thickness);
    float noise=noise3(world*1.4+vec3(time*0.18,0.0,-time*0.12));
    float wave=0.55+0.45*sin(thickness*13.0-time*1.7+noise*5.0);
    return edge*smoothstep(0.20,0.72,noise+wave*0.35)*WATER_FOAM;
}
