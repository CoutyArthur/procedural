void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 uv = (2.0*fragCoord-iResolution.xy)/iResolution.y;

    float offset = 0.5;
    uv *= 10.0;
    uv.x = uv.x+floor(uv.y)*offset;

    uv = fract(uv);
    
    
    uv = uv *2.0 -1.0;

    float center = 0.0;
    float radius = 0.5+0.5*sin(iTime);
    float n =1.0;
    if (length(uv)<radius)
    {
        n = 0.0;
    }
    
    

    // vec2 indx = floor(uv);
    // n = mod(indx.x + indx.y, 2.0);
    fragColor = vec4(n,n,n,1.0);
    // Output to screen
    fragColor = fragColor;
}

