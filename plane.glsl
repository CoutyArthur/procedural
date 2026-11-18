//-----------------------------------------------------------------------------
//-- Constants ----------------------------------------------------------------
const float m_pi        = 3.14159265359; 
const float m_pi_2      = 1.5707963267; 
const float m_2_pi      = 6.2831853071; 
const float m_i_pi      = 0.31830988618; 
const float m_sqrt_2    = 1.41421356237;
const float m_i_sqrt_2  = 0.70710678119; 
const float m_eps_3f    = 0.001;            
const float m_eps_4f    = 0.0001;  
      
//-----------------------------------------------------------------------------
//-- Ray ----------------------------------------------------------------------
vec3 compute_camera_ray_direction(in vec2 screen_coordinates, in vec3 origin, in vec3 target, float cr )
{
	vec3 cw = normalize(target-origin);
	vec3 cp = vec3(sin(cr), cos(cr),0.0);
	vec3 cu = normalize( cross(cw,cp) );
	vec3 cv =          ( cross(cu,cw) );
   return mat3( cu, cv, cw )*normalize(vec3(screen_coordinates,2.0));
}

float plane_get_hit(in vec3 ro, in vec3 rd, in vec4 plane)
{
   return -(dot(ro,plane.xyz)+plane.w)/dot(rd,plane.xyz);
}

vec3 plane_get_normal(in vec3 ro, in vec3 rd, in vec4 plane)
{
   return plane.xyz;
}
//-----------------------------------------------------------------------------
//-----------------------------------------------------------------------------

float myTexture(in vec2 uv)
{
    vec2 p  = floor(uv);
    return mod(p.x+p.y,2.0);
}

vec3 render(in vec3 ro, in vec3 rd)
{
    // Ray-Plane intersection
    vec4 plane = vec4(0.,1.,0.,15.);
    float plane_hit = plane_get_hit(ro, rd, plane);
    if(plane_hit <= 0.0)
    {
        return vec3(1.0);
    }

    vec3 position = ro + plane_hit*rd;
    vec3 normal   = plane_get_normal(ro,rd,plane); 


    // Mapping:
    float scale = 0.5;
    vec2 uv     = position.xz * scale;
    vec2 ddx = dFdx(uv);
    vec2 ddy = dFdy(uv);
    float sum = 0.;
    int numEchantillonx = 128;
    int numEchantillony = 128;
    for(int x=-numEchantillonx/2; x<numEchantillonx/2; x++){
        for(int y=-numEchantillony/2; y<numEchantillony/2; y++){
            vec2 newUv = uv + ddx * (float(x)/float(numEchantillonx)) + ddy * (float(y)/float(numEchantillony));
            sum += myTexture(newUv);
        }
    }
    for(int x=-numEchantillonx/2; x<numEchantillonx/2; x++){
        for(int y=numEchantillony/2; y>-numEchantillony/2; y--){
            vec2 newUv = uv + ddx * (float(x)/float(numEchantillonx)) + ddy * (float(y)/float(numEchantillony));
            sum += myTexture(newUv);
        }
    }

    
    float c = sum / float(numEchantillonx * numEchantillony*2);
    return vec3(c);
}






void mainImage( out vec4 fragColor, in vec2 fragCoord )
{
    vec3 ro = vec3( 2.0, 1.5, 4.0);
    vec3 ta = vec3(0.,0.,0.);
    vec2 p  = (2.*(fragCoord)-iResolution.xy)/iResolution.y;
    
    vec3 rd = compute_camera_ray_direction(p, ro, ta, 0.);
   
    fragColor.rgb = render(ro,rd);
}
