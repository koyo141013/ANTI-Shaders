// Requires settings.glsl and atmosphere.glsl. Colors are linear HDR.
vec3 celestialSky(vec3 w,vec3 sun,vec3 base,float time,float rain,int phase){
    vec3 sky=atmosphereSky(w,sun,base,rain);
    float night=1.0-smoothstep(-0.18,0.02,sun.y);
    float horizon=smoothstep(-0.02,0.18,w.y);
    if(night>0.001 && horizon>0.0){
        vec3 p=w*430.0;
        vec3 cell=floor(p),offset=fract(p)-0.5;
        float seed=hash31(cell);
        float star=pow(max(1.0-length(offset)*1.85,0.0),8.0)*step(0.995,seed);
        float twinkle=0.80+0.20*sin(time*1.2+seed*813.0);
        vec3 starColor=mix(vec3(0.65,0.80,1.0),vec3(1.0,0.78,0.57),hash31(cell+11.7));
        sky+=starColor*star*twinkle*night*horizon*(1.0-rain)*STAR_STRENGTH*2.2;
        float band=exp(-pow(dot(w,normalize(vec3(0.35,0.83,-0.43)))*8.0,2.0));
        float dust=noise3(w*15.0)*0.6+noise3(w*39.0)*0.4;
        sky+=vec3(0.038,0.044,0.075)*band*dust*night*horizon*(1.0-rain)*MILKY_WAY;
        vec3 moon=-sun;
        float disc=smoothstep(cos(0.012),cos(0.0095),dot(w,moon));
        vec3 tangent=normalize(cross(moon,vec3(0.0,1.0,0.001)));
        float u=dot(w,tangent)/0.012;
        float angle=float(phase)*0.785398163;
        float litSide=smoothstep(-0.06,0.06,sqrt(max(0.0,1.0-u*u))*cos(angle)+u*sin(angle));
        float craters=0.78+noise3(w*1200.0)*0.22;
        sky+=vec3(0.57,0.68,0.90)*disc*(0.035+litSide)*craters*night*(1.0-rain*0.85);
        sky+=vec3(0.05,0.07,0.12)*pow(max(dot(w,moon),0.0),220.0)*night*(1.0-rain);
    }
    return sky;
}
