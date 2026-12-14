#line 1 "mesh.cl"
inline float shaped(float x,float power){
    return copysign(powr(max(1.e-10f,fabs(x)),power),x);
}
inline float3 evaluate(Surface s,float u,float v){
    float a=TAU*u,h=cos(a),k=sin(a);
    float3 A=s.a.xyz,B=s.b.xyz,D=s.d.xyz,L=s.c.xyz;
    int type=s.kind.x;
    if(type==OVOID){
        float lat=(v-.5f)*(PI-.0008f);float t=sin(lat),r=cos(lat);
        if(s.e.x<.999f){t=shaped(t,s.e.x);h=shaped(h,s.e.x);k=shaped(k,s.e.x);r=shaped(r,s.e.x);}
        return A+B*t+(h*L+k*D)*r*(1.f+s.e.y*t);
    }
    if(type==HOOP){
        float b=mix(s.e.z,s.e.w,v);float3 radial=B*cos(b)+L*sin(b);
        float3 p=A+radial+unit(radial)*h*s.e.x-D*k*s.e.y;
        if(s.kind.y==RUBBER&&s.e.x>.031f){
            float contact=1.f-sm(.009,.071,p.y);
            p.y=max(0.f,p.y-.0087f*contact);
            p.z*=1.f+.122f*contact;
        }
        return p;
    }
    if(type==WEB){
        float arc=v-.137f*v*v*v*(1.f-h*h);
        float3 u0=A+(s.e.x*.039f)*Z,u1=A+(s.e.y*.039f)*Z;
        float3 left=curve(u0,mix(u0,B,.37f)+.017f*Y,B+V(-.027,.097,0),B,arc);
        float3 right=curve(u1,mix(u1,L,.37f)+.017f*Y,L+V(-.027,.097,0),L,arc);
        return mix(left,right,.5f+.5f*h)+D*(k*.011f-.014f*(1.f-h*h)*arc);
    }
    float3 p=curve(A,B,L,D,v),t=tangent(A,B,L,D,v),ref=s.e.xyz;
    if(type==PLUME){
        float3 width=unit(cross(ref,t));
        width=turn(width,t,s.f.w*(v-.35f));
        float3 outer=cross(t,width);
        float x=clamp(v,.00002f,.99998f);
        float shape=powr(4.f*x*(1.f-x),.476f)*(1.f+s.f.z*(2*x-1.f));
        float ripple=1.f+.013f*sin(47*v+3*s.idx.z)+.009f*sin(113*v+s.idx.z);
        float aspect=1.f+.125f*h*x;
        float keel=1.f-.33f*fabs(h);
        return p+shape*(width*(h*s.f.x*ripple*aspect)+outer*(s.f.y*(k*keel-.5f*h*h)));
    }
    float3 normal=unit(ref-t*dot(t,ref)),side=cross(t,normal);
    if(type==MUZZLE){
        float q=(k*s.e.w<0.f?1.f:.105f);
        k=shaped(k,.8f)*q;
        h=shaped(h,.9f);
        if(s.e.w<0.f){
            float fold=sin(17.f*a+2.f*sin(4.9f*v)-1.315f*v);
            float pleat=sin(34.f*a+5.f*sin(4.97f*v));
            float amount=sin(PI*v)*sm(.002,.12,k);
            k*=1.f+(.009f*fold+.004f*pleat)*amount;
            h*=1.f+(.012f*fold+.002f*pleat)*amount;
        }
    }
    return p+normal*(h*bez(s.f,v))+side*(k*bez(s.g,v));
}

