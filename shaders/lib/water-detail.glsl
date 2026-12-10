float waterCaustics(vec3 world,float time){
    vec2 p=world.xz*1.8;
    float a=sin(p.x+sin(p.y*0.83+time*0.71)+time*0.9);
    float b=sin(p.y+sin(p.x*0.71-time*0.83)-time*0.67);
    return pow(clamp(1.0-abs(a+b)*0.75,0.0,1.0),9.0);
}
float shorelineFoam(vec3 world,float thickness,float time){
    float edge=1.0-smoothstep(0.06,0.85,thickness);
    float noise=noise3(world*1.4+vec3(time*0.18,0.0,-time*0.12));
    float wave=0.55+0.45*sin(thickness*13.0-time*1.7+noise*5.0);
    return edge*smoothstep(0.20,0.72,noise+wave*0.35)*WATER_FOAM;
}
