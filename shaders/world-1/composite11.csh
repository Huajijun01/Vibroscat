#version 430 compatibility
#define WORLD_NETHER
const vec2 workGroupsRender = vec2(0.25, 0.25);
#include "/program/post/bloom_blur_vertical.compute"
