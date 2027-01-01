# AudioDSP Lab

A beginner's hands-on C++17 and DSP (Digital Signal Processing) learning
project. You will read a mono, 16-bit PCM WAV file, remove high-frequency noise
with an FIR low-pass filter that **you write by hand**, save the result, and
compare the original and filtered audio with Python plots. The project serves for presentation of DSP course taught by Prof. Dr. Langen Christian, in VGU.

This repository is a **starter scaffold**, not a finished audio processor. The
code files contain only headers and `TODO` comments; you implement the modules,
step by step, with hints from a mentor (the Copilot instructions in
[.github/copilot-instructions.md](.github/copilot-instructions.md)).

**Total effort: about 15 hours**, split over 8 milestones.

## What you will learn

- C++: classes, encapsulation, references, `std::vector`, fixed-width integer
  types, binary file I/O and RAII (resources released automatically).
- Build tools: how a compiler driver preprocesses, compiles, assembles and
  links; how Make decides what to rebuild.
- DSP: sampling, PCM quantization, convolution, FIR filter coefficients,
  frequency response, and the spectrum of a signal.
- Python: NumPy, Matplotlib and a small object-oriented package.

## The pipeline

```mermaid
flowchart LR
    A[noisy.wav] --> B[CWavReader]
    C[coefficients.csv<br/>designed in pyFDA] --> D[CFIRFilter]
    B --> D
    D --> E[CWavWriter]
    E --> F[filtered.wav]
    A --> G[Python: audiodsp package]
    F --> G
    C --> G
    G --> H[plots]
```

C++ does the processing. Python only designs filters and draws pictures. The
two sides exchange data **only through files** (`.wav` and coefficient text
files), so either side can be tested or replaced without touching the other.

## Project layout and conventions

```text
Makefile            build description
include/            C++ headers (interfaces):  CWavReader.hpp, CWavWriter.hpp, CFIRFilter.hpp
src/                C++ sources (implementations) and main.cpp
scripts/            Python code
  visualize.py        command-line entry point (not a class)
  audiodsp/           Python package, one class per module
    CWavLoader.py, CCoefficientLoader.py,
    CTimeDomainPlotter.py, CSpectrumPlotter.py, CPipelineChecker.py
data/               audio and coefficient files
```

Conventions used in every code file:

1. **Class files start with `C`** (`CWavReader.hpp`, `CWavReader.cpp`,
   `CWavLoader.py`). The class inside has the same name as the file. Files
   that are not classes (`main.cpp`, `visualize.py`, `Makefile`) have no `C`.
2. **Every file begins with the header block** below. Adapt `@class`, `@brief`
   and the remarks to the file.
3. **One topic per module.** In Python, a package groups related modules;
   each module holds one class. Do not put reading, filtering and plotting in
   the same file.

```text
********************************************************************************
@class    CWavReader
@brief    Reader of Wav (Waveform Audio File Format)
@author   Tri Pham Minh
@author   GitHub Copilot
********************************************************************************
@remark   [Input]: if any
@remark   [Output]: if any
@remark   Some further remarks
********************************************************************************
```

C++ files wrap this in `/* ... */`; Python and Makefile files prefix each line
with `#`.

## How to work with this project

- Do **one milestone at a time**; finish and test it before the next one.
- Each milestone has the same sections: objective, motivation, theory, tool
  choices, connection to other modules, tasks, hints and verification.
- Write the code yourself. When stuck, read the hints first, then ask for a
  review of *your* code rather than a ready-made solution.
- After each milestone, commit to Git with a clear message.

## Roadmap: 15 hours

| Milestone | Focus | Time |
| --- | --- | --- |
| 1 | Development environment and Makefile | 2 h |
| 2 | Read WAV samples and sampling frequency (`CWavReader`) | 2.5 h |
| 3 | Write a WAV file (`CWavWriter`) | 1.5 h |
| 4 | Implement FIR filtering (`CFIRFilter`) | 2.5 h |
| 5 | Design and validate coefficients with pyFDA | 1.5 h |
| 6 | Connect the C++ modules in `main.cpp` | 1 h |
| 7 | Visualize signals with Python (`audiodsp` package) | 2 h |
| 8 | Test and review the complete pipeline | 2 h |

