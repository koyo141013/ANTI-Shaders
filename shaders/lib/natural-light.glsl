// Lift dark and middle values proportionally; keep black and HDR highlights stable.
vec3 naturalBrightness(vec3 linearColor){
    vec3 color=max(linearColor,vec3(0.0));
    float luminance=dot(color,vec3(0.2126,0.7152,0.0722));
    float gain=1.0+NATURAL_BRIGHTNESS*exp(-luminance*2.4);
    return color*gain;
}
