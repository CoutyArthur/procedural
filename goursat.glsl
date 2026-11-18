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

float goursat_get_hit( in vec3 ro, in vec3 rd, in float ka, float kb )
{
    float po = 1.0;
    vec3 rd2 = rd*rd; vec3 rd3 = rd2*rd;
    vec3 ro2 = ro*ro; vec3 ro3 = ro2*ro;
    float k4 = dot(rd2,rd2);
    float k3 = dot(ro ,rd3);
    float k2 = dot(ro2,rd2) - kb/6.0;
    float k1 = dot(ro3,rd ) - kb*dot(rd,ro)/2.0;
    float k0 = dot(ro2,ro2) + ka - kb*dot(ro,ro);
    k3 /= k4;
    k2 /= k4;
    k1 /= k4;
    k0 /= k4;
    float c2 = k2 - k3*(k3);
    float c1 = k1 + k3*(2.0*k3*k3-3.0*k2);
    float c0 = k0 + k3*(k3*(c2+k2)*3.0-4.0*k1);

    if( abs(c1) < 0.1*abs(c2) )
    {
        po = -1.0;
        float tmp=k1; k1=k3; k3=tmp;
        k0 = 1.0/k0;
        k1 = k1*k0;
        k2 = k2*k0;
        k3 = k3*k0;
        c2 = k2 - k3*(k3);
        c1 = k1 + k3*(2.0*k3*k3-3.0*k2);
        c0 = k0 + k3*(k3*(c2+k2)*3.0-4.0*k1);
    }

    c0 /= 3.0;
    float Q = c2*c2 + c0;
    float R = c2*c2*c2 - 3.0*c0*c2 + c1*c1;
    float h = R*R - Q*Q*Q;
    
    if( h>0.0 ) // 2 intersections
    {
        h = sqrt(h);
        float s = sign(R+h)*pow(abs(R+h),1.0/3.0); // cube root
        float u = sign(R-h)*pow(abs(R-h),1.0/3.0); // cube root
        float x = s+u+4.0*c2;
        float y = s-u;
        float ks = x*x + y*y*3.0;
        float k = sqrt(ks);
        float t = -0.5*po*abs(y)*sqrt(6.0/(k+x)) - 2.0*c1*(k+x)/(ks+x*k) - k3;
        return (po<0.0)?1.0/t:t;
    }
	
    // 4 intersections
    float sQ = sqrt(Q);
    float w = sQ*cos(acos(-R/(sQ*Q))/3.0);
    float d2 = -w - c2; 
    if( d2<0.0 ) return -1.0; //no intersection
    float d1 = sqrt(d2);
    float h1 = sqrt(w - 2.0*c2 + c1/d1);
    float h2 = sqrt(w - 2.0*c2 - c1/d1);
    float t1 = -d1 - h1 - k3; t1 = (po<0.0)?1.0/t1:t1;
    float t2 = -d1 + h1 - k3; t2 = (po<0.0)?1.0/t2:t2;
    float t3 =  d1 - h2 - k3; t3 = (po<0.0)?1.0/t3:t3;
    float t4 =  d1 + h2 - k3; t4 = (po<0.0)?1.0/t4:t4;
    float t = 1e20;
    if( t1>0.0 ) t=t1;
    if( t2>0.0 ) t=min(t,t2);
    if( t3>0.0 ) t=min(t,t3);
    if( t4>0.0 ) t=min(t,t4);
    return t;
}

vec3 goursat_get_normal( in vec3 pos, float ka, float kb )
{
    return normalize( 4.0*pos*pos*pos - 2.0*pos*kb );
}

//-----------------------------------------------------------------------------
//-----------------------------------------------------------------------------





float mySolidTexture(in vec3 uv)
{
    vec3 p  = floor(uv);
    return mod(p.x+p.y+p.z,2.0);
}

float myTexture(in vec2 uv)
{
    vec2 p  = floor(uv);
    return mod(p.x+p.y,2.0);
}



vec3 render(in vec3 ro, in vec3 rd)
{
    // Ray-Plane intersection
    float goursat_ka = 0.8+0.5*sin(0.3*iTime);
    float goursat_kb = 1.5;
    float goursat_hit = goursat_get_hit(ro, rd, goursat_ka, goursat_kb);
    if(goursat_hit <= 0.0)
    {
        return vec3(1.0);
    }

    vec3 position = ro + goursat_hit*rd;
    vec3 normal   = goursat_get_normal(position, goursat_ka, goursat_kb); 


    // Mapping:
    vec2 uv;
    float scale = 15.0;

    // planar
    // uv = position.xy;
    
    // spherical
    // vec3 v = normalize(position);
    // float theta = atan(v.y, v.x) / m_pi + 0.5;
    // float phi = acos(v.z) / m_pi;
    // uv = vec2(theta, phi);

    // tri-planar
    vec3 a = texture(iChannel0, position.yz*scale).rgb;
    vec3 b = texture(iChannel1, position.xz*scale).rgb;
    vec3 c = texture(iChannel0, position.xy*scale).rgb;

    float sharpness = 10.;
    vec3 w = pow(abs(normal), vec3(sharpness));
    vec3 col = w.x*a + w.y*b + w.z*c;
    col /= (w.x + w.y + w.z);


    

     
    // Evaluation
    
    //float c = myTexture(uv * scale);
    //return vec3(c);
    return (col);
}






void mainImage( out vec4 fragColor, in vec2 fragCoord )
{
    vec3 ro = vec3( 2.0, 2.5, 4.0);
    vec3 ta = vec3(0.,0.,0.);
    vec2 p  = (2.*(fragCoord)-iResolution.xy)/iResolution.y;
    
    vec3 rd = compute_camera_ray_direction(p, ro, ta, 0.);
   
    fragColor.rgb = render(ro,rd);
}
