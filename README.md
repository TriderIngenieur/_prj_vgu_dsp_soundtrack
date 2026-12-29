# AudioDSP Lab

A small, learning-oriented C++17 project for eventually reading a mono,
16-bit PCM WAV file, reducing high-frequency noise with an FIR low-pass filter,
and comparing the original and filtered audio. This repository is a **starter
scaffold**, not a working audio processor: you will implement the modules.

The goals are to learn C++ classes, encapsulation, references, `std::vector`,
binary files and RAII; how compilation, linking and Make work; and how
sampling, convolution, filter coefficients and frequency responses relate to
real audio. Inheritance is optional, not a requirement.

## Roadmap: approximately four hours

| Milestone | Focus | Approx. time |
| --- | --- | --- |
| 1 | Development environment and Makefile | 30 min |
| 2 | Read WAV samples and sampling frequency | 40 min |
| 3 | Write a WAV file | 25 min |
| 4 | Implement FIR filtering | 40 min |
| 5 | Design and validate coefficients with pyFDA | 25 min |
| 6 | Connect the C++ modules in `main.cpp` | 20 min |
| 7 | Visualize signals with Python | 25 min |
| 8 | Test and review the complete pipeline | 35 min |

These are rough targets; reduce scope or spend longer where useful. Each
module should be understood and tested independently before connecting it.
`include/` holds interfaces, `src/` holds implementations, `scripts/` is for
visualization, and `data/` is a place for audio files. Later, C++ will exchange
audio with Python through WAV files; pyFDA will help design and inspect
coefficients, while your C++ code performs the filtering.

## Milestone 1: environment and Makefile

### 1. Objective

Build the minimal C++ entry point and begin learning how its Makefile works.
The starter build deliberately compiles and links in one command; you will
improve it yourself.

### 2. Motivation

An executable is made from source code in several steps. A build tool records
those steps and avoids repeating work when the inputs have not changed.

### 3. Theory

The compiler driver orchestrates preprocessing (expanding includes and
macros), compilation (translating C++ into assembly), assembly (producing
machine-code object files), and linking (combining objects and libraries into
an executable). A header declares interfaces for source files to include; it
is not normally compiled as a separate program.

GCC is a compiler collection and Clang is a compiler frontend; `gcc` and
`clang` are their C-oriented command-line drivers, while `g++` and `clang++`
are C++ drivers. A driver invokes the relevant tools and selects defaults; its
name alone does not guarantee which compiler is behind it. On your macOS
installation, `gcc` and `g++` invoke Apple Clang, not GNU GCC. Prefer `clang++`
or `g++` for C++: they select C++-appropriate defaults and link the C++ standard
library automatically.

### 4. Tool choices

Make reads a Makefile and runs commands; it is **not** a compiler. It compares
targets with their prerequisites to decide what needs rebuilding. Make is
small enough to expose these mechanics directly; CMake can generate build
files for larger, cross-platform projects but adds another layer to learn.
Without Make you could run the compiler commands manually; replacing Clang++
with another C++17 compiler may require different flags.

### 5. Connection

The Makefile currently invokes `clang++` on `src/main.cpp` to produce
`build/audio_dsp`. Later, separate object files for the reader, writer and
filter can be linked with the main object. No audio processing exists yet.

### 6. Implementation tasks

1. Read the Makefile and identify its variables, targets, prerequisites and
   recipes. Recipe lines start with a **tab**, not spaces.
2. Build and run the starter program using the commands below.
3. Following the Makefile TODOs, learn to compile to an object file and link it
   separately. Then investigate header dependencies and incremental builds.

### 7. Hints

`$(CXX)` substitutes a Make variable; `$@` means the target and `$<` means the
first prerequisite. The `-c` compiler flag stops before linking; `-o` names
the output. `-std=c++17` selects the language version and `-Wall -Wextra
-Wpedantic` enable useful warnings. A target only rebuilds when it is missing
or a declared prerequisite is newer, so missing header prerequisites can
leave stale object files.

### 8. Verification

```sh
make
./build/audio_dsp
make
make clean
```

The program exits successfully without output. The second `make` should report
that the target is up to date; `make clean` removes generated build files.
After adding object and header dependencies, change a source or included header
and check that the appropriate targets rebuild. On macOS, use `clang++ --version`
to inspect the actual compiler behind the driver.
