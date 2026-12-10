vec3 plantWind(vec3 world,float id,float time){
    float leaves=abs(id-10001.0)<0.5?1.0:0.0;
    float grass=abs(id-10002.0)<0.5?1.0:0.0;
    float tip=grass*smoothstep(0.10,0.85,fract(world.y+0.01));
    float strength=(leaves*0.055+tip*0.11)*WIND_STRENGTH;
    float phase=world.x*0.42+world.z*0.31+time*1.6;
    return vec3(sin(phase)+sin(phase*0.57)*0.4,sin(phase*0.8)*leaves*0.16,cos(phase*0.83))*strength;
}
