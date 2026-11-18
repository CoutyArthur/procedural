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



float kernel(in vec2 p, inout uint seed)
{
    return exp(-3.141519*dot(p,p)) * cos(6.28*dot(p,vec2(1.0 + pcg_rand01f(seed),0.0)) + iTime*10.0);

}



float spot_noise(in vec2 uv)
{
    vec2 p = fract(uv);
    vec2 c = floor(uv);
    float sum = 0.0;
    for(int i=-1; i<=1; i++){
        for(int j=-1; j<= 1; j++){

            vec2 offset = vec2(i,j);
            uint seed = hash(uvec2(c + offset));

            float px = pcg_rand01f(seed);
            float py = pcg_rand01f(seed);
            float k = pcg_rand01f(seed)*2.0 - 1.0;

            sum += k* kernel(p - offset - vec2(px,py), seed);
        }
    }


    return sum;
}


void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    // Normalized pixel coordinates (from 0 to 1)
    vec2 uv = (2.0*fragCoord-iResolution.xy)/iResolution.y;
    uv *= 15.0;
    uv += vec2(100);
    
    // Evaluate procedural noise
    float noise = 0.5 +0.5*spot_noise(uv);
    fragColor = vec4(vec3(noise),1.0);

}