#include "/lib/settings.glsl"
uniform int biome_precipitation;
uniform float frameTimeCounter;
uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferModelView;
varying vec2 uv;
varying vec4 tint;
varying float distanceToEye;
void main(){
    vec4 p=gl_ModelViewMatrix*gl_Vertex;
    if(biome_precipitation==2){
        vec3 world=(gbufferModelViewInverse*p).xyz;
        vec3 drift=vec3(sin(world.y*0.35+frameTimeCounter*0.8),0.0,cos(world.y*0.27+frameTimeCounter*0.65))*0.14*SNOW_DRIFT;
        p.xyz+=mat3(gbufferModelView)*drift;
    }
    gl_Position=gl_ProjectionMatrix*p;
    uv=(gl_TextureMatrix[0]*gl_MultiTexCoord0).xy;tint=gl_Color;distanceToEye=length(p.xyz);
}
