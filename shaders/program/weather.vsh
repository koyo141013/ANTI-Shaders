#include "/lib/settings.glsl"
uniform int biome_precipitation;
uniform float frameTimeCounter;
uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferModelView;
uniform vec3 cameraPosition;
varying vec2 uv;
varying vec4 tint;
varying float distanceToEye;
varying float worldHeight;
void main(){
    vec4 p=gl_ModelViewMatrix*gl_Vertex;
    // Keep the weather quads rigid. Per-vertex lateral displacement bends long strips.
    worldHeight=(gbufferModelViewInverse*p).y+cameraPosition.y;
    gl_Position=gl_ProjectionMatrix*p;
    uv=(gl_TextureMatrix[0]*gl_MultiTexCoord0).xy;tint=gl_Color;distanceToEye=length(p.xyz);
}
