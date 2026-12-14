#pragma once
#include "material.hpp"
void screen(int i,double t,int f){
 switch(i){
 case Scene::start:if(t<12.52)opening(t,f);else trial(t-12.52);return;
 case Scene::cost:case Scene::render:case Scene::work:case Scene::scale:
   Charts::motion(i-1,t);return;
 case Scene::chips:Screen::processors(t,f);return;
 case Scene::depth:Screen::depth(t,f);return;
 case Scene::own:Screen::native(t,f);return;
 case Scene::assembly:Screen::translation(t);return;
 case Scene::help:Screen::helpers(t);return;
 case Scene::library:Screen::library(t,f);return;
 case Scene::sql:Screen::database(t,f);return;
 case Scene::routes:Screen::python(t,f);return;
 case Scene::light:Screen::light(t);return;
 case Scene::meet:Screen::meet(t);return;
 case Scene::finish:Screen::ending(t,f);return;
 default:throw runtime_error("Unknown chapter");
 }
}
