cmake_minimum_required(VERSION 3.14)

project(CarRentCore LANGUAGES CXX)

add_library(CarRentCore SHARED
    CarRentCore.cpp
)

target_compile_features(CarRentCore PRIVATE cxx_std_17)

set_target_properties(CarRentCore PROPERTIES
    OUTPUT_NAME "CarRentCore"
)