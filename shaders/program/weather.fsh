#include "/lib/settings.glsl"
uniform sampler2D texture;
uniform int biome_precipitation;
uniform int isEyeInWater;
uniform float temperature;
uniform float frameTimeCounter;
varying vec2 uv;
varying vec4 tint;
varying float distanceToEye;
varying float worldHeight;
/* DRAWBUFFERS:0 */
void main(){
    if(isEyeInWater==1)discard;
    vec4 c=texture2D(texture,uv)*tint;
    float snow=(biome_precipitation==2 || (biome_precipitation==1 && temperature<0.15))?1.0:0.0;
    if(snow>0.5){
        // Animate flakes in texture space without stretching the weather geometry.
        vec2 p=vec2(uv.x*3.0,(worldHeight+frameTimeCounter*0.65)*1.5);
        p.x+=sin(p.y*1.6+frameTimeCounter*0.45)*0.12*SNOW_DRIFT;
        vec2 cell=floor(p),q=fract(p)-0.5;
        float seed=fract(sin(dot(cell,vec2(127.1,311.7)))*43758.5453);
        q-=vec2(seed-0.5,fract(seed*17.3)-0.5)*0.35;
        q.y*=2.0;
        float flake=1.0-smoothstep(0.055,0.16,length(q));
        c.rgb=max(pow(max(tint.rgb,vec3(0.0)),vec3(2.2)),vec3(0.12,0.14,0.18));
        c.a=flake*tint.a;
    }
    if(snow<0.5)c.rgb=pow(max(c.rgb,vec3(0.0)),vec3(2.2))*vec3(0.48,0.65,0.85);
    c.a*=mix(RAIN_VISIBILITY,SNOW_VISIBILITY,snow)*exp(-distanceToEye*0.012);
    if(c.a<0.005)discard;
    gl_FragData[0]=c;
}
