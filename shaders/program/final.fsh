#include "/lib/settings.glsl"
#include "/lib/natural-light.glsl"
uniform sampler2D colortex0;
uniform float viewWidth;
uniform float viewHeight;
uniform int isEyeInWater;
uniform float frameTimeCounter;
varying vec2 texcoord;
vec3 bright(vec2 uv){vec3 c=texture2D(colortex0,clamp(uv,vec2(0.001),vec2(0.999))).rgb;return c*smoothstep(0.65,1.1,dot(c,vec3(0.2126,0.7152,0.0722)));}
void main(){
    vec2 uv=texcoord;
    vec2 px=1.0/vec2(max(viewWidth,1.0),max(viewHeight,1.0));
    if(isEyeInWater==1){
        vec2 sway=vec2(sin(texcoord.y*21.0+frameTimeCounter*1.15),cos(texcoord.x*19.0-frameTimeCounter*1.35));
        uv=clamp(texcoord+sway*px*3.0*UNDERWATER_DISTORTION,px,vec2(1.0)-px);
    }
    vec3 c=texture2D(colortex0,uv).rgb;
    vec3 glow=vec3(0.0);
    for(int i=0;i<8;i++){
        float a=float(i)*0.785398163;vec2 d=vec2(cos(a),sin(a));
        glow+=bright(uv+d*px*4.0)*0.8+bright(uv+d*px*14.0)*0.8+bright(uv+d*px*32.0)*0.4;
    }
    vec3 localBlur=(texture2D(colortex0,clamp(uv+vec2(px.x,0.0),px,vec2(1.0)-px)).rgb+texture2D(colortex0,clamp(uv-vec2(px.x,0.0),px,vec2(1.0)-px)).rgb+texture2D(colortex0,clamp(uv+vec2(0.0,px.y),px,vec2(1.0)-px)).rgb+texture2D(colortex0,clamp(uv-vec2(0.0,px.y),px,vec2(1.0)-px)).rgb)*0.25;
    c=max(c+clamp(c-localBlur,vec3(-0.06),vec3(0.06))*IMAGE_SHARPNESS,vec3(0.0));
    c+=glow*(BLOOM_STRENGTH/16.0);
    float luminance=dot(c,vec3(0.2126,0.7152,0.0722));
    c=max(mix(vec3(luminance),c,COLOR_SATURATION),vec3(0.0));
    c*=EXPOSURE;
    c=naturalBrightness(c);
    // Filmic highlight rolloff in linear light, followed by display encoding.
    c=clamp((c*(2.51*c+0.03))/(c*(2.43*c+0.59)+0.14),0.0,1.0);
    c=pow(c,vec3(1.0/2.2));
    gl_FragColor=vec4(c,1.0);
}
