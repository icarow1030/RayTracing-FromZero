cmake_minimum_required(VERSION 3.28)
project(RayTracing1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

option(RT_WARNINGS_AS_ERRORS "Treat compiler warnings as errors" OFF)

# Third-party code: included as SYSTEM so its warnings stay out of the build output.
add_library(stb INTERFACE)
target_include_directories(stb SYSTEM INTERFACE third_party/stb)

add_executable(RayTracing1 src/main.cpp
        include/vec3.h
        include/color.h
        include/ray.h
        include/hittable.h
        include/sphere.h
        include/rt_utils.h
        include/hittable_list.h
        include/camera.h
        include/interval.h
        include/material.h
)

target_include_directories(RayTracing1 PRIVATE include)
target_link_libraries(RayTracing1 PRIVATE stb)

if(MSVC)
    target_compile_options(RayTracing1 PRIVATE /W4 /permissive- /utf-8)
    if(RT_WARNINGS_AS_ERRORS)
        target_compile_options(RayTracing1 PRIVATE /WX)
    endif()
else()
    target_compile_options(RayTracing1 PRIVATE -Wall -Wextra -Wpedantic)
    if(RT_WARNINGS_AS_ERRORS)
        target_compile_options(RayTracing1 PRIVATE -Werror)
    endif()
endif()
