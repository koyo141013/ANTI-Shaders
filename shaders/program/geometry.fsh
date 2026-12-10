#include "/lib/settings.glsl"
#include "/lib/lighting.glsl"
uniform sampler2D texture;
uniform sampler2D lightmap;
uniform vec4 entityColor;
uniform float alphaTestRef;
uniform float frameTimeCounter;
uniform vec3 cameraPosition;
uniform mat4 gbufferModelView;
varying vec2 uv;
varying vec2 lm;
varying vec4 tint;
varying vec3 viewPos;
varying vec3 viewNormal;
#ifdef TERRAIN_PASS
varying float terrainId;
#endif
#ifdef WATER_PASS
varying float water;
/* DRAWBUFFERS:01 */
#elif defined(MATERIAL_PASS)
/* DRAWBUFFERS:04 */
#else
/* DRAWBUFFERS:0 */
#endif
void main(){
#ifdef BASIC_PASS
    vec4 base=tint;
#else
    vec4 base=texture2D(texture,uv)*tint;
#endif
    if(base.a<max(alphaTestRef,0.001))discard;
    base.rgb=pow(max(base.rgb,vec3(0.0)),vec3(2.2));
    vec3 n=normalize(viewNormal);
#ifdef EMISSIVE_PASS
    vec3 color=base.rgb;
#elif defined(UNLIT_PASS)
    vec3 color=base.rgb*texture2D(lightmap,lm).rgb;
#else
    vec3 color=illuminate(base.rgb,viewPos,n,lm);
    color=mix(color,entityColor.rgb,entityColor.a);
#endif
#ifdef WATER_PASS
    vec4 data=vec4(0.0);
    if(water>0.5){
        vec3 world=(gbufferModelViewInverse*vec4(viewPos,1.0)).xyz+cameraPosition;
        vec3 wn=normalize(mat3(gbufferModelViewInverse)*n);
        if(abs(wn.y)>0.5){
            float t=frameTimeCounter;
            vec2 slope=vec2(cos(dot(world.xz,vec2(0.85,0.48))+t*1.25)*0.048 + cos(dot(world.xz,vec2(-1.3,1.1))-t*1.7)*-0.027,
                            cos(dot(world.xz,vec2(0.85,0.48))+t*1.25)*0.027 + cos(dot(world.xz,vec2(-1.3,1.1))-t*1.7)*0.023);
            wn=normalize(wn+vec3(-slope.x,0.0,-slope.y)*WATER_WAVES);
        }
        n=normalize(mat3(gbufferModelView)*wn);
        // A solid tint is deliberately used instead of vanilla water's opaque blue.
        color=illuminate(vec3(0.045,0.26,0.30),viewPos,n,lm);
        base.a=0.56;
        data=vec4(n*0.5+0.5,1.0);
    }
    gl_FragData[1]=data;
#endif
    #ifdef MATERIAL_PASS
    vec4 material=vec4(0.0);
#ifdef TERRAIN_PASS
    vec3 worldNormal=normalize(mat3(gbufferModelViewInverse)*n);
    float plant=(abs(terrainId-10001.0)<0.5 || abs(terrainId-10002.0)<0.5)?1.0:0.0;
    float exposed=smoothstep(0.86,0.96,lm.y)*smoothstep(0.80,0.96,worldNormal.y)*(1.0-plant);
    material=vec4(n*0.5+0.5,exposed);
#endif
    gl_FragData[1]=material;
#endif
    gl_FragData[0]=vec4(color,base.a);
}
