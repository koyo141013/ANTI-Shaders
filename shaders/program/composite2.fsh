#include "/lib/settings.glsl"
uniform sampler2D colortex0;
uniform sampler2D colortex1;
uniform sampler2D colortex3;
uniform sampler2D colortex5;
uniform sampler2D depthtex0;
uniform mat4 gbufferProjectionInverse;
uniform float viewWidth;
uniform float viewHeight;
varying vec2 texcoord;
/* DRAWBUFFERS:0 */
vec3 viewPosition(vec2 uv,float d){vec4 p=gbufferProjectionInverse*vec4(uv*2.0-1.0,d*2.0-1.0,1.0);return p.xyz/p.w;}
void main(){
    vec3 color=texture2D(colortex0,texcoord).rgb;
    float depth=texture2D(depthtex0,texcoord).r;
    vec3 center=viewPosition(texcoord,depth);
    vec2 px=1.0/vec2(max(viewWidth,1.0),max(viewHeight,1.0));
    vec3 surfaceNormal=cross(dFdx(center),dFdy(center));
    surfaceNormal/=max(length(surfaceNormal),0.00001);
    if(AO_STRENGTH>0.0 && depth<0.999999 && depth>0.56 && texture2D(colortex1,texcoord).a<0.5){
        vec3 normal=surfaceNormal;
        if(dot(normal,-center)<0.0)normal=-normal;
        float ao=0.0;float radius=clamp(40.0/max(-center.z,1.0),2.0,16.0);
        for(int i=0;i<AO_SAMPLES;i++){
            float angle=float(i)*2.39996323;
            float ring=0.35+0.65*sqrt((float(i)+0.5)/float(AO_SAMPLES));
            vec2 sampleUV=clamp(texcoord+vec2(cos(angle),sin(angle))*px*radius*ring,vec2(0.001),vec2(0.999));
            float sampleDepth=texture2D(depthtex0,sampleUV).r;
            vec3 delta=viewPosition(sampleUV,sampleDepth)-center;
            float distanceToSample=length(delta);
            float horizon=max(dot(normal,delta/max(distanceToSample,0.0001))-0.10,0.0);
            float range=1.0-smoothstep(0.2,2.0,distanceToSample);
            ao+=horizon*range*(sampleDepth<0.999999?1.0:0.0);
        }
        color*=1.0-clamp(ao/float(AO_SAMPLES)*2.0,0.0,0.8)*AO_STRENGTH;
    }
    // Depth-aware reconstruction of the half-resolution atmospheric buffer.
    vec4 atmosphere=vec4(0.0);vec3 transmission=vec3(0.0);float weight=0.0;
    for(int x=0;x<2;x++)for(int y=0;y<2;y++){
        vec2 uv=clamp(texcoord+(vec2(float(x),float(y))-0.5)*px*2.0,vec2(0.001),vec2(0.999));
        float d=texture2D(depthtex0,uv).r;
        float w=exp(-abs(viewPosition(uv,d).z-center.z)/max(abs(center.z)*0.05,0.5))+0.0001;
        atmosphere+=texture2D(colortex3,uv)*w;transmission+=texture2D(colortex5,uv).rgb*w;weight+=w;
    }
    atmosphere/=weight;transmission/=weight;
    gl_FragData[0]=vec4(color*transmission+atmosphere.rgb,1.0);
}
