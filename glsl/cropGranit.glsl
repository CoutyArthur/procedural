uint pcg_hash(in uint seed)
{
    uint state = seed * 747796405u + 2891336453u;
    uint word = ((state >> ((state >> 28u) + 4u)) ^ state) * 277803737u;
    return (word >> 22u) ^ word;
}

uint pcg_rand(inout uint prng_state)
{
    uint state = prng_state;
    prng_state = prng_state * 747796405u + 2891336453u;
    uint word = ((state >> ((state >> 28u) + 4u)) ^ state) * 277803737u;
    return (word >> 22u) ^ word;
}

float pcg_rand01f(inout uint prng_state)
{
    uint r = pcg_rand(prng_state);
    return float(r) * (1.0 / 4294967296.0);
}

uint hash(in uint  x) { return pcg_hash(x); }
uint hash(in uvec2 x) { return hash(x.x + hash(x.y)); }
uint hash(in uvec3 x) { return hash(x.x + hash(x.y + hash(x.z))); }
uint hash(in uvec4 x) { return hash(x.x + hash(x.y + hash(x.z + hash(x.w)))); }






void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    
    // Normalized pixel coordinates (from 0 to 1)
    vec2 uv = (2.0*fragCoord-iResolution.xy)/iResolution.y;
    uv *= 1.0;
    uv += 100.0;

    vec2 coordUv = fract(uv);
    vec2 indxUv = floor(uv);
    vec3 a;
    float distMax = distance(coordUv, vec2(coordUv.x+1.0, coordUv.y+1.0));
    float sum = 0.0;
    for(float x=0.0; x<2.0; x++)
    {
        for(float y=0.0; y<2.0; y++)
        {
            indxUv.x += x;
            indxUv.y += y;
            uint seed = hash(uvec2(indxUv));
            float newX = pcg_rand01f(seed);
            newX += coordUv.x;
            float newY = pcg_rand01f(seed);
            newY += coordUv.y;
            vec2 newXY = vec2(newX, newY);
            float dist = distance(uv, indxUv);
            dist  = pow(dist,15.0);
            dist = 1.0 / dist; 
            a += texture(iChannel0, newXY).rgb * dist;
            sum += dist;
        }
    }
    a /= sum;
    // Evaluate procedural noise
    //float noise = 0.5 +0.5*spot_noise(uv);
    fragColor = vec4(a,1);

}