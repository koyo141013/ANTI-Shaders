#include "/lib/settings.glsl"
uniform sampler2D colortex0;
uniform sampler2D colortex1;
uniform sampler2D colortex2;
uniform sampler2D depthtex0;
uniform sampler2D depthtex1;
uniform mat4 gbufferProjection;
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelViewInverse;
uniform vec3 skyColor;
uniform vec3 sunPosition;
uniform int isEyeInWater;
uniform vec3 cameraPosition;
uniform float frameTimeCounter;
uniform float rainStrength;
#include "/lib/atmosphere.glsl"
varying vec2 texcoord;
const int RGBA16F = 34842;
const int colortex1Format = RGBA16F;
const bool colortex1Clear = true;
const vec4 colortex1ClearColor = vec4(0.0, 0.0, 0.0, 0.0);
/* DRAWBUFFERS:0 */
vec3 viewAt(vec2 uv,float d){vec4 p=gbufferProjectionInverse*vec4(uv*2.0-1.0,d*2.0-1.0,1.0);return p.xyz/p.w;}
vec3 skyReflection(vec3 ray){
    vec3 w=normalize(mat3(gbufferModelViewInverse)*ray);
    vec3 s=normalize(mat3(gbufferModelViewInverse)*sunPosition);
    return reflectedSky(w,cameraPosition,s,skyColor,frameTimeCounter,rainStrength);
}
void main(){
    vec3 color=texture2D(colortex0,texcoord).rgb;
    vec4 data=texture2D(colortex1,texcoord);
    float surfaceDepth=texture2D(depthtex0,texcoord).r;
    float opaqueDepth=texture2D(depthtex1,texcoord).r;
    if(data.a>0.5 && surfaceDepth<opaqueDepth && isEyeInWater==0){
        vec3 p=viewAt(texcoord,surfaceDepth);
        vec3 n=normalize(data.xyz*2.0-1.0);
        float thickness=clamp(length(viewAt(texcoord,opaqueDepth)-p),0.0,24.0);
        vec2 refracted=clamp(texcoord+n.xy*0.007*(1.0-exp(-thickness*0.3)),vec2(0.002),vec2(0.998));
        if(texture2D(depthtex1,refracted).r<=surfaceDepth)refracted=texcoord;
        vec3 transmission=exp(-vec3(0.28,0.075,0.035)*thickness*WATER_ABSORPTION);
        vec3 under=texture2D(colortex2,refracted).rgb*transmission+vec3(0.015,0.12,0.15)*(1.0-transmission);
        color=mix(color,under,0.65);
        if(dot(n,-p)<0.0)n=-n;
        vec3 ray=reflect(normalize(p),n);
        vec3 reflection=skyReflection(ray);
        float previousDelta=-1.0;
        float previousT=0.18;
        for(int i=0;i<REFLECTION_STEPS;i++){
            float f=float(i+1)/float(REFLECTION_STEPS);
            float t=0.18+f*f*72.0;
            vec3 q=p+n*0.12+ray*t;
            vec4 clip=gbufferProjection*vec4(q,1.0);
            if(clip.w<=0.0)break;
            vec2 uv=clip.xy/clip.w*0.5+0.5;
            if(any(lessThan(uv,vec2(0.002))) || any(greaterThan(uv,vec2(0.998))))break;
            float d=texture2D(depthtex1,uv).r;
            vec3 scene=viewAt(uv,d);
            float delta=scene.z-q.z;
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
        float fresnel=0.035+0.965*pow(1.0-max(dot(normalize(-p),n),0.0),5.0);
        color=mix(color,reflection,clamp((0.14+fresnel*0.86)*WATER_REFLECTION,0.0,1.0));
    }
    gl_FragData[0]=vec4(color,1.0);
}
