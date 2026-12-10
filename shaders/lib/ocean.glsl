// Height and its analytic derivatives share the same wave spectrum.
vec3 oceanWaves(vec2 p,float time){
    vec3 wave=vec3(0.0);
    for(int i=0;i<6;i++){
        float f=float(i);
        vec2 direction=normalize(vec2(cos(f*1.93+0.3),sin(f*1.93+0.3)));
        float k=0.48*pow(1.85,f);
        float amplitude=pow(0.48,f);
        float phase=dot(p,direction)*k-time*WATER_WAVE_SPEED*sqrt(9.81*k)*0.55;
        wave.x+=sin(phase)*amplitude;
        wave.yz+=direction*cos(phase)*amplitude*k;
    }
    return wave*WATER_WAVE_HEIGHT*WATER_WAVES;
}
vec3 oceanNormal(vec3 world,float time,float rain){
    vec3 wave=oceanWaves(world.xz,time);
    float t=time*WATER_WAVE_SPEED;
    vec2 ripple=vec2(sin(world.x*7.0+world.z*4.0+t*2.7)+sin(world.x*3.1-world.z*5.3-t*1.9)*0.5,cos(world.z*6.0-world.x*3.0-t*2.4)+cos(world.z*2.7+world.x*4.7+t*2.1)*0.5);
    vec2 slope=wave.yz+ripple*(0.028+rain*0.025)*WATER_RIPPLES*WATER_WAVES;
    return normalize(vec3(-slope.x,1.0,-slope.y));
}
vec3 waterExtinction(){
    vec3 extinction=vec3(0.14,0.048,0.025);
#if WATER_STYLE == 1
    extinction=vec3(0.20,0.085,0.040);
#elif WATER_STYLE == 2
    extinction=vec3(0.18,0.095,0.13);
#endif
    return extinction*mix(0.35,1.40,WATER_ABSORPTION)/max(WATER_CLARITY,0.15);
}
vec3 waterTransmission(float distanceInWater){return exp(-waterExtinction()*clamp(distanceInWater,0.0,128.0));}
vec3 waterAmbient(float day,float sky){
    vec3 tint=vec3(0.018,0.18,0.23);
#if WATER_STYLE == 1
    tint=vec3(0.009,0.075,0.16);
#elif WATER_STYLE == 2
    tint=vec3(0.055,0.14,0.065);
#endif
    return tint*(0.035+day*(0.12+0.88*clamp(sky,0.0,1.0)));
}
float dielectricFresnel(float cosine,float eta){
    float c=clamp(cosine,0.0,1.0);
    float sinT2=eta*eta*(1.0-c*c);
    if(sinT2>=1.0)return 1.0;
    float ct=sqrt(max(1.0-sinT2,0.0));
    float rs=(eta*c-ct)/max(eta*c+ct,0.00001);
    float rp=(c-eta*ct)/max(c+eta*ct,0.00001);
    return clamp((rs*rs+rp*rp)*0.5,0.0,1.0);
}
