// Cloud-shaped crepuscular rays. Included after shadowFog().
float shaftCloudLight(vec3 world,vec3 sun,float time,float rain){
    if(sun.y<0.03)return 0.0;
    if(world.y>CLOUD_HEIGHT+CLOUD_THICKNESS)return 1.0;
    float t=max((CLOUD_HEIGHT+CLOUD_THICKNESS*0.42-world.y)/sun.y,0.0);
    float cover=cloudDensity(world+sun*t,time,rain);
    return exp(-cover*SHAFT_CLOUD_CONTRAST);
}
vec3 integrateAirRays(vec3 ray,float distanceToSurface,vec3 sun,float day,float rain,float time,vec3 camera,vec3 origin,float skyExposure){
    if(VOLUMETRIC_STRENGTH<=0.0 || AIR_HAZE<=0.0 || day<0.001 || sun.y<0.03 || skyExposure<=0.0)return vec3(0.0);
    float marchLength=min(distanceToSurface,SUN_SHAFT_REACH);
    if(ray.y>0.001 && camera.y<CLOUD_HEIGHT){
        marchLength=min(marchLength,max((CLOUD_HEIGHT-camera.y)/ray.y,0.0));
    }
    float stepLength=marchLength/float(VOLUMETRIC_STEPS);
    float cosine=clamp(dot(ray,sun),-1.0,1.0);
    float phase=0.08+0.0384/pow(max(1.36-1.2*cosine,0.04),1.5);
    vec3 result=vec3(0.0);
    float viewTransmission=1.0;
    for(int i=0;i<VOLUMETRIC_STEPS;i++){
        float t=(float(i)+0.5)*stepLength;
        vec3 pos=origin+ray*t,world=camera+pos;
        float heightDensity=exp(-max(world.y-64.0,0.0)/180.0)*(1.0-smoothstep(CLOUD_HEIGHT-12.0,CLOUD_HEIGHT+CLOUD_THICKNESS,world.y));
        float sigma=0.0040*AIR_HAZE*heightDensity;
        float extinction=1.0-exp(-sigma*stepLength);
        float visible=shadowFog(pos)*shaftCloudLight(world,sun,time,rain);
        result+=vec3(1.0,0.97,0.89)*visible*phase*extinction*viewTransmission;
        viewTransmission*=1.0-extinction;
    }
    return result*VOLUMETRIC_STRENGTH*day*(1.0-rain*0.60)*clamp(skyExposure,0.0,1.0)*3.2;
}
