

uint hash_pcg(in uint seed)
{
    uint state = seed * 747796405u + 2891336453u;
    uint world = ((state >> ((state >> 28u) + 4u)) ^ state) * 277803737u;
   return (world >> 22u) ^ world; 
}

// uint hash(in uvec2 p)
// {
//     return hash_pcg(p.x + hash_pcg(p.y));
// }

uint hash(in uint  x) { return hash_pcg(x); }
uint hash(in uvec2 x) { return hash(x.x + hash(x.y)); }
uint hash(in uvec3 x) { return hash(x.x + hash(x.y + hash(x.z))); }
uint hash(in uvec4 x) { return hash(x.x + hash(x.y + hash(x.z + hash(x.w)))); }

float lerp(in float a, in float b, in float x)
{
    return mix(a,b,x);
}

uint rand_lcg(inout uint seed)
{
    seed = ((1664525u) * seed + 1013904223u);
    return seed;
}

uint rand_pcg(inout uint prng_state)
{
    uint state = prng_state;
    prng_state = prng_state * 747796405u + 2891336453u;
    uint word = ((state >> ((state >> 28u) + 4u)) ^ state) * 277803737u;
    return (word >> 22u) ^ word;
}

float rand01f(inout uint prng_state)
{
    uint r = rand_pcg(prng_state);
return float(r) * (1.0 / 4294967296.0);
}



void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
vec2 uv = (2.0*fragCoord-iResolution.xy)/iResolution.y;
uv *= 10.0;
uv += vec2(1000);
//uint seed = uint(iTime * float(iFrame) );
//uint seed = uint(iTime * (float(iFrame)*0.1) + (uv.x*uv.y));
uint seed = hash(uvec2(uv));
float n = rand01f(seed);
/* your work */
// Output to screen
fragColor = vec4(n, n,n, 1.0);
}