# MatFlood

MatFlood is a MATLAB toolbox for static flood-depth simulation. It implements a hydrologically connected bathtub method and supports spatially uniform or spatially varying flood-water levels. It can also apply uniform or spatially varying reduction factors to estimate inundation depth and extent.

## Features

- Simulate flooding with a spatially uniform water level
- Interpolate a spatially varying water level from point observations
- Account for hydrological connections to a main water body
- Apply uniform or spatially varying reduction factors
- Identify coastlines and calculate distances from the coast
- Plot terrain and flood-depth results using the included colormaps

## Requirements

- MATLAB
- MATLAB Image Processing Toolbox (image resizing and boundary/connectivity operations)
- Some example workflows call Mapping Toolbox functions such as `distance`

This repository does not include a MATLAB dependency manifest or a DEM dataset.

## Getting started

Clone the repository and add its files to the MATLAB path:

```bash
git clone https://github.com/SajeewanUCF/MatFlood.git
cd MatFlood
```

In MATLAB:

```matlab
addpath(genpath(pwd))
```

Prepare three equally sized grids:

- `lon` — longitude coordinates
- `lat` — latitude coordinates
- `z` — elevation in meters (the examples use positive elevations for land and zero/negative elevations for water)

Also provide `wb`, a `[longitude, latitude]` point located in the main sea, lake, or river body. The example script expects a `DEM.mat` file containing `lon`, `lat`, and `z`; you must provide this file yourself.

## Simulate flooding

Use `MatFlood_StaticFlooding` as the main entry point:

```matlab
[SF, fwl, L] = MatFlood_StaticFlooding(lon, lat, z, wl, wb);
```

### Uniform water level

Pass a scalar water level:

```matlab
wl = 1.4;
[SF, fwl, L] = MatFlood_StaticFlooding(lon, lat, z, wl, wb);
```

### Spatially varying water level

Pass one `[longitude, latitude, water_level]` observation per row:

```matlab
wl = [-71.0233 42.3470 1.70;
      -71.0285 42.3317 1.25;
      -71.0342 42.3128 1.25];

[SF, fwl, L] = MatFlood_StaticFlooding(lon, lat, z, wl, wb);
```

For multiple observations, `spat_var_wl` interpolates a spatial water-level field. If no correlation length is supplied to that function, it calls `find_opt_L` to select one.

### Results

The returned `SF` structure includes:

- `SF.FloodDepth` — flooded depth on newly inundated land; the original water body is excluded
- `SF.FloodDepthAndSea` — flooded depth including the connected main water body
- `SF.wb` — the water-body reference point

## Run the examples

`Example_MatFlood.m` demonstrates uniform and spatially varying water levels, plots the terrain and resulting flood depths, and saves the spatially varying result to `Flood_depth_Boston.mat`.

```matlab
run('Example_MatFlood.m')
```

It expects a `DEM.mat` file in the current folder containing `lon`, `lat`, and `z`.

`Example_MatFlood_Reduction_Factor.m` demonstrates reduction-factor calibration using high-water marks and spatially varying reduction factors. Run the first example before this one because it loads `Flood_depth_Boston.mat`.

```matlab
run('Example_MatFlood_Reduction_Factor.m')
```

## Apply reduction factors

A single value applies a spatially uniform reduction factor:

```matlab
[SF_reduced, rfgrid] = red_fac(SF, 0.001);
```

For spatially varying factors, supply `[longitude, latitude, reduction_factor]` rows:

```matlab
rf = [-71.0514 42.3409 -0.00018;
      -71.0475 42.3214  0.00120;
      -71.0397 42.3494  0.00200];

[SF_reduced, rfgrid] = red_fac(SF, rf);
```

`SF_reduced.FloodDepthRF` contains the resulting flood-depth grid. When testing several factors against the same simulation, pass the cached calculation returned in `SF_reduced.prevcalc` to subsequent calls:

```matlab
[SF_reduced, rfgrid] = red_fac(SF, rf, SF_reduced.prevcalc);
```

## Main files

- `MatFlood_StaticFlooding.m` — high-level simulation function
- `StaticFlooding.m` — connected static inundation calculation
- `spat_var_wl.m` — spatial water-level interpolation
- `red_fac.m` and `red_fac_appl.m` — reduction-factor workflow
- `red_fac_grid.m` and `red_fac_grid_FOL.m` — spatial reduction-factor interpolation
- `find_opt_L.m` — interpolation-length search
- `find_coastline.m`, `bwboundaries_SFM.m`, and `calc_distance.m` — coastline and connected-region helpers
- `ll2utm.m` and `lldistkm.m` — coordinate utilities
- `TerrainColorMap.mat` and `FloodColorMap.mat` — example plotting colormaps

## License

No license file is included in this repository. Check with the maintainers before using or redistributing the code.
