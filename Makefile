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