Times include reading, experiments and debugging. If you fall behind, see
[Simpler alternatives](#simpler-alternatives-if-time-runs-short).

## Key ideas before you start

**Sampling.** A microphone signal is continuous. A computer stores its value
only at regular instants, `fs` times per second (`fs` is the *sampling
frequency*, e.g. 16000 Hz). Sample number `n` was taken at time `t = n / fs`.
Frequencies above `fs / 2` (the *Nyquist frequency*) cannot be represented
correctly.

**PCM (Pulse-Code Modulation).** Each sample is rounded to an integer. With
16 bits (`int16_t`) the range is -32768 to 32767. "Mono" means one channel, so
the file is just a list of numbers.

**WAV.** A container file: a small header (sampling frequency, channels, bits
per sample, data size) followed by the raw PCM samples. It is uncompressed, so
reading it needs no decoder, which makes it ideal for learning. Compressed
formats (MP3, AAC) would require a decoder library and are out of scope.

**FIR (Finite Impulse Response) filter.** Each output sample is a weighted sum
of the latest `M` input samples. The weights are the *coefficients*. A
*low-pass* filter keeps low frequencies and attenuates high ones, which removes
hiss and high-pitched noise.

**Why C++ and Python?** C++ is fast, strongly typed and teaches how data sits
in memory, so it does the filtering and file I/O. Python with NumPy and
Matplotlib is far quicker for experiments and plots, so it does design and
visualization. Using both also trains you to connect separate programs through
files.

## Milestone 1: environment and Makefile (2 h)

### 1. Objective

Check your tools, build the empty program, understand each build step, and
extend the Makefile so it builds separate object files with correct header
dependencies.

### 2. Motivation

An executable is produced in several steps. A build tool records those steps
and repeats only the necessary ones. Every later milestone adds files, so a
good build setup saves you time.

### 3. Theory

Building `audio_dsp` involves four stages, all started by one *compiler
driver* command:

| Stage | Input -> output | What happens |
| --- | --- | --- |
| Preprocessing | `.cpp` -> expanded `.cpp` | `#include` pastes headers in; macros are expanded. |
| Compilation | expanded `.cpp` -> assembly `.s` | C++ is translated to CPU instructions in text form. |
| Assembly | `.s` -> object file `.o` | Instructions become machine code; calls to other files stay unresolved. |
| Linking | `.o` files + libraries -> executable | Unresolved calls are connected to their definitions. |

A **header** (`.hpp`) *declares* what exists (class shape, function
signatures); a **source** (`.cpp`) *defines* it. Headers are included, not
compiled alone. An **object file** is the compiled result of one source file;
splitting the program into objects lets you recompile only what changed.

**Compiler drivers.** GCC is a compiler collection and Clang is a compiler
front end. `gcc`/`clang` are the C drivers; `g++`/`clang++` are the C++
drivers. A driver runs the proper tools and picks defaults, but its name does
not guarantee which compiler is behind it. **On your Mac, `gcc` and `g++`
invoke Apple Clang, not GNU GCC.** Check with `g++ --version`. For C++, use a
C++ driver (`clang++` or `g++`): it selects C++ defaults and links the C++
standard library automatically. A C driver would fail at link time.

**Make dependencies.** A rule `target: prerequisites` followed by a recipe
means "rebuild `target` with the recipe if it is missing or any prerequisite is
newer". If a header is not listed as a prerequisite of the objects that include
it, editing the header leaves stale objects, a classic source of confusing
bugs.

### 4. Tool choices

| Tool | What it is and why here |
| --- | --- |
| `clang++` | Apple's C++ compiler, installed with Xcode Command Line Tools. Native for Apple Silicon. Another C++17 compiler works but may need different flags. |
| Make | Reads a Makefile and runs commands; it is **not** a compiler. Small enough to show the mechanics. CMake generates build files for large cross-platform projects but adds a layer you do not need yet. Without Make you would type every compiler command by hand and rebuild everything every time. |
| Warning flags | `-Wall -Wextra -Wpedantic` make the compiler report suspicious code. Removing them hides real bugs. |

### 5. Connection

The starter Makefile compiles and links `src/main.cpp` in one command. In later
milestones `CWavReader.cpp`, `CWavWriter.cpp` and `CFIRFilter.cpp` become
additional object files linked with `main.o`.

### 6. Implementation tasks

1. Install the tools if missing: `xcode-select --install`. Check
   `clang++ --version`, `make --version` and `python3 --version`.
2. Read the Makefile and name its variables, targets, prerequisites and recipes.
   Recipe lines start with a **tab**.
3. Build and run the starter program.
4. Run each stage by hand on `src/main.cpp` and look at the results:
   `clang++ -std=c++17 -E`, then `-S`, then `-c`, then link the `.o` file.
5. Change the Makefile: compile every `src/*.cpp` to `build/*.o`, then link them.
6. Add header dependency tracking.

### 7. Hints

- `$(CXX)` expands a variable; `$@` is the target, `$<` the first prerequisite,
  `$^` all prerequisites.
- `-c` stops before linking, `-o` names the output, `-std=c++17` selects the
  language version, `-I include` adds a header search folder.
- `$(wildcard src/*.cpp)` lists files; `$(patsubst src/%.cpp,build/%.o,...)`
  converts names. A *pattern rule* `build/%.o: src/%.cpp` describes all
  objects at once.
- Clang can write the header list for you: add `-MMD -MP` to the compile flags,
  then `-include $(OBJS:.o=.d)` at the end of the Makefile. Look at a generated
  `.d` file to see what it contains.
- Anything starting with `C` in `src/` and `include/` is a class; `main.cpp`
  contains `main()`.

### 8. Verification

```sh
make
./build/audio_dsp
make            # should say nothing to do / up to date
touch include/CWavReader.hpp
make            # only objects that include this header rebuild
make clean
```

The program exits silently with code 0 (`echo $?` prints `0`). Explain to
yourself why the second `make` did nothing and why the `touch` caused a rebuild.

## Milestone 2: read WAV samples and sampling frequency (2.5 h)

### 1. Objective

Implement `CWavReader` so it loads a mono, 16-bit PCM WAV file and gives access
to the samples and the sampling frequency.

### 2. Motivation

Nothing can be filtered until audio is in memory. Reading a binary format
teaches how bytes on disk map to C++ types.

### 3. Theory

WAV is the RIFF container. The canonical header is 44 bytes, **little-endian**
(least significant byte first):

| Offset | Size | Field | Meaning |
| --- | --- | --- | --- |
| 0 | 4 | `"RIFF"` | container ID |
| 4 | 4 | chunk size | file size minus 8 |
| 8 | 4 | `"WAVE"` | format ID |
| 12 | 4 | `"fmt "` | format sub-chunk |
| 16 | 4 | sub-chunk size | 16 for PCM |
| 20 | 2 | audio format | 1 = PCM |
| 22 | 2 | channels | 1 = mono |
| 24 | 4 | sampling frequency | `fs` in Hz |
| 28 | 4 | byte rate | `fs * channels * bits / 8` |
| 32 | 2 | block align | `channels * bits / 8` |
| 34 | 2 | bits per sample | 16 |
| 36 | 4 | `"data"` | data sub-chunk |
| 40 | 4 | data size | bytes of samples |
| 44 | ... | samples | one `int16_t` per sample |

Number of samples: `N = dataSize / 2` for 16-bit mono. Duration: `N / fs`
seconds. Real files may contain extra chunks (for example `LIST`) between
`fmt ` and `data`; a robust reader skips chunks it does not know using their
size field. A simple reader may assume the canonical 44-byte layout, but must
check it and refuse anything else.

Converting a sample to a floating-point value in [-1, 1): `x = s / 32768.0`,
where `s` is the `int16_t` sample and `32768 = 2^15` is the full-scale value.

New C++ syntax you will meet:

- `<cstdint>` types `int16_t`, `uint16_t`, `uint32_t` have an exact size, which
  a file format demands. `int` does not.
- `std::ifstream file(path, std::ios::binary);` opens a file for reading
  without newline translation. Its destructor closes it automatically (RAII).
- `file.read(reinterpret_cast<char*>(&value), sizeof(value));` copies
  `sizeof(value)` raw bytes into `value`. `reinterpret_cast` tells the compiler
  "treat this memory as bytes". Apple Silicon is little-endian, like WAV, so
  this works directly; on a big-endian machine you would assemble bytes
  yourself.
- `const std::vector<int16_t>&` returns a read-only view without copying.

### 4. Tool choices

| Tool | What it is and why here |
| --- | --- |
| WAV / PCM | Uncompressed, simple header, samples are plain integers. Alternatives (MP3, FLAC) need decoders. |
| `std::ifstream` | Standard-library file stream. No dependency; RAII closes the file. Libraries like libsndfile are easier but hide exactly what you want to learn. |
| `std::vector` | Resizable array that owns its memory, so no manual `new`/`delete`. |
| `afinfo`, `xxd` | macOS tools to inspect a WAV header and raw bytes, to check your reader against an independent source. |

### 5. Connection

`CWavReader` outputs samples and `fs`. `CFIRFilter` consumes the samples,
`CWavWriter` needs the same `fs` to write the result, and Python loads the same
file in Milestone 7.

### 6. Implementation tasks

1. Create a test file (see below) in `data/`.
2. Design `CWavReader` in `include/CWavReader.hpp`: which data does it keep
   (private) and what can callers ask (public)? Suggestion: a function that
   loads a path and reports success or failure, plus read-only accessors for
   the samples and the sampling frequency.
3. Implement it in `src/CWavReader.cpp`: open the file, read and **validate**
   every header field you rely on (`RIFF`, `WAVE`, PCM, mono, 16 bits), read
   `N` samples.
4. Temporarily print the sampling frequency, number of samples and the first
   10 samples from `main.cpp`.
5. Add `CWavReader.o` to the Makefile.

Create a test signal: a 440 Hz tone (wanted) plus a 5 kHz tone (acting as
"noise"), 2 seconds at 16 kHz. Run once from the repository root with Python
(see Milestone 5 for creating the virtual environment):

```python
import wave, numpy as np
fs, t = 16000, np.arange(32000) / 16000
x = 0.5 * np.sin(2*np.pi*440*t) + 0.2 * np.sin(2*np.pi*5000*t)
with wave.open("data/noisy.wav", "wb") as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(fs)
    w.writeframes((x * 32767).astype("<i2").tobytes())
```

Here `x` is the signal, `t = n / fs` the time of each sample, and
`sin(2*pi*f*t)` a tone of frequency `f` Hz. `* 32767` scales to the 16-bit
range, `"<i2"` means little-endian 16-bit integers.

### 7. Hints

- Read the header field by field in the order of the table; a mismatch in order
  gives garbage values.
- Compare the 4-character IDs with `std::string` or `std::memcmp`.
- Check that every `read` succeeded (`if (!file)`), and that the data size is
  an even number of bytes.
- Size a `std::vector<int16_t>` first, then read all samples in one `read`
  call.
- Keep printing and error messages out of the class when you can: return a
  success flag and let `main.cpp` report.

### 8. Verification

```sh
afinfo data/noisy.wav       # expect: 1 ch, 16000 Hz, 16-bit, 32000 frames
xxd -l 44 data/noisy.wav    # compare bytes with the table above
```

Your program must print the same sampling frequency and sample count as
`afinfo`. Also test failure paths: a missing file, a text file renamed to
`.wav`, and a stereo file should all be rejected cleanly.

## Milestone 3: write a WAV file (1.5 h)

### 1. Objective

Implement `CWavWriter` so samples and a sampling frequency become a valid WAV
file that other programs can play.

### 2. Motivation

The filtered audio must leave your program in a standard format. Writing also
proves you understand the header, because every field has to be computed.

### 3. Theory

You write the same 44-byte layout as in Milestone 2, but compute the values.
For `N` samples, sampling frequency `fs`, `channels = 1` and `bits = 16`:

- `dataSize = N * channels * bits / 8` (bytes of audio)
- `chunkSize = 36 + dataSize` (the file size minus the 8 bytes of `RIFF` and the
  size field itself)
- `byteRate = fs * channels * bits / 8`
- `blockAlign = channels * bits / 8`

If the filter works with `double` values, converting back to `int16_t` needs
two steps: **round** to the nearest integer, then **clamp** to
[-32768, 32767]. Without clamping, a value like 40000 wraps around to a large
negative number and produces loud clicks.

Syntax: `std::ofstream file(path, std::ios::binary);` and
`file.write(reinterpret_cast<const char*>(&value), sizeof(value));` mirror the
reader.

### 4. Tool choices

`std::ofstream` is the counterpart of `std::ifstream` with the same RAII
benefit. A library such as libsndfile would hide the header, so it is avoided
here. `afplay` (macOS) plays the result, `cmp` compares two files byte by byte.

### 5. Connection

`CWavWriter` receives the samples from `CFIRFilter` (after conversion to
`int16_t`) and the sampling frequency originally read by `CWavReader`.

### 6. Implementation tasks

1. Design `CWavWriter`: what does a caller pass in, and how does it report
   success or failure?
2. Compute the header fields from the formulas and write them in order.
3. Write the samples.
4. In `main.cpp`, temporarily read `data/noisy.wav` and write `data/copy.wav`.
5. Add `CWavWriter.o` to the Makefile.

### 7. Hints

- Write each field with the correct width: a 2-byte field needs `uint16_t`, a
  4-byte field `uint32_t`.
- Write the four-character IDs as raw characters without a terminating `'\0'`.
- Beware of the integer type: `N * 2` must not overflow for large files.
- Check the stream state after writing.

### 8. Verification

```sh
./build/audio_dsp          # temporary read->write test
afinfo data/copy.wav
cmp data/noisy.wav data/copy.wav   # silent = identical
afplay data/copy.wav
```

Because the test file has the canonical header, a correct read-then-write is
**byte identical**. If `cmp` reports a difference, the offset it prints tells
you which header field is wrong.

## Milestone 4: implement FIR filtering (2.5 h)

### 1. Objective

Implement `CFIRFilter`, which stores coefficients and filters a vector of
samples by convolution.

### 2. Motivation

This is the core DSP step: it turns a list of numbers into a cleaner list of
numbers.

### 3. Theory

The FIR output is the convolution of the input with the coefficients:

$$y[n] = \sum_{k=0}^{M-1} h[k]\, x[n-k]$$

| Symbol | Meaning | In C++ |
| --- | --- | --- |
| `n` | index of the output sample (time `n / fs`) | outer loop variable |
| `x[n]` | input sample | element of the input `std::vector<double>` |
| `y[n]` | output sample | element of the output vector |
| `h[k]` | coefficient (also the filter's *impulse response*) | element of the coefficient vector |
| `M` | number of coefficients ("taps"); order is `M - 1` | `h.size()` |
| `k` | which past sample is used (`k = 0` is the current one) | inner loop variable |

Translation: for every output index `n`, start an accumulator at zero, loop `k`
over all coefficients, add `h[k] * x[n-k]`, and store the sum. That is `N * M`
multiply-adds.

Worked example, moving average `h = {1/3, 1/3, 1/3}`, input `x = {3, 6, 9, 12}`.
Taking `x[negative] = 0`: `y[0] = 3/3 = 1`, `y[1] = (6+3)/3 = 3`,
`y[2] = (9+6+3)/3 = 6`, `y[3] = (12+9+6)/3 = 9`. Averaging smooths fast
changes, which is a (poor) low-pass filter. Good low-pass coefficients have the
same structure but better values, designed in Milestone 5.

Things to understand:

- **Start-up edge:** the first `M - 1` outputs need samples before the start of
  the file. Treating them as zero is simplest; the output then has a short
  transient.
- **Delay:** a symmetric FIR delays the signal by `(M - 1) / 2` samples. It is
  harmless for listening but matters when you compare input and output.
- **DC gain:** the sum of all coefficients is the gain for constant signals.
  For a low-pass filter it should be about 1, so loudness is preserved.
- **Precision:** compute with `double`, convert to `int16_t` only at the end.

### 4. Tool choices

A hand-written direct-form loop is the clearest way to see convolution.
Faster methods (FFT-based convolution, SIMD) and libraries are deliberately
avoided until the essentials work. `std::vector<double>` holds coefficients and
signals. IIR filters and real-time block processing are out of scope.

### 5. Connection

Input: coefficients from pyFDA (Milestone 5), samples from `CWavReader`
(converted to `double`). Output: samples for `CWavWriter`. Python repeats the
same computation with NumPy in Milestone 8 as a reference.

### 6. Implementation tasks

1. Design `CFIRFilter` in `include/CFIRFilter.hpp`: what does the constructor
   take, and what does the filtering function accept and return? Mark functions
   that do not modify the object `const`.
2. Implement the convolution in `src/CFIRFilter.cpp`.
3. Test it in `main.cpp` with small hard-coded vectors **before** using audio.
4. Add `CFIRFilter.o` to the Makefile.

### 7. Hints

- Pass big vectors by `const` reference (`const std::vector<double>&`) to avoid
  copying.
- Decide how to handle an empty coefficient vector, and an input shorter than
  `M`.
- `n - k` with `size_t` is unsigned: when `k > n` it wraps around to a huge
  number. Compare with `k <= n` first, or use signed types carefully.
- Output length equals input length in the simplest version.

### 8. Verification

Prove each property with a tiny experiment:

- **Impulse:** `x = {1, 0, 0, 0, 0}` must give `y` equal to the first
  coefficients, `h`.
- **Moving average:** the worked example above.
- **Constant:** `x` = all ones gives `y = sum(h)` once `n >= M - 1`.
- **Identity:** `h = {1}` returns `x` unchanged.

Print the vectors and compare by eye with your hand calculation.

## Milestone 5: design and validate coefficients with pyFDA (1.5 h)

### 1. Objective

Design a low-pass FIR filter with pyFDA, check its frequency response, and
export the coefficients to `data/`.

### 2. Motivation

The values of `h[k]` decide *which* frequencies are removed. Designing good
coefficients is a separate problem from applying them, so it is done with a
specialized tool.

### 3. Theory

The **frequency response** `H(f)` of a filter tells how much a sine wave of
frequency `f` is scaled. A low-pass filter specification has:

| Parameter | Meaning | Suggested value (`fs = 16000 Hz`) |
| --- | --- | --- |
| `f_pass` | upper edge of frequencies that should pass | 1000 Hz |
| `f_stop` | start of frequencies that should be blocked | 2000 Hz |
| `A_pass` | maximum ripple allowed in the passband | 1 dB |
| `A_stop` | minimum attenuation in the stopband | 60 dB |

The region between `f_pass` and `f_stop` is the *transition band*; a narrower
transition band or larger attenuation needs more coefficients. Decibels:
`dB = 20 * log10(|H|)`, so -60 dB means the amplitude is multiplied by 0.001.
Frequencies in design tools are often *normalized* by `fs` (or `fs / 2`): for
example 5000 Hz at `fs = 16000` is `0.3125` of `fs`.

With these numbers the 440 Hz tone is passed and the 5 kHz "noise" tone is
strongly attenuated. Expect a few dozen taps.

A common design method is *equiripple* (Parks-McClellan/Remez), which gives the
fewest taps for a given specification; the *window method* is simpler to
understand (cut the ideal low-pass response and smooth it with a window).
Both give symmetric coefficients, so the filter has linear phase.

### 4. Tool choices

| Tool | What it is and why here |
| --- | --- |
| pyFDA | Python GUI for designing and inspecting filters (response plots, pole-zero, export). Lets you *see* the effect of a specification without writing design maths. Needs Python and Qt. |
| Own design code | Windowed-sinc design is possible in C++, but it is a different topic from convolution. Learning it later is a good extension. |
| `scipy.signal.firwin` | A one-line alternative if pyFDA does not install: `firwin(numtaps, cutoff_hz, fs=fs)`. Less visual, same result type. |
| Python venv | An isolated folder of packages so pyFDA does not disturb the system Python. |

Your C++ `CFIRFilter` *applies* the filter; pyFDA only *designs* it. If pyFDA
is removed, you can design with SciPy or a book table and your C++ code still
works unchanged.

### 5. Connection

The exported file is read by C++ (Milestone 6) and Python (Milestone 7). It
must therefore use a simple, agreed format: one coefficient per line, plain
decimal text, no header.

### 6. Implementation tasks

1. Set up a virtual environment:

   ```sh
   python3 -m venv .venv
   source .venv/bin/activate
   pip install pyfda numpy matplotlib scipy
   ```

2. Start `pyfda`, select *Low pass*, *FIR*, and a design method; enter `fs` and
   the specification above; run the design.
3. Inspect the magnitude response in dB: check the attenuation at 5000 Hz and
   the gain at 440 Hz.
4. Export the coefficients as CSV/text to `data/lowpass_coeffs.csv`; adjust the
   file so it follows the agreed format (one number per line).
5. Add `.venv/` and `build/` to `.gitignore` if not already ignored.

### 7. Hints

- If the response looks wrong, check that `fs` in pyFDA equals your file's
  sampling frequency.
- Count the coefficients and note `M`; you will need it for the delay
  `(M - 1) / 2`.
- Confirm the coefficients are symmetric: `h[k] = h[M - 1 - k]`.

### 8. Verification

- The sum of coefficients is close to 1.
- The response at 5000 Hz is at least about 60 dB below the passband.
- Optionally cross-check with `scipy.signal.freqz(h, fs=fs)`.

## Milestone 6: connect the C++ modules in `main.cpp` (1 h)

### 1. Objective

Make `main.cpp` run the whole pipeline from the command line.

### 2. Motivation

Separately tested modules only become a product when connected. `main.cpp`
should only orchestrate, so every module stays reusable and testable.

### 3. Theory

`int main(int argc, char* argv[])` receives the command line: `argc` is the
number of words and `argv[i]` the words as C strings (`argv[0]` is the program
name). Conventions: print errors to `std::cerr` and return a non-zero exit code
on failure so scripts can detect it.

Data flow: `int16_t` samples -> `double` (`/ 32768.0`) -> filter -> `double` ->
round and clamp -> `int16_t` -> file.

### 4. Tool choices

Plain `argc`/`argv` is enough for three arguments; argument-parsing libraries
add dependencies without teaching much. Reading the coefficients can use
`std::ifstream` with `>>` into a `double`. Decide whether that belongs in a
small class of its own, such as `CCoefficientReader` (same naming style as the
Python `CCoefficientLoader`), or as part of `CFIRFilter`; keep one topic per
class.

### 5. Connection

All C++ modules meet here. Its output `filtered.wav` is the input of the Python
visualization.

### 6. Implementation tasks

1. Parse `input.wav coefficients.csv output.wav`; print usage when the
   argument count is wrong.
2. Read the audio, read the coefficients, filter, convert, write.
3. Stop with a clear message at the first failure.
4. Make sure the Makefile links all objects.

### 7. Hints

- Remove the temporary printing you added in earlier milestones.
- Write small helper functions in the module that owns the topic (for example,
  sample conversion), not in `main.cpp`.
- Keep `main()` short enough to read like a list of steps.

### 8. Verification

```sh
make
./build/audio_dsp data/noisy.wav data/lowpass_coeffs.csv data/filtered.wav
afinfo data/filtered.wav
afplay data/noisy.wav
afplay data/filtered.wav
```

The filtered file must have the same sampling frequency and number of samples,
and the high-pitched tone should be gone or much quieter. Also run with wrong
arguments and a missing file and check the messages and exit codes.

## Milestone 7: visualize signals with Python (2 h)

### 1. Objective

Build the `audiodsp` package and `scripts/visualize.py` to compare the original
and filtered audio in time and frequency, together with the filter's response.

### 2. Motivation

Listening is subjective. Plots show how much each frequency was removed and
how the waveform changed.

### 3. Theory

- **Time axis:** `t = n / fs` seconds for sample `n`.
- **Spectrum:** the Discrete Fourier Transform (DFT) splits a signal of `N`
  samples into `N` frequency components; the FFT is its fast algorithm. For real
  signals, `numpy.fft.rfft` returns the non-negative frequencies. Bin `k`
  corresponds to the frequency `f_k = k * fs / N` Hz. Magnitude in dB:
  `20 * log10(|X[k]|)`.
- **Window:** multiplying the signal by a smooth window (for example
  `numpy.hanning(N)`) before the FFT reduces "leakage", the smearing of a tone
  over neighboring bins.
- **Filter response:** the response of `h` is its FFT, zero-padded to a longer
  length (or `scipy.signal.freqz`).
- **Expected result:** a spike at 440 Hz in both spectra, a spike at 5 kHz only
  in the original, and the response curve falling to the stopband level there.

The FFT algorithm itself is not implemented by hand; use NumPy's.

### 4. Tool choices

| Tool | What it is and why here |
| --- | --- |
| NumPy | Fast numeric arrays and FFT; the standard base of scientific Python. |
| Matplotlib | Plotting library; produces figures on screen or PNG files. |
| `wave` module | Python's built-in WAV reader; a second, independent implementation to compare with your C++ reader. |
| OOP package | Classes in separate modules keep topics apart: loading, plotting, checking. Matches the C++ structure. |

### 5. Connection

Python reads `noisy.wav`, `filtered.wav` and the coefficient file, produced by
Milestones 2 to 6. It does not call C++ code.

### 6. Implementation tasks

Implement one class per module in `scripts/audiodsp/`:

| Module (class) | Topic |
| --- | --- |
| `CWavLoader` | read a WAV into a NumPy array and `fs` |
| `CCoefficientLoader` | read the coefficient text file |
| `CTimeDomainPlotter` | original and filtered waveforms versus time |
| `CSpectrumPlotter` | spectra and filter response in dB versus Hz |

Then make `visualize.py` take three file paths, create the objects, and show the
figures or save them to `data/*.png`. Run from the repository root:

```sh
source .venv/bin/activate
python3 scripts/visualize.py data/noisy.wav data/filtered.wav data/lowpass_coeffs.csv
```

### 7. Hints

- A class in Python: `__init__(self, ...)` is the constructor, `self` the
  instance. Keep data as attributes, and give each class a small public
  interface.
- Import across the package with `from audiodsp.CWavLoader import CWavLoader`;
  this works because `scripts/` is where Python starts looking when you run
  `scripts/visualize.py`.
- `wave.open(...).readframes(n)` returns bytes; `numpy.frombuffer(..., dtype="<i2")`
  turns them into 16-bit integers.
- Zoom the time plot (for example first 20 ms) or the waveform will look like a
  filled block.
- Use `plt.semilogx` or limit the frequency axis to 0 .. `fs / 2` only.

### 8. Verification

- Time axis length in seconds matches `afinfo`.
- The original spectrum shows peaks at 440 Hz and 5 kHz; the filtered one has
  the 5 kHz peak greatly reduced.
- The response curve matches pyFDA's plot.
- The filtered waveform appears slightly later than the original by about
  `(M - 1) / 2 / fs` seconds.

## Milestone 8: test and review the pipeline (2 h)

### 1. Objective

Show that the whole pipeline is correct, robust and understood, then clean up
and document it.

### 2. Motivation

"It seems to work" is not proof. A reference computed independently in Python
can confirm that the C++ code does what the mathematics says.

### 3. Theory

Two correct implementations of the same maths can differ only by rounding. The
C++ output is rounded to `int16_t`, so expect at most **1 LSB** (one integer
step) difference from a floating-point reference. A larger difference means a
bug: wrong coefficient order, off-by-one at the edge, missing clamp, or a
wrong sampling frequency.

### 4. Tool choices

NumPy's `numpy.convolve(x, h)[:len(x)]` is an independent reference for the
same zero-start convolution. A test framework (Catch2, GoogleTest) is not used:
simple commands and a checker class keep the setup small. A `make test` target
is an optional exercise.

### 5. Connection

This milestone touches everything: C++ modules, Makefile, coefficient file and
Python tools. Implement `CPipelineChecker` in `scripts/audiodsp/` to automate
the comparison.

### 6. Implementation tasks

1. Implement `CPipelineChecker`: load the original, the C++ output and the
   coefficients, compute the NumPy reference, report the maximum absolute
   difference and a pass/fail message.
2. Test edge cases: empty `data` chunk, a file shorter than `M`, stereo or 8-bit
   input, missing files, a very loud input that must be clamped.
3. Run a clean build with warnings: `make clean && make`. Fix every warning.
4. Review: does each class have one responsibility? Is anything public that
   should be private? Does every file have its header block, and is each class
   file named `C...`?
5. Update this README with the commands you actually used and what you
   learned.

### 7. Hints

- Compare a short slice first, then the whole file.
- Differences only at the beginning point to edge handling; differences
  everywhere point to the coefficients.
- Write down every bug you found and how you recognized it.

### 8. Verification

```sh
make clean && make
./build/audio_dsp data/noisy.wav data/lowpass_coeffs.csv data/filtered.wav
python3 scripts/visualize.py data/noisy.wav data/filtered.wav data/lowpass_coeffs.csv
```

The checker reports a maximum difference of at most 1, all edge cases fail
cleanly with a message, and the build produces no warnings.

## Simpler alternatives if time runs short

| Simplification | Limitation |
| --- | --- |
| Assume the 44-byte canonical WAV header (after validating it) | Files with extra chunks are rejected. |
| Use `scipy.signal.firwin` instead of pyFDA | Less visual inspection; same coefficients. |
| Hard-code the coefficient file name in `main.cpp` | Less flexible, easier to start. |
| Skip the `CPipelineChecker` class and compare with a short script | Less structured, not reusable. |

## Out of scope (until the essentials are complete)

IIR and adaptive filters, real-time or streaming processing, GUIs, compressed
audio formats, stereo, and hand-written FFTs.

## License

See [LICENSE](LICENSE).
