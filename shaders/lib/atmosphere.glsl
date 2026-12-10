float hash31(vec3 p){p=fract(p*0.1031);p+=dot(p,p.yzx+33.33);return fract((p.x+p.y)*p.z);}
float noise3(vec3 p){
    vec3 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);
    return mix(mix(mix(hash31(i),hash31(i+vec3(1,0,0)),f.x),mix(hash31(i+vec3(0,1,0)),hash31(i+vec3(1,1,0)),f.x),f.y),
               mix(mix(hash31(i+vec3(0,0,1)),hash31(i+vec3(1,0,1)),f.x),mix(hash31(i+vec3(0,1,1)),hash31(i+vec3(1,1,1)),f.x),f.y),f.z);
}
float cloudDensity(vec3 world,float time,float rain){
    float height=(world.y-CLOUD_HEIGHT)/CLOUD_THICKNESS;
    float envelope=smoothstep(0.0,0.12,height)*(1.0-smoothstep(0.58,1.0,height));
    vec3 p=world*vec3(0.006,0.012,0.006);
    p.xz+=vec2(time*0.009,time*0.003)*CLOUD_SPEED;
    float n=noise3(p)*0.60+noise3(p*2.03+7.1)*0.28+noise3(p*4.11)*0.12;
    float weather=noise3(vec3(p.x*0.38+3.1,0.37,p.z*0.38));
    float threshold=1.0-CLOUD_COVERAGE-rain*0.15+(height*height)*0.18-(weather-0.5)*0.45;
    float body=smoothstep(threshold,threshold+0.18,n)*envelope;
    if(CLOUD_DETAIL>0.0 && body>0.001){
        float erosion=noise3(p*9.7+vec3(0.0,time*0.025,0.0));
        body=max(0.0,body-(1.0-erosion)*CLOUD_DETAIL*(1.0-body)*0.35);
    }
    return body;
}
vec3 atmosphereSky(vec3 w,vec3 sun,vec3 base,float rain){
    float day=smoothstep(-0.08,0.15,sun.y);
    float sunset=exp(-abs(sun.y)*7.0)*day;
    vec3 horizon=mix(vec3(0.018,0.025,0.055),vec3(0.55,0.69,0.88),day);
    horizon=mix(horizon,vec3(1.0,0.44,0.17),sunset*pow(max(dot(w.xz,normalize(sun.xz+vec2(0.0001))),0.0),4.0)*0.68);
    vec3 zenith=mix(vec3(0.006,0.012,0.034),pow(max(base,vec3(0.22,0.40,0.70)),vec3(2.2)),day);
    vec3 c=mix(horizon,zenith,pow(clamp(w.y,0.0,1.0),0.45));
    c+=vec3(1.4,1.05,0.65)*pow(max(dot(w,sun),0.0),512.0)*day;
    c=mix(c,vec3(dot(c,vec3(0.2126,0.7152,0.0722)))*0.82,rain*0.7);
    return c;
}
vec3 reflectedSky(vec3 w,vec3 origin,vec3 sun,vec3 sky,float time,float rain){
    vec3 c=atmosphereSky(w,sun,sky,rain);
#ifndef ANTI_NO_SUN
    if(w.y>0.02){
        float t=(CLOUD_HEIGHT+CLOUD_THICKNESS*0.4-origin.y)/w.y;
        if(t>0.0){
            float d=cloudDensity(origin+w*t,time,rain);
            float day=smoothstep(-0.08,0.15,sun.y);
            vec3 light=mix(vec3(0.05,0.065,0.12),vec3(0.92,0.88,0.78),day);
            c=mix(c,light,d*0.88);
        }
    }
#endif
    return c;
}