kernel void shape(global const Scene *sp,global const Surface *surfs,global Vertex *verts,global int4 *tris){
    Scene g=*sp;int i=get_group_id(0); Surface s=surfs[i];
    int cols=s.kind.z,rows=s.kind.w;
    for(int j=get_local_id(0);j<(cols+1)*(rows+1);j+=64){
        int m=j%(cols+1),n=j/(cols+1);float u=(float)m/cols,v=(float)n/rows;
        if(s.kind.x==PLUME)v=.5f-.5f*cos(PI*v);
        float3 pos=evaluate(s,m==cols?0.f:u,v);
        int vi=s.idx.x+j;
        Vertex vtx;
        vtx.p=(float4)(pos,u);vtx.v=(float4)(viewPoint(g,pos),v);vtx.l=(float4)(lightPoint(g,pos),(float)s.idx.w);vtx.n=(float4)0;
        verts[vi]=vtx;
        if(m<cols&&n<rows){
            int id=s.idx.y+2*(m+n*cols);
            tris[id]=(int4)(vi,vi+1,vi+cols+1,i);
            tris[id+1]=(int4)(vi+cols+2,vi+cols+1,vi+1,i);
        }
    }
}
kernel void normals(global const Scene *sp,global const Surface *surfs,global Vertex *verts){
    Surface s=surfs[get_group_id(0)];
    int w=s.kind.z,h=s.kind.w;
    for(int j=get_local_id(0);j<(w+1)*(h+1);j+=64){
        int m=j%(w+1),n=j/(w+1),i=s.idx.x+j;
        int wrap=s.kind.x==HOOP&&s.e.w-s.e.z>6.28f;
        float3 u=verts[i+(m==w?1-w:1)].p.xyz-verts[i+(m==0?w-1:-1)].p.xyz;
        float3 v=verts[i+(w+1)*(n==h?(wrap?1-h:0):1)].p.xyz-verts[i-(w+1)*(n==0?(wrap?1-h:0):1)].p.xyz;
        verts[i].n=(float4)(unit(cross(u,v)),0);
    }
}
// A rotated grid keeps spokes and pale barbules from stair-stepping.
// Positive reciprocal depth is ordered as uint. The second pass resolves ties
// by primitive number so coplanar mastics are independent of work-group order.
constant float4 offX=(float4)(.375f,.875f,.125f,.625f);
constant float4 offY=(float4)(.125f,.375f,.625f,.875f);
inline float det2(float2 a,float2 b){return a.x*b.y-a.y*b.x;}
kernel void raster(global const Scene *sp,global const Vertex *verts,global const int4 *tris,
                   global uint *shadow,global uint *depth,global uint *index,int phase){
    int id=get_global_id(0); if(id>=sp->counts.z)return;
    int4 f=tris[id];
    int timeSlot=(int)verts[f.x].l.w;
    if(phase==0&&timeSlot!=0&&timeSlot!=2)return;
    float3 a=phase?verts[f.x].v.xyz:verts[f.x].l.xyz;
    float3 b=phase?verts[f.y].v.xyz:verts[f.y].l.xyz;
    float3 c=phase?verts[f.z].v.xyz:verts[f.z].l.xyz;
    int2 dims=phase?sp->dims.xy:sp->dims.zz;
    int2 lo=max((int2)0,convert_int2_rtn(min(a.xy,min(b.xy,c.xy))));
    int2 hi=min(dims-1,convert_int2_rtn(max(a.xy,max(b.xy,c.xy))));
    float3 e=b-a,q=c-a;
    float denom=det2(e.xy,q.xy);
    if(fabs(denom)<.0000005f||any(hi<lo))return;
    float2 dy=Q(-q.x,e.x)/denom,dx=Q(q.y,-e.y)/denom;
    for(int y=lo.y;y<=hi.y;++y)for(int x=lo.x;x<=hi.x;++x){
        int pix=y*dims.x+x;
        if(phase==0){
            float2 uv=dx*(x+.5f-a.x)+dy*(y+.5f-a.y);
            if(min(uv.x,uv.y)>=-.00004f&&uv.x+uv.y<=1.00004f){
                float d=a.z+uv.x*e.z+uv.y*q.z;
                atomic_max(shadow+pix,as_uint(d));
            }
        }else{
            float4 u=dx.x*(x-a.x+offX)+dy.x*(y-a.y+offY);
            float4 v=dx.y*(x-a.x+offX)+dy.y*(y-a.y+offY);
            int4 inside=(u>=-.00004f)&(v>=-.00004f)&(u+v<=1.00004f);
            if(timeSlot)inside&=(int4)(1,2,3,4)==timeSlot;
            uint4 z=as_uint4(a.z+u*e.z+v*q.z);
            if(phase==1){
                for(int j=0;j<4;j++)if(inside[j])atomic_max(depth+4*pix+j,z[j]);
            }else{
                for(int j=0;j<4;j++)if(inside[j]&&z[j]==depth[4*pix+j])atomic_min(index+4*pix+j,(uint)id);
            }
        }
    }
}
kernel void wipe(global uint *shadow,global uint *depth,global uint *index,global uint *air,int pixels,int texels){
    int i=get_global_id(0);if(i<pixels){vstore4((uint4)0,i,depth);vstore4((uint4)0,i,air);vstore4((uint4)(0xffffffffu),i,index);}
    if(i<texels)shadow[i]=0;
}
