float puddleCoverage(vec3 world,float moisture,int precipitation){
    if(precipitation!=1)return 0.0;
    float basin=noise3(vec3(world.x*0.22,0.7,world.z*0.22))*0.7+noise3(vec3(world.x*0.65,1.3,world.z*0.65))*0.3;
    float threshold=mix(0.90,0.30,clamp(moisture,0.0,1.0));
    return smoothstep(threshold,threshold+0.13,basin)*PUDDLE_AMOUNT;
}
float liquidRainMask(float rain,int precipitation,float temperature,float skyExposure){
    if(precipitation!=1 || temperature<0.15)return 0.0;
    return clamp(rain,0.0,1.0)*smoothstep(0.82,0.96,skyExposure);
}
void rainImpactFrame(vec2 cell,float time,out vec2 center,out float age){
    float phase=time*1.25+hash31(vec3(cell,0.4));
    float cycle=floor(phase);
    age=fract(phase);
    center=cell+vec2(0.25+0.50*hash31(vec3(cell,cycle+11.0)),0.25+0.50*hash31(vec3(cell,cycle+37.0)));
}
vec2 rainRipple(vec3 world,float time){
    if(RAIN_RING_STRENGTH<=0.0)return vec2(0.0);
    vec2 p=world.xz*(1.6*RAIN_IMPACT_DENSITY),base=floor(p),slope=vec2(0.0);
    // Include neighboring cells so expanding rings cross grid boundaries.
    for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){
        vec2 center;float age;
        rainImpactFrame(base+vec2(float(x),float(y)),time,center,age);
        vec2 delta=p-center;float r=length(delta),offset=r-age*0.72;
        float ring=offset*32.0*exp(-pow(offset*25.0,2.0))*smoothstep(0.0,0.06,age)*(1.0-age)*(1.0-age);
        slope+=delta/max(r,0.01)*ring*0.17;
    }
    return slope*RAIN_RING_STRENGTH;
}
float rainSplash(vec3 surface,vec3 toEye,float distanceToEye,float time){
    if(RAIN_SPLASH_STRENGTH<=0.0 || distanceToEye>24.0)return 0.0;
    float scale=1.6*RAIN_IMPACT_DENSITY;
    vec2 base=floor(surface.xz*scale);
    float splash=0.0;
    // Short ballistic droplets over the visible local surface plane.
    for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){
        vec2 cell=base+vec2(float(x),float(y)),center;float age;
        rainImpactFrame(cell,time,center,age);
        if(age>0.38)continue;
        float flight=age/0.38,angle=hash31(vec3(cell,7.0))*6.283185;
        for(int k=0;k<2;k++){
            float a=angle+float(k)*3.141593;
            vec2 drift=vec2(cos(a),sin(a))*flight*0.13;
            vec3 offset=vec3(center.x/scale-surface.x+drift.x,0.20*4.0*flight*(1.0-flight),center.y/scale-surface.z+drift.y);
            float along=dot(offset,toEye);
            vec3 perpendicular=offset-toEye*along;
            float radius=0.010+distanceToEye*0.0006;
            if(along>0.0 && along<distanceToEye)splash+=exp(-dot(perpendicular,perpendicular)/(radius*radius))*smoothstep(0.0,0.07,flight)*(1.0-flight);
        }
    }
    return clamp(splash,0.0,1.0)*RAIN_SPLASH_STRENGTH*(1.0-smoothstep(12.0,24.0,distanceToEye));
}
