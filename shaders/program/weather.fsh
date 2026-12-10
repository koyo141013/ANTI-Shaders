#include "/lib/settings.glsl"
uniform sampler2D texture;
uniform int biome_precipitation;
uniform int isEyeInWater;
varying vec2 uv;
varying vec4 tint;
varying float distanceToEye;
/* DRAWBUFFERS:0 */
void main(){
    if(isEyeInWater==1)discard;
    vec4 c=texture2D(texture,uv)*tint;
    float snow=biome_precipitation==2?1.0:0.0;
    c.rgb=pow(max(c.rgb,vec3(0.0)),vec3(2.2))*mix(vec3(0.48,0.65,0.85),vec3(0.95,0.97,1.0),snow);
    c.a*=mix(RAIN_VISIBILITY,SNOW_VISIBILITY,snow)*exp(-distanceToEye*0.012);
    if(c.a<0.005)discard;
    gl_FragData[0]=c;
}
