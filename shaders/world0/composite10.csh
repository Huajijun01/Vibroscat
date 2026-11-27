#version 430 compatibility
#define WORLD_OVERWORLD
const vec2 workGroupsRender = vec2(0.125, 0.25);
#include "/program/post/bloom_blur_horizontal.compute"
