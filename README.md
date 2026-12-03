# FeForce

A basic rasterizer and 3D graphics engine written in Verilog for the **Terasic DE1-SoC FPGA**. 

<img width="370" height="270" alt="IMG_4242" src="https://github.com/tandr3w/feforce/blob/main/tools/assets/IMG_4242.jpg" />

## Features

* Triangle rasterization.
* Loading and rendering triangles and vertices from memory.
* Texture mapping based on the texture loaded in memory.
* Configurable directional (diffuse) lighting.
* Vertex projections and transformations across all axes.
* Depth buffering, back-face culling, and near-plane clipping.
* Output @ 60FPS on 640x480 VGA output (the internal logic is in 320x240, which is upscaled 2x).

## Usage

Open the project in Quartus using `feforce.qpf`. Python scripts are provided in `tools/` for loading .obj files and textures and converting them into `.mif` files that will be initialized in memory during compilation. The entry point is `top.v`.

## Controls

Press KEY[0] for reset.

| Key / Indicator | Function |
| :---: | --- |
| `W` / `S` | Move object up / down |
| `A` / `D` | Move object left / right |
| `Q` / `E` | Move object away from / towards camera |
| `I` / `K` | Rotate around X-axis |
| `J` / `L` | Rotate around Y-axis |
| `U` | Rotate around Z-axis |
| `G` | Toggle between object and light rotation |
| `O` | Cycle through objects |
| `T` | Cycle through textures |

## Testing

There is a `sim/` and `tb/` file for use with DESim. The `sim/` file contains simplified implementations of the Quartus IP blocks to be used in simulation only. ModelSim testbenches can be found in `ModelSim/`. Simply run `do testbench.tcl` in the subfolder for the module you wish to test.
