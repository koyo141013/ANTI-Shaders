float cloudShadowAt(vec3 world,vec3 sun,float time,float rain){
#ifdef ANTI_NO_SUN
    return 1.0;
#else
    if(CLOUD_SHADOWS<=0.0 || sun.y<0.08 || world.y>CLOUD_HEIGHT+CLOUD_THICKNESS)return 1.0;
    float t=max((CLOUD_HEIGHT+CLOUD_THICKNESS*0.36-world.y)/sun.y,0.0);
    float density=cloudDensity(world+sun*t,time,rain);
    float t2=max((CLOUD_HEIGHT+CLOUD_THICKNESS*0.62-world.y)/sun.y,0.0);
    density+=cloudDensity(world+sun*t2,time,rain)*0.6;
    return mix(1.0,exp(-density*2.4),CLOUD_SHADOWS);
#endif
}
