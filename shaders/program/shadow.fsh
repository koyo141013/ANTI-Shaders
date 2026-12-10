uniform sampler2D texture;
varying vec2 uv;
varying vec4 tint;
varying float water;
/* DRAWBUFFERS:0 */
void main(){
    vec4 c=texture2D(texture,uv)*tint;
    if(water>0.5 || c.a<0.1)discard;
    gl_FragData[0]=c;
}
