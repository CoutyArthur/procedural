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

float cubic(in float x )
{
    return (3.-2.*x)*x*x;
}


float quintic(in float x )
{
    return ((6.*x-15.)*x + 10.)*x*x*x;
}

float lattice_value_noise(in vec2 vec)
{
    vec2 indx = floor(vec);
    vec2 p = fract(vec);

    uint cell = hash(uvec2(indx + vec2(0,0)));
    uint cellx = hash(uvec2(indx + vec2(1,0)));
    uint celly = hash(uvec2(indx+ vec2(0,1)));
    uint cellxy = hash(uvec2(indx+ vec2(1,1)));

    float valCell = rand01f(cell)*2.0-1.0;
    float valCellx = rand01f(cellx)*2.0-1.0;
    float valCelly = rand01f(celly)*2.0-1.0;
    float valCellxy = rand01f(cellxy)*2.0-1.0;

    float v1 = lerp(valCell, valCellx, p.x);
    float v2 = lerp(valCelly, valCellxy, p.x);

    return lerp(v1,v2, p.y) ;
}

float lattice_gradient_noise(in vec2 vec)
{
    vec2 indx = floor(vec);
    vec2 p = fract(vec);

    uint cell = hash(uvec2(indx + vec2(0,0)));
    uint cellx = hash(uvec2(indx + vec2(1,0)));
    uint celly = hash(uvec2(indx+ vec2(0,1)));
    uint cellxy = hash(uvec2(indx+ vec2(1,1)));

    float valCell = rand01f(cell)*2.0*PI;
    float valCellx = rand01f(cellx)*2.0*PI;
    float valCelly = rand01f(celly)*2.0*PI;
    float valCellxy = rand01f(cellxy)*2.0*PI;

    vec2 vecCell = vec2(cos(valCell), sin(valCell));
    vec2 vecCellx = vec2(cos(valCellx), sin(valCellx));
    vec2 vecCelly = vec2(cos(valCelly), sin(valCelly));
    vec2 vecCellxy = vec2(cos(valCellxy), sin(valCellxy));

    
    float v1 = dot(vecCell, p);
    float v2 = dot(vecCellx, p-vec2(1,0));
    float v3 = dot(vecCelly, p-vec2(0,1));
    float v4 = dot(vecCellxy, p-vec2(1,1));

    v1 = lerp(v1, v2, quintic(p.x));
    v2 = lerp(v3, v4, quintic(p.x));


    return lerp(v1,v2, quintic(p.y)) ;
}

float fbm(uint octaves, float lacunarity, float frequency, float amplitude, float gain, vec2 uv)
{
    float val = 0.;
    for ( int i = 0 ; i < int(octaves) ; i++)
    {
        val += amplitude * (lattice_gradient_noise(frequency * (uv)));
        frequency *= lacunarity;
        amplitude *= gain;
    }

    return val;
}


void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
vec2 uv = (2.0*fragCoord-iResolution.xy)/iResolution.y;
uv *= 10.0;
uv += vec2(1000);

//float n = 0.5 + 0.5 * lattice_gradient_noise(uv)  ;
uint octaves = 4u;
float lacunarity = 2.;
float frequency = 0.3;
float amplitude = 0.8;
float gain = 0.4;
//float n = 0.5+ 0.5* fbm(octaves, lacunarity, frequency, amplitude, gain, uv);

float signal = (sin(uv.x));
float n = signal * ( 0.5 + 0.5* fbm(octaves, lacunarity, frequency, amplitude, gain, uv));
// Output to screen

fragColor = vec4(n, n,n, 1.0);

}