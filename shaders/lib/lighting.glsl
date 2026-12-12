varying float cloudLight;
uniform int heldBlockLightValue;
uniform int heldBlockLightValue2;
uniform sampler2D shadowtex0;
uniform mat4 gbufferModelViewInverse;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;
uniform vec3 shadowLightPosition;
uniform vec3 sunPosition;
uniform float rainStrength;
const int shadowMapResolution = 2048; // [1024 2048 4096]
const float shadowDistance = 96.0; // [64.0 96.0 128.0]
const float shadowDistanceRenderMul = 1.0;
const float sunPathRotation = -25.0;
const float ambientOcclusionLevel = 0.8;
float visibility(vec3 viewPos, vec3 viewNormal) {
#ifdef ANTI_NO_SUN
    return 1.0;
#else
    vec3 playerPos = (gbufferModelViewInverse * vec4(viewPos, 1.0)).xyz;
    vec3 normalWorld = normalize(mat3(gbufferModelViewInverse) * viewNormal);
    vec4 s = shadowProjection * shadowModelView * vec4(playerPos + normalWorld * 0.055, 1.0);
    vec3 uv = s.xyz / s.w * 0.5 + 0.5;
    if (any(lessThan(uv,vec3(0.001))) || any(greaterThan(uv,vec3(0.999)))) return 1.0;
    float result = 0.0;
    float blocker=0.0; float blockers=0.0;
    for(int k=0;k<8;k++){
        float a=float(k)*2.39996323;
        vec2 d=vec2(cos(a),sin(a))*3.0/float(shadowMapResolution);
        float z=texture2D(shadowtex0,uv.xy+d).r;
        if(z<uv.z-0.00045){blocker+=z;blockers+=1.0;}
    }
    float radius=1.0;
    if(blockers>0.0)radius=clamp((uv.z-blocker/blockers)*240.0,1.0,3.5);
    float bias = 0.00015 + 0.0003 * (1.0 - max(dot(viewNormal, normalize(shadowLightPosition)),0.0));
    for(int k=0;k<12;k++) {
        float a=float(k)*2.39996323;
        vec2 offset=vec2(cos(a),sin(a))*sqrt((float(k)+0.5)/12.0)*radius/float(shadowMapResolution);
        float z=texture2D(shadowtex0,uv.xy+offset).r;
        result+=step(uv.z-bias,z);
    }
    float edge = smoothstep(shadowDistance*0.72,shadowDistance*0.97,length(playerPos.xz));
    return mix(result/12.0,1.0,edge);
#endif
}
vec3 handLighting(vec3 pos,vec3 normal){
    float brightness=clamp(max(float(heldBlockLightValue),float(heldBlockLightValue2))/15.0,0.0,1.0);
    float distanceToEye=length(pos);
    float falloff=(1.0-smoothstep(1.0,16.0,distanceToEye))/(1.0+distanceToEye*distanceToEye*0.055);
    float facing=0.35+0.65*max(dot(normal,normalize(-pos+vec3(0.00001))),0.0);
    return vec3(1.12,0.66,0.29)*brightness*falloff*facing*HAND_LIGHT;
}
vec3 illuminate(vec3 albedo,vec3 pos,vec3 normal,vec2 lm) {
    float sky=clamp(lm.y,0.0,1.0);
    float torch=pow(clamp(lm.x,0.0,1.0),3.0);
#ifdef ANTI_NO_SUN
    return albedo * (vec3(0.35) + torch*vec3(1.0,0.65,0.32)+handLighting(pos,normal));
#else
    float daylight=smoothstep(-0.1,0.15,normalize(sunPosition).y);
    // sunPosition is view-space: compare directions in world space instead.
    vec3 sunWorld=mat3(gbufferModelViewInverse)*normalize(sunPosition);
    daylight=smoothstep(-0.08,0.15,sunWorld.y);
    vec3 ambient=mix(vec3(0.085,0.12,0.22),vec3(0.40,0.47,0.58),daylight)*sky;
    ambient+=vec3(0.025,0.027,0.035);
    float ndl=max(dot(normal,normalize(shadowLightPosition)),0.0);
    float shadow=mix(1.0,visibility(pos,normal),SHADOW_STRENGTH);
    vec3 sun=mix(vec3(0.15,0.19,0.30),vec3(0.94,0.79,0.59),daylight);
    float sunset=exp(-abs(sunWorld.y)*6.0)*daylight;
    sun=mix(sun,vec3(1.13,0.60,0.27),sunset*0.65);
    vec3 direct=sun*ndl*shadow*cloudLight*smoothstep(0.25,0.9,sky)*(1.0-rainStrength*0.8);
    return albedo*(ambient+direct+torch*vec3(1.15,0.70,0.30)+handLighting(pos,normal));
#endif
}
