#define PI 3.14159265359
uint hash_pcg(in uint seed)
{
    uint state = seed * 747796405u + 2891336453u;
    uint world = ((state >> ((state >> 28u) + 4u)) ^ state) * 277803737u;
   return (world >> 22u) ^ world; 
}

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


vec2 rand_vec(uint seed)
{
    return vec2(rand01f(seed), rand01f(seed));
}

float cellular_noise(vec2 uv)
{
    vec2 indx = floor(uv);
    vec2 p = fract(uv);

    float min_dist =1000000.;

    for (int i = -1 ; i<2; i++)
    {
        for (int j = -1 ; j<2 ; j++)
        {
            vec2 indx_t = indx + vec2(i,j);
            uint cell = hash(uvec2(indx_t));

            vec2 posCell = rand_vec(cell)+ vec2(i,j);
            float tmp_dist = distance(posCell, p);
            if (tmp_dist < min_dist)
            {
                min_dist = tmp_dist;
            }
        }
    }

    return min_dist;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 uv = (2.0*fragCoord-iResolution.xy)/iResolution.y;
    uv *= 10.0;
    uv += vec2(100);
    float n = cellular_noise(uv);
    fragColor = vec4(n, n,n, 1.0);
}