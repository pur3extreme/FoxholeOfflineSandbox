#include "../Native/bunker-ai-geometry.h"
#include <cassert>
int main(){
 float c[]={0,0,0},a[]={-100,0,0},b[]={100,0,0};
 assert(std::abs(bunkerCapsuleHit(a,b,c,10,30)-.45)<1e-6);
 float missA[]={-100,11,0},missB[]={100,11,0};assert(bunkerCapsuleHit(missA,missB,c,10,30)<0);
 float capA[]={-100,0,29},capB[]={100,0,29};assert(bunkerCapsuleHit(capA,capB,c,10,30)>0);
 float highA[]={-100,0,31},highB[]={100,0,31};assert(bunkerCapsuleHit(highA,highB,c,10,30)<0);
 float shortB[]={-11,0,0};assert(bunkerCapsuleHit(a,shortB,c,10,30)<0);
 float up[]={0,0,-100},down[]={0,0,100};assert(std::abs(bunkerCapsuleHit(up,down,c,10,30)-.35)<1e-6);
 assert(bunkerCapsuleHit(c,b,c,10,30)==0);
 double t=bunkerCapsuleHit(a,b,c,10,30);assert(!(t<=.2));assert(t<=.7);
 int hits=0,misses=0;
 for(int y=-100;y<=100;y+=5){float sampled[]={100,float(y),0};if(bunkerCapsuleHit(a,sampled,c,10,30)>=0)++hits;else ++misses;}
 assert(hits>0&&misses>0);
}
