#include "/lib/settings.glsl"
#include "/lib/wind.glsl"
#include "/lib/ocean.glsl"
#include "/lib/atmosphere.glsl"
#include "/lib/cloud-shadow.glsl"
varying float cloudLight;
uniform vec3 sunPosition;
uniform float rainStrength;
varying vec2 uv;
varying vec2 lm;
varying vec4 tint;
varying vec3 viewPos;
varying vec3 viewNormal;
#ifdef TERRAIN_PASS
varying float terrainId;
#endif
#if defined(WATER_PASS) || defined(TERRAIN_PASS)
attribute vec4 mc_Entity;
#endif
#ifdef WATER_PASS
varying float water;
#endif
uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferModelView;
uniform vec3 cameraPosition;
uniform float frameTimeCounter;
void main(){
    vec4 p=gl_ModelViewMatrix*gl_Vertex;
#ifdef TERRAIN_PASS
    terrainId=mc_Entity.x;
    vec3 world=(gbufferModelViewInverse*p).xyz+cameraPosition;
    p.xyz+=mat3(gbufferModelView)*plantWind(world,mc_Entity.x,frameTimeCounter);
#endif
#ifdef WATER_PASS
    if(abs(mc_Entity.x-10000.0)<0.5){
        vec3 waterWorld=(gbufferModelViewInverse*p).xyz+cameraPosition;
        vec3 normalWorld=normalize(mat3(gbufferModelViewInverse)*(gl_NormalMatrix*gl_Normal));
        float top=max(step(0.5,normalWorld.y),step(0.50,fract(waterWorld.y+0.01)));
        p.xyz+=mat3(gbufferModelView)*vec3(0.0,oceanWaves(waterWorld.xz,frameTimeCounter).x*top,0.0);
    }
#endif
    cloudLight=1.0;
#if !defined(EMISSIVE_PASS) && !defined(UNLIT_PASS)
    vec3 cloudWorld=(gbufferModelViewInverse*p).xyz+cameraPosition;
    vec3 cloudSun=normalize(mat3(gbufferModelViewInverse)*sunPosition);
    cloudLight=cloudShadowAt(cloudWorld,cloudSun,frameTimeCounter,rainStrength);
#endif
    gl_Position=gl_ProjectionMatrix*p;
    uv=(gl_TextureMatrix[0]*gl_MultiTexCoord0).xy;
    lm=(gl_TextureMatrix[1]*gl_MultiTexCoord1).xy;
    tint=gl_Color;
    viewPos=p.xyz;
    viewNormal=normalize(gl_NormalMatrix*gl_Normal);
#ifdef WATER_PASS
    water=abs(mc_Entity.x-10000.0)<0.5?1.0:0.0;
#endif
}
