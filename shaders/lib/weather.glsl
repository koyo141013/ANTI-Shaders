float puddleCoverage(vec3 world,float moisture,int precipitation){
    if(precipitation!=1)return 0.0;
    float basin=noise3(vec3(world.x*0.22,0.7,world.z*0.22))*0.7+noise3(vec3(world.x*0.65,1.3,world.z*0.65))*0.3;
    float threshold=mix(0.90,0.30,clamp(moisture,0.0,1.0));
    return smoothstep(threshold,threshold+0.13,basin)*PUDDLE_AMOUNT;
}
vec2 rainRipple(vec3 world,float time){
    vec2 cell=floor(world.xz*1.4),p=fract(world.xz*1.4)-0.5;
    float seed=hash31(vec3(cell,0.4));
    p-=vec2(seed-0.5,fract(seed*17.3)-0.5)*0.45;
    float age=fract(time*0.8+seed),r=length(p);
    float ring=exp(-pow((r-age*0.7)*22.0,2.0))*(1.0-age);
    return p/max(r,0.01)*ring*sin((r-age*0.7)*60.0)*0.075;
}
