#pragma once
#include <cmath>
#include <algorithm>
#include <limits>
// First intersection of a finite shot segment with the engine's vertical capsule.
// Radius and half-height are the scaled values read from the actual component.
inline double bunkerCapsuleHit(const float* start,const float* end,const float* center,double radius,double halfHeight){
 if(!(radius>0&&halfHeight>=radius))return -1;
 double m[3],v[3];for(int i=0;i<3;++i){m[i]=start[i]-center[i];v[i]=end[i]-start[i];}
 double axis=halfHeight-radius,best=std::numeric_limits<double>::infinity();
 double z=std::max(-axis,std::min(axis,m[2]));
 if(m[0]*m[0]+m[1]*m[1]+(m[2]-z)*(m[2]-z)<=radius*radius)return 0;
 auto root=[&](double a,double b,double c,auto accept){if(a<1e-12)return;double disc=b*b-4*a*c;if(disc<0)return;double r=std::sqrt(disc);for(double t:{(-b-r)/(2*a),(-b+r)/(2*a)})if(t>=0&&t<=1&&accept(t))best=std::min(best,t);};
 root(v[0]*v[0]+v[1]*v[1],2*(m[0]*v[0]+m[1]*v[1]),m[0]*m[0]+m[1]*m[1]-radius*radius,[&](double t){return std::abs(m[2]+t*v[2])<=axis;});
 for(double cap:{-axis,axis}){
  double dz=m[2]-cap;
  root(v[0]*v[0]+v[1]*v[1]+v[2]*v[2],2*(m[0]*v[0]+m[1]*v[1]+dz*v[2]),m[0]*m[0]+m[1]*m[1]+dz*dz-radius*radius,[](double){return true;});
 }
 return std::isfinite(best)?best:-1;
}
