# 2D-TEM-BG

This repository contains the scripts to solve a particular 2D TEM construction and plot its solutions.

### Freshwater Content

This project calculates individual model realizations in mainSolver2D.m. The SIC parameters
are looped over in parentScriptFWC_lineplot.m, which calls mainSolver2D once for each parameter tuple.
The results are saved as matlab arrays and loaded by the plotting scripts plotDensitySections, plotFWCHeatMap,
and plotFWCvTime, which make the project figures. parentScriptFWC_lineplot must be run once for each
choice of diffusivity function.

The script parentScriptFWC immediately plots results instead of saving, serving as a sandbox of sorts.
