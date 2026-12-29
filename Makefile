################################################################################
# @class    Makefile (build description, not a class)
# @brief    Builds the audio_dsp executable with clang++ (C++17)
# @author   Tri Pham Minh
# @author   GitHub Copilot
################################################################################
# @remark   [Input]: src/*.cpp and include/*.hpp
# @remark   [Output]: build/audio_dsp
# @remark   Recipe lines must start with a TAB, not spaces
################################################################################
CXX = clang++
CXXFLAGS = -std=c++17 -Wall -Wextra -Wpedantic

.PHONY: all clean

all: build/audio_dsp

build/audio_dsp: src/main.cpp
	mkdir -p build
	$(CXX) $(CXXFLAGS) $< -o $@

clean:
	rm -rf build

# TODO: Compile source files into separate object files before linking.
# TODO: Track header dependencies so changed headers trigger recompilation.
