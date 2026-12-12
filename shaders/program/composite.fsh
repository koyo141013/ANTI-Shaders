#include "/lib/settings.glsl"
uniform sampler2D colortex0;
uniform sampler2D colortex1;
uniform sampler2D colortex2;
uniform sampler2D colortex4;
uniform sampler2D depthtex0;
uniform sampler2D depthtex1;
uniform sampler2D shadowtex0;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;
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
uniform float temperature;
uniform int biome_precipitation;
uniform ivec2 eyeBrightnessSmooth;
#include "/lib/atmosphere.glsl"
#include "/lib/celestial.glsl"
#include "/lib/water-detail.glsl"
#include "/lib/ocean.glsl"
#include "/lib/weather.glsl"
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
vec3 worldDirectionToView(vec3 direction){return vec3(dot(gbufferModelViewInverse[0].xyz,direction),dot(gbufferModelViewInverse[1].xyz,direction),dot(gbufferModelViewInverse[2].xyz,direction));}
float causticVisibility(vec3 world){
    vec4 clip=shadowProjection*shadowModelView*vec4(world-cameraPosition+vec3(0.0,0.035,0.0),1.0);
    vec3 uv=clip.xyz/clip.w*0.5+0.5;
    // Outside shadow coverage, suppress the accent instead of lighting caves.
    if(any(lessThan(uv,vec3(0.002))) || any(greaterThan(uv,vec3(0.998))))return 0.0;
    return step(uv.z-0.0004,texture2D(shadowtex0,uv.xy).r);
}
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
vec3 traceSceneRay(vec3 p,vec3 n,vec3 ray,int steps,vec3 fallback){
    vec3 reflection=fallback;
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
vec3 traceReflection(vec3 p,vec3 n,int steps){
    vec3 ray=reflect(normalize(p),n);
    vec3 sun=normalize(mat3(gbufferModelViewInverse)*sunPosition);
    float day=smoothstep(-0.08,0.15,sun.y);
    vec3 fallback=isEyeInWater==1?waterAmbient(day,float(eyeBrightnessSmooth.y)/240.0):skyReflection(ray);
    return traceSceneRay(p,n,ray,steps,fallback);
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
        int rainType=temperature<0.15?0:biome_precipitation;
        float puddle=puddleCoverage(world,wet,rainType);
        vec2 rings=vec2(0.0);
        float liquid=liquidRainMask(rainStrength,biome_precipitation,temperature,material.a);
        if(liquid*puddle>0.001)rings=rainRipple(world,frameTimeCounter)*liquid*puddle;
        n=normalize(n+worldDirectionToView(vec3(rings.x,0.0,rings.y)));
        float amount=wet*WET_REFLECTION*(0.10+fresnel*0.65)*(0.45+patches*0.55);
        amount=max(amount,puddle*(0.20+fresnel*0.70));
        color=mix(color,traceReflection(p,n,WET_REFLECTION_STEPS),amount);
    }
#endif
    if(data.a>0.5 && surfaceDepth<opaqueDepth && (isEyeInWater==0 || isEyeInWater==1)){
        vec3 n=normalize(data.xyz*2.0-1.0);
        if(dot(n,-p)<0.0)n=-n;
        vec3 incident=normalize(p);
        float skyExposure=clamp(data.a-1.0,0.0,1.0);
        float liquid=liquidRainMask(rainStrength,biome_precipitation,temperature,skyExposure);
#ifndef ANTI_NO_SUN
        if(isEyeInWater==0 && liquid>0.001){
            vec3 normalWorld=normalize(mat3(gbufferModelViewInverse)*n);
            vec2 rings=rainRipple(world,frameTimeCounter)*liquid*smoothstep(0.70,0.95,normalWorld.y);
            n=normalize(n+worldDirectionToView(vec3(rings.x,0.0,rings.y)));
        }
#endif
        float eta=isEyeInWater==1?1.333333:0.750000;
        float fresnel=dielectricFresnel(max(dot(-incident,n),0.0),eta);
        vec3 transmittedRay=refract(incident,n,eta);
        vec3 reflected=traceReflection(p,n,REFLECTION_STEPS);
        if(isEyeInWater==1){
            // Below the critical angle, refraction reveals the world above the water.
            // Beyond it, refract() returns zero and the interface is totally reflective.
            vec3 outside=vec3(0.0);
            if(fresnel<0.999 && dot(transmittedRay,transmittedRay)>0.001){
                outside=traceSceneRay(p,-n,transmittedRay,WATER_REFRACTION_STEPS,skyReflection(transmittedRay));
            }
            color=mix(outside,reflected,fresnel);
        }else{
            float thickness=clamp(length(viewAt(texcoord,opaqueDepth)-p),0.0,96.0);
            vec2 refracted=clamp(texcoord+n.xy*0.008*(1.0-exp(-thickness*0.3)),vec2(0.002),vec2(0.998));
            if(texture2D(depthtex1,refracted).r<=surfaceDepth)refracted=texcoord;
            vec3 bottom=(gbufferModelViewInverse*vec4(viewAt(refracted,texture2D(depthtex1,refracted).r),1.0)).xyz+cameraPosition;
            vec3 under=traceSceneRay(p,-n,transmittedRay,WATER_REFRACTION_STEPS,texture2D(colortex2,refracted).rgb);
#ifndef ANTI_NO_SUN
            if(opaqueDepth<0.999999 && WATER_CAUSTICS>0.0){
                under+=causticLight(bottom,sun,frameTimeCounter,causticVisibility(bottom)*skyExposure,rainStrength)*exp(-thickness*0.14);
            }
#endif
            vec3 transmission=waterTransmission(thickness);
            under=under*transmission+waterAmbient(day,skyExposure)*(1.0-transmission);
            color=mix(under,reflected,clamp(fresnel*WATER_REFLECTION,0.0,1.0));
            vec3 normalWorld=normalize(mat3(gbufferModelViewInverse)*n);
            vec3 opaqueWorld=(gbufferModelViewInverse*vec4(viewAt(texcoord,opaqueDepth),1.0)).xyz+cameraPosition;
            // Vertical water depth keeps the foam width steadier at grazing angles.
            float shoreDepth=opaqueDepth<0.999999?abs(world.y-opaqueWorld.y):96.0;
            float foam=shorelineFoam(world,shoreDepth,frameTimeCounter)*smoothstep(0.65,0.95,abs(normalWorld.y));
            if(WATER_WHITE_CAPS>0.0)foam=max(foam,crestFoam(oceanWaves(world.xz,frameTimeCounter),world,frameTimeCounter)*smoothstep(0.65,0.95,abs(normalWorld.y)));
            color=mix(color,mix(vec3(0.03,0.05,0.10),vec3(0.80,0.90,0.87),day),foam);
#ifndef ANTI_NO_SUN
            vec3 light=normalize(sunPosition);
            float exponent=mix(1000.0,96.0,WATER_ROUGHNESS);
            float glitter=pow(max(dot(reflect(-light,n),normalize(-p)),0.0),exponent);
            color+=vec3(1.6,1.25,0.75)*glitter*day*skyExposure*(1.0-rainStrength*0.9)*WATER_REFLECTION;
#endif
        }
    }
#ifndef ANTI_NO_SUN
    if(isEyeInWater==0 && surfaceDepth<0.999999 && RAIN_SPLASH_STRENGTH>0.0){
        float skyExposure=material.a;
        float upward=1.0;
        if(data.a>0.5){
            skyExposure=clamp(data.a-1.0,0.0,1.0);
            upward=smoothstep(0.70,0.95,(mat3(gbufferModelViewInverse)*normalize(data.xyz*2.0-1.0)).y);
        }else if(abs(surfaceDepth-opaqueDepth)>0.0000001)skyExposure=0.0;
        float liquid=liquidRainMask(rainStrength,biome_precipitation,temperature,skyExposure)*upward;
        if(liquid>0.001){
            vec3 toEye=normalize(-(mat3(gbufferModelViewInverse)*p));
            float splash=rainSplash(world,toEye,length(p),frameTimeCounter)*liquid;
            color+=mix(vec3(0.08,0.12,0.19),vec3(0.58,0.68,0.78),day)*splash;
        }
    }
    if(isEyeInWater==1 && surfaceDepth<0.999999 && material.a>0.01){
        color+=causticLight(world,sun,frameTimeCounter,causticVisibility(world)*material.a,rainStrength);
    }
#endif
    gl_FragData[0]=vec4(color,1.0);
}
