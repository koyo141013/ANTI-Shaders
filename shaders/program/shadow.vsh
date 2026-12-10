#include "/lib/settings.glsl"
#include "/lib/wind.glsl"
attribute vec4 mc_Entity;
varying vec2 uv;
varying vec4 tint;
varying float water;
uniform mat4 shadowModelViewInverse;
uniform mat4 shadowModelView;
uniform vec3 cameraPosition;
uniform float frameTimeCounter;
void main(){
    vec4 p=gl_ModelViewMatrix*gl_Vertex;
    vec3 world=(shadowModelViewInverse*p).xyz+cameraPosition;
    p.xyz+=mat3(shadowModelView)*plantWind(world,mc_Entity.x,frameTimeCounter);
    gl_Position=gl_ProjectionMatrix*p;
    uv=(gl_TextureMatrix[0]*gl_MultiTexCoord0).xy;
    tint=gl_Color;
    water=abs(mc_Entity.x-10000.0)<0.5?1.0:0.0;
}
