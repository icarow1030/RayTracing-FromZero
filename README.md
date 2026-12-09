# C++ Path Tracer

[![CI](https://github.com/icarow1030/RayTracing-FromZero/actions/workflows/ci.yml/badge.svg)](https://github.com/icarow1030/RayTracing-FromZero/actions/workflows/ci.yml)

A physically-based ray tracer built from scratch in standard C++. 

This project is a CPU-based rendering engine that simulates the physical behavior of light, including accurate reflections, refractions, and depth of field. It was developed without the use of external graphical APIs (like OpenGL or DirectX), relying entirely on custom vector mathematics and ray-geometry intersection algorithms.

![Render Preview](https://github.com/icarow1030/RayTracing-FromZero/blob/main/assets/output.png)
*Rendered at 1080p with 100 samples per pixel and a recursion depth of 50.*

## Features

*   **Core Ray Tracing:** Implementation of ray-sphere intersections, surface normal calculations, and recursive light scattering.
*   **Physically Based Materials:**
    *   **Lambertian (Diffuse):** Simulates matte surfaces with accurate color bleeding and random light scattering.
    *   **Metal:** Simulates reflective surfaces with a controllable "fuzziness" parameter for polished or brushed metal looks.
    *   **Dielectric (Glass):** Simulates transparent materials using Snell's Law for refraction, handling Total Internal Reflection, and employing the Schlick approximation for view-dependent reflectivity.
*   **Virtual Camera System:** 
    *   Adjustable Field of View (FOV).
    *   Simulated physical lens with Defocus Blur (Depth of Field).
*   **Anti-Aliasing:** Multisampling per pixel for smooth edges and noise reduction.

## Architecture & Performance Bottleneck

Currently, the engine runs sequentially on the CPU. While the recursive nature of the `ray_color` function is elegant in standard C++, it presents a significant performance bottleneck. Calculating millions of rays with multiple bounces limits the engine's ability to render high-resolution images quickly. 

### Roadmap: GPU Acceleration (CUDA)
The immediate next step for this project is a complete architectural refactor to port the computational load to the GPU using **NVIDIA CUDA**. This will involve:
*   Flattening the Object-Oriented structure (removing virtual functions and v-tables) to avoid branch divergence.
*   Replacing recursive ray tracing with an iterative approach to preserve GPU stack memory.
*   Implementing parallel random number generation (cuRAND).

## Usage & Scene Configuration

The `main.cpp` file acts as your virtual photographic studio. Inside the `main()` function, you can adjust the camera settings for performance/quality and build your own custom 3D scenes.

### 1. Adjusting Render Quality
Because this engine runs sequentially on the CPU, high-resolution renders with many samples will take time. You should adjust the camera parameters according to your current needs (quick previews vs. high-quality outputs):
```cpp
camera cam;

cam.aspect_ratio      = 16.0 / 9.0;
cam.image_width       = 400; // E.g., 400 for quick previews, 1920 for full HD renders
cam.samples_per_pixel = 10;  // E.g., 10 for fast tests, 100-500+ for noise-free images
cam.max_depth         = 10;  // E.g., 10-50 for realistic light bounces
```

*   `image_width`: The horizontal resolution of the generated image.
*   `samples_per_pixel`: The number of random rays shot for each pixel. Higher values reduce noise (aliasing) but increase render time linearly.
*   `max_depth`: The maximum number of times a light ray can bounce off objects before being absorbed.

### 2. Building Your Own Scene
You can populate the `world` object with spheres and different physically-based materials. The engine supports diffuse, metallic, and glass surfaces. Here is the basic syntax to create materials and add objects to the environment:
```cpp
hittable_list world;

// 1. Create your materials
auto mat_ground = std::make_shared<lambertian>(color(0.5, 0.5, 0.5)); // Matte/Diffuse
auto mat_glass  = std::make_shared<dielectric>(1.5);                  // Refractive (Index of Refraction)
auto mat_metal  = std::make_shared<metal>(color(0.7, 0.6, 0.5), 0.0); // Reflective (color, fuzziness)

// 2. Add spheres to the world: std::make_shared<sphere>(center_point, radius, material)
// Ground (a giant sphere)
world.add(std::make_shared<sphere>(point3(0.0, -1000.0, 0.0), 1000.0, mat_ground));

// Scene Objects
world.add(std::make_shared<sphere>(point3(-1.0, 1.0, -2.0), 1.0, mat_glass));
world.add(std::make_shared<sphere>(point3( 1.0, 1.0, -2.0), 1.0, mat_metal));
```

## How to Build and Run

This project uses **CMake** (3.28+) with **CMake presets** and the **Ninja** generator. Three presets are available:

| Preset | Use it to |
|---|---|
| `debug` | Step through the code in a debugger (no optimization) |
| `release` | Render images and measure render time |
| `relwithdebinfo` | Profile (optimized, with debug symbols) |

Each preset builds into its own folder (`build/<preset>/`), so switching between them does not rebuild everything.

### Windows (Visual Studio)
Install Visual Studio 2022 with the **Desktop development with C++** workload (it includes MSVC, CMake and Ninja).

* **In the IDE:** use *File > Open > Folder* on the repository root and pick a preset from the configuration dropdown.
* **From a terminal or by double-clicking:** run `run.bat`, optionally passing a preset (default: `release`). It loads the Visual Studio environment if needed, builds, creates `images/` and runs the renderer.
```cmd
.
un.bat
.
un.bat debug
```

### Manual Build (Cross-Platform)
On Linux or macOS (or a Visual Studio developer prompt on Windows), with CMake and Ninja installed, run from the repository root:
```bash
cmake --preset release
cmake --build --preset release
mkdir -p images
./build/release/RayTracing1
```

The rendered image is saved to `images/output.png`.

## Project Layout

```
include/        Renderer headers
src/            Entry point (scene setup)
third_party/    External code (stb_image_write), not original work
.github/        CI workflow and Dependabot configuration
```
