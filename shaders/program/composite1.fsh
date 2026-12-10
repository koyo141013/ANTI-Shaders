#include "/lib/settings.glsl"
uniform sampler2D depthtex0;
uniform sampler2D shadowtex0;
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelViewInverse;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;
uniform vec3 cameraPosition;
uniform vec3 sunPosition;
uniform vec3 skyColor;
uniform float rainStrength;
uniform float frameTimeCounter;
uniform int isEyeInWater;
varying vec2 texcoord;
#include "/lib/atmosphere.glsl"
#include "/lib/water-detail.glsl"
#include "/lib/ocean.glsl"
uniform ivec2 eyeBrightnessSmooth;
const int RGBA16F = 34842;
const int colortex0Format = RGBA16F;
const int colortex2Format = RGBA16F;
const int colortex3Format = RGBA16F;
const int colortex5Format = RGBA16F;
/* DRAWBUFFERS:35 */
vec3 viewPosition(vec2 uv,float d){vec4 p=gbufferProjectionInverse*vec4(uv*2.0-1.0,d*2.0-1.0,1.0);return p.xyz/p.w;}
float shadowFog(vec3 pos){
    vec4 s=shadowProjection*shadowModelView*vec4(pos,1.0);vec3 uv=s.xyz/s.w*0.5+0.5;
    if(any(lessThan(uv,vec3(0.002)))||any(greaterThan(uv,vec3(0.998))))return 0.6;
    return step(uv.z-0.0003,texture2D(shadowtex0,uv.xy).r);
}
#include "/lib/underwater-volume.glsl"
void main(){
    if(isEyeInWater==1){
        float d=texture2D(depthtex0,texcoord).r;
        vec3 view=viewPosition(texcoord,d);
        vec3 ray=normalize(mat3(gbufferModelViewInverse)*view);
        vec3 sun=normalize(mat3(gbufferModelViewInverse)*sunPosition);
        vec3 scatter,transmission;
        integrateWater(ray,d>0.999999?96.0:length(view),sun,clamp(float(eyeBrightnessSmooth.y)/240.0,0.0,1.0),frameTimeCounter,scatter,transmission);
        gl_FragData[0]=vec4(scatter,dot(transmission,vec3(0.333333)));
        gl_FragData[1]=vec4(transmission,1.0);
        return;
    }
#ifdef ANTI_NO_SUN
    gl_FragData[0]=vec4(0.0,0.0,0.0,1.0);
    gl_FragData[1]=vec4(1.0,1.0,1.0,1.0);
#else
    float depth=texture2D(depthtex0,texcoord).r;
    vec3 view=viewPosition(texcoord,depth);
    float distanceToSurface=depth>0.999999?4000.0:length(view);
    vec3 ray=normalize(mat3(gbufferModelViewInverse)*view);
    vec3 sun=normalize(mat3(gbufferModelViewInverse)*sunPosition);
    float day=smoothstep(-0.08,0.15,sun.y);
    vec3 fogColor=atmosphereSky(ray,sun,skyColor,rainStrength)*0.65;
    float density=mix(0.00065,0.0028,rainStrength);
    if(isEyeInWater==1)density=0.065;
    float trans=exp(-min(distanceToSurface,1400.0)*density);
    vec3 scatter=fogColor*(1.0-trans);
    if(isEyeInWater==1)scatter=vec3(0.015,0.14,0.18)*(1.0-trans);
    if(depth>0.999999 && isEyeInWater==0){trans=1.0;scatter=vec3(0.0);}
    // March inside the cloud layer, clipping against actual world geometry.
    if(abs(ray.y)>0.004 && isEyeInWater==0){
        float a=(CLOUD_HEIGHT-cameraPosition.y)/ray.y;
        float b=(CLOUD_HEIGHT+CLOUD_THICKNESS-cameraPosition.y)/ray.y;
        float start=max(min(a,b),0.0),end=min(max(a,b),min(distanceToSurface,4000.0));
        if(end>start){
            float stepLength=(end-start)/float(CLOUD_STEPS);
            float cloudTrans=1.0;vec3 cloudLight=vec3(0.0);
            for(int i=0;i<CLOUD_STEPS;i++){
                float t=start+(float(i)+0.5)*stepLength;
                vec3 p=cameraPosition+ray*t;
                float d=cloudDensity(p,frameTimeCounter,rainStrength);
                if(d>0.002){
                    float sunD=cloudDensity(p+sun*18.0,frameTimeCounter,rainStrength)+cloudDensity(p+sun*42.0,frameTimeCounter,rainStrength);
                    float sunVisibility=exp(-sunD*2.6);
                    vec3 ambient=mix(vec3(0.035,0.045,0.085),vec3(0.26,0.34,0.49),day);
                    vec3 direct=mix(vec3(0.025,0.04,0.08),vec3(1.18,1.02,0.80),day)*sunVisibility;
                    float silver=pow(max(dot(ray,sun),0.0),12.0)*sunVisibility*day;
                    float opacity=1.0-exp(-d*stepLength*0.075);
                    cloudLight+=(ambient+direct+silver*vec3(0.55,0.43,0.27))*opacity*cloudTrans;
                    cloudTrans*=1.0-opacity;
                    if(cloudTrans<0.02)break;
                }
            }
            scatter=scatter*cloudTrans+cloudLight*trans;
            trans*=cloudTrans;
        }
    }
    if(VOLUMETRIC_STRENGTH>0.0 && isEyeInWater==0){
        float lengthToMarch=min(distanceToSurface,96.0),visibility=0.0;
        for(int i=0;i<VOLUMETRIC_STEPS;i++){
            vec3 p=ray*lengthToMarch*(float(i)+0.5)/float(VOLUMETRIC_STEPS);
            visibility+=shadowFog(p);
        }
        float forward=pow(max(dot(ray,sun),0.0),10.0);
        scatter+=vec3(1.0,0.79,0.48)*visibility/float(VOLUMETRIC_STEPS)*forward*(1.0-exp(-lengthToMarch*0.015))*VOLUMETRIC_STRENGTH*day*(1.0-rainStrength*0.7);
    }
    gl_FragData[0]=vec4(scatter,trans);
    gl_FragData[1]=vec4(vec3(trans),1.0);
#endif
}
