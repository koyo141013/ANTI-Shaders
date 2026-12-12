vec3 auroraCurtains(vec3 ray,float time){
    if(AURORA_STRENGTH<=0.0 || ray.y<0.04)return vec3(0.0);
    vec2 p=ray.xz/max(ray.y,0.12);
    vec3 glow=vec3(0.0);
    for(int i=0;i<5;i++){
        float layer=float(i);
        vec2 q=p*(0.65+layer*0.05)+vec2(time*0.006,-time*0.002)+layer*0.37;
        float ribbon=sin(q.x*1.6+sin(q.y*0.85)*1.5+time*0.025)*0.55;
        float distanceToRibbon=abs(q.y-ribbon-layer*0.27);
        float curtain=exp(-distanceToRibbon*distanceToRibbon*18.0);
        float folds=0.4+0.6*pow(0.5+0.5*sin(q.x*15.0+noise3(vec3(q*2.5,layer))*4.0),2.0);
        float drift=0.5+0.5*noise3(vec3(q*0.7,time*0.012+layer));
        vec3 color=mix(vec3(0.025,0.20,0.12),vec3(0.13,0.045,0.24),clamp(layer*0.20+ray.y*0.25,0.0,1.0));
        glow+=color*curtain*folds*drift;
    }
    return glow*AURORA_STRENGTH*smoothstep(0.04,0.30,ray.y);
}
void meteorFrame(float cycle,out vec3 start,out vec3 tangent,out vec3 bitangent){
    float seed=hash31(vec3(cycle,5.3,1.7));
    float angle=seed*6.2831853;
    start=normalize(vec3(sin(angle),0.55+seed*0.2,cos(angle)));
    tangent=normalize(cross(start,vec3(0.0,1.0,0.001)));
    bitangent=normalize(cross(start,tangent));
}
vec3 meteorTrail(vec3 ray,float time){
    if(METEOR_STRENGTH<=0.0)return vec3(0.0);
    float cycle=floor(time/METEOR_INTERVAL),age=mod(time,METEOR_INTERVAL);
    if(age>1.6)return vec3(0.0);
    vec3 start,tangent,bitangent;meteorFrame(cycle,start,tangent,bitangent);
    float facing=dot(ray,start);if(facing<0.3)return vec3(0.0);
    vec2 q=vec2(dot(ray,tangent),dot(ray,bitangent))/facing;
    float head=age*0.30-0.15;
    float trail=smoothstep(head-0.15,head,q.x)*(1.0-smoothstep(head,head+0.004,q.x));
    float line=exp(-q.y*q.y/0.000012)*trail;
    float spark=exp(-dot(vec2(q.x-head,q.y),vec2(q.x-head,q.y))/0.000018);
    float envelope=smoothstep(0.0,0.18,age)*(1.0-smoothstep(1.1,1.6,age));
    return vec3(0.65,0.82,1.0)*(line*0.65+spark*1.5)*envelope*METEOR_STRENGTH;
}
