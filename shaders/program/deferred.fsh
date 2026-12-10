uniform sampler2D colortex0;
varying vec2 texcoord;
/* DRAWBUFFERS:2 */
void main(){gl_FragData[0]=texture2D(colortex0,texcoord);}
