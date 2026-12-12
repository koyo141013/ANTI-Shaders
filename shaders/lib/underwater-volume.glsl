// Included after shadowFog() and the ocean/atmosphere/detail libraries.
void integrateWater(vec3 ray,float distanceToSurface,vec3 sun,float skyLight,float time,out vec3 scatter,out vec3 transmission){
    float lengthToMarch=clamp(distanceToSurface,0.0,96.0);
    transmission=waterTransmission(distanceToSurface);
    float day=smoothstep(-0.08,0.15,sun.y);
#ifdef ANTI_NO_SUN
    day=0.0;
#endif
    float torch=pow(clamp(float(eyeBrightnessSmooth.x)/240.0,0.0,1.0),2.0);
    vec3 ambient=waterAmbient(day,skyLight)+vec3(0.065,0.032,0.012)*torch;
    scatter=ambient*(1.0-transmission);
    vec3 origin=(gbufferModelViewInverse*vec4(0.0,0.0,0.0,1.0)).xyz;
    float stepLength=lengthToMarch/float(UNDERWATER_STEPS);
    float cosine=clamp(dot(ray,sun),-1.0,1.0);
    float phase=0.04+0.13*(1.0-0.49)/pow(max(1.0+0.49-1.4*cosine,0.01),1.5);
    for(int i=0;i<UNDERWATER_STEPS;i++){
        float t=(float(i)+0.5)*stepLength;
        vec3 pos=origin+ray*t;
        vec3 world=pos+cameraPosition;
        vec3 atten=waterTransmission(t);
        float visible=0.0;
#ifndef ANTI_NO_SUN
        if(day*skyLight>0.001 && UNDERWATER_GODRAYS>0.0)visible=shadowFog(pos);
#endif
        // Project an animated surface light pattern along the sun direction.
        vec3 beam=vec3(world.xz-sun.xz*world.y/max(abs(sun.y),0.12),0.0).xzy;
        float bands=0.20+0.80*waterCausticsFast(beam*CAUSTIC_SCALE,time);
        vec3 sunLight=vec3(1.15,1.02,0.75)*visible*day*skyLight*phase*bands*UNDERWATER_GODRAYS;
        scatter+=atten*waterExtinction()*sunLight*stepLength*2.0;
        if(UNDERWATER_PARTICLES>0.0){
            vec3 q=world*0.7+vec3(0.0,time*0.055,0.0);
            vec3 cell=floor(q),local=fract(q)-0.5;
            float mote=step(0.91,hash31(cell))*pow(max(1.0-length(local)/0.34,0.0),3.0);
            float light=0.06+skyLight*day+torch*0.4;
            scatter+=atten*vec3(0.12,0.22,0.20)*mote*light*UNDERWATER_PARTICLES*min(stepLength,2.5);
        }
    }
}
