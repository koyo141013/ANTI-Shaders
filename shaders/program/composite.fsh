#include "/lib/settings.glsl"
uniform sampler2D colortex0;
uniform sampler2D colortex1;
uniform sampler2D colortex2;
uniform sampler2D colortex4;
uniform sampler2D depthtex0;
uniform sampler2D depthtex1;
uniform mat4 gbufferProjection;
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelViewInverse;
uniform vec3 skyColor;
uniform vec3 sunPosition;
uniform int isEyeInWater;
uniform int moonPhase;
uniform vec3 cameraPosition;
uniform float frameTimeCounter;
uniform float rainStrength;
uniform float wetness;
#include "/lib/atmosphere.glsl"
#include "/lib/celestial.glsl"
#include "/lib/water-detail.glsl"
varying vec2 texcoord;
const int RGBA16F = 34842;
const int colortex1Format = RGBA16F;
const int colortex4Format = RGBA16F;
const bool colortex1Clear = true;
const bool colortex4Clear = true;
const vec4 colortex1ClearColor = vec4(0.0, 0.0, 0.0, 0.0);
const vec4 colortex4ClearColor = vec4(0.0, 0.0, 0.0, 0.0);
const float wetnessHalflife = 80.0;
const float drynessHalflife = 180.0;
/* DRAWBUFFERS:0 */
vec3 viewAt(vec2 uv,float d){vec4 p=gbufferProjectionInverse*vec4(uv*2.0-1.0,d*2.0-1.0,1.0);return p.xyz/p.w;}
vec3 skyReflection(vec3 ray){
    vec3 w=normalize(mat3(gbufferModelViewInverse)*ray);
    vec3 s=normalize(mat3(gbufferModelViewInverse)*sunPosition);
    vec3 sky=reflectedSky(w,cameraPosition,s,skyColor,frameTimeCounter,rainStrength);
#ifndef ANTI_NO_SUN
    float night=1.0-smoothstep(-0.18,0.02,s.y);
    if(night>0.001)sky+=max(celestialSky(w,s,skyColor,frameTimeCounter,rainStrength,moonPhase)-atmosphereSky(w,s,skyColor,rainStrength),vec3(0.0));
#endif
    return sky;
}
vec3 traceReflection(vec3 p,vec3 n,int steps){
    vec3 ray=reflect(normalize(p),n);
    vec3 reflection=skyReflection(ray);
    float previousDelta=-1.0,previousT=0.18;
    for(int i=0;i<64;i++){
        if(i>=steps)break;
        float f=float(i+1)/float(steps);
        float t=0.18+f*f*72.0;
        vec3 q=p+n*0.12+ray*t;
        vec4 clip=gbufferProjection*vec4(q,1.0);
        if(clip.w<=0.0)break;
        vec2 uv=clip.xy/clip.w*0.5+0.5;
        if(any(lessThan(uv,vec2(0.002))) || any(greaterThan(uv,vec2(0.998))))break;
        float d=texture2D(depthtex1,uv).r;
        float delta=viewAt(uv,d).z-q.z;
        if(d<0.999999 && delta>0.0 && previousDelta<0.0 && i>0){
            float lo=previousT,hi=t;
            for(int j=0;j<5;j++){
                float mid=(lo+hi)*0.5;
                vec3 m=p+n*0.12+ray*mid;
                vec4 mc=gbufferProjection*vec4(m,1.0);
                vec2 mu=mc.xy/mc.w*0.5+0.5;
                float md=texture2D(depthtex1,mu).r;
                if(viewAt(mu,md).z-m.z>0.0)hi=mid;else lo=mid;
            }
            vec3 hit=p+n*0.12+ray*((lo+hi)*0.5);
            vec4 hc=gbufferProjection*vec4(hit,1.0);
            vec2 hu=hc.xy/hc.w*0.5+0.5;
            float hd=texture2D(depthtex1,hu).r;
            float error=abs(viewAt(hu,hd).z-hit.z);
            if(error<0.35+0.015*length(hit)){
                float edge=smoothstep(0.0,0.10,min(min(hu.x,hu.y),min(1.0-hu.x,1.0-hu.y)));
                reflection=mix(reflection,texture2D(colortex2,hu).rgb,edge);
                break;
            }
        }
        previousDelta=delta;previousT=t;
    }
    return reflection;
}
void main(){
    vec3 color=texture2D(colortex0,texcoord).rgb;
    vec4 data=texture2D(colortex1,texcoord);
    vec4 material=texture2D(colortex4,texcoord);
    float surfaceDepth=texture2D(depthtex0,texcoord).r;
    float opaqueDepth=texture2D(depthtex1,texcoord).r;
    vec3 p=viewAt(texcoord,surfaceDepth);
    vec3 world=(gbufferModelViewInverse*vec4(p,1.0)).xyz+cameraPosition;
    vec3 sun=normalize(mat3(gbufferModelViewInverse)*sunPosition);
    float day=smoothstep(-0.08,0.15,sun.y);
#ifndef ANTI_NO_SUN
    if(surfaceDepth>0.999999 && isEyeInWater==0){
        vec3 ray=normalize(mat3(gbufferModelViewInverse)*p);
        color=celestialSky(ray,sun,skyColor,frameTimeCounter,rainStrength,moonPhase);
    }
    // Only terrain writes the upward-facing, sky-exposed wet-surface mask.
    if(WET_REFLECTION>0.0 && wetness>0.01 && material.a>0.01 && data.a<0.5 && surfaceDepth<0.999999 && abs(surfaceDepth-opaqueDepth)<0.0000001 && isEyeInWater==0){
        vec3 n=normalize(material.xyz*2.0-1.0);
        if(dot(n,-p)<0.0)n=-n;
        float patches=smoothstep(0.25,0.72,noise3(vec3(world.x*0.13,0.2,world.z*0.13)));
        float wet=clamp(wetness*material.a,0.0,1.0);
        color*=1.0-wet*0.22;
        float fresnel=0.04+0.96*pow(1.0-max(dot(normalize(-p),n),0.0),5.0);
        float amount=wet*WET_REFLECTION*(0.10+fresnel*0.65)*(0.45+patches*0.55);
        color=mix(color,traceReflection(p,n,WET_REFLECTION_STEPS),amount);
    }
#endif
    if(data.a>0.5 && surfaceDepth<opaqueDepth && isEyeInWater==0){
        vec3 n=normalize(data.xyz*2.0-1.0);
        float thickness=clamp(length(viewAt(texcoord,opaqueDepth)-p),0.0,24.0);
        vec2 refracted=clamp(texcoord+n.xy*0.007*(1.0-exp(-thickness*0.3)),vec2(0.002),vec2(0.998));
        if(texture2D(depthtex1,refracted).r<=surfaceDepth)refracted=texcoord;
        vec3 transmission=exp(-vec3(0.28,0.075,0.035)*thickness*WATER_ABSORPTION);
        vec3 bottom=(gbufferModelViewInverse*vec4(viewAt(refracted,texture2D(depthtex1,refracted).r),1.0)).xyz+cameraPosition;
        vec3 under=texture2D(colortex2,refracted).rgb;
#ifndef ANTI_NO_SUN
        under+=vec3(0.13,0.22,0.20)*waterCaustics(bottom,frameTimeCounter)*exp(-thickness*0.18)*WATER_CAUSTICS*day*(1.0-rainStrength);
#endif
        under=under*transmission+vec3(0.015,0.12,0.15)*(1.0-transmission);
        color=mix(color,under,0.65);
        if(dot(n,-p)<0.0)n=-n;
        float fresnel=0.035+0.965*pow(1.0-max(dot(normalize(-p),n),0.0),5.0);
        color=mix(color,traceReflection(p,n,REFLECTION_STEPS),clamp((0.14+fresnel*0.86)*WATER_REFLECTION,0.0,1.0));
        vec3 normalWorld=normalize(mat3(gbufferModelViewInverse)*n);
        float foam=shorelineFoam(world,thickness,frameTimeCounter)*smoothstep(0.65,0.95,abs(normalWorld.y));
        color=mix(color,mix(vec3(0.06,0.09,0.15),vec3(0.78,0.86,0.83),day),foam);
    }
#ifndef ANTI_NO_SUN
    if(isEyeInWater==1 && surfaceDepth<0.999999 && material.a>0.01){
        color+=vec3(0.12,0.22,0.18)*waterCaustics(world,frameTimeCounter)*WATER_CAUSTICS*day*material.a;
    }
#endif
    gl_FragData[0]=vec4(color,1.0);
}
