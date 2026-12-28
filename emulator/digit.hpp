#pragma once
#include <stdint.h>
struct Digit { uint16_t seg=0; uint8_t bri[16]={0}; void setSegments(uint16_t s){seg=s;} void setBrightness(int i,uint8_t b){bri[i&15]=b;} };
