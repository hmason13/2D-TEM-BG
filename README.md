# 2D-TEM-BG

This repository contains the scripts to solve a particular 2D TEM construction and plot its solutions.

### Freshwater Content

This project calculates individual model realizations in mainSolver2D_lineplot.m. The SIC parameters
are looped over in parentScriptFWC.m, which calls mainSolver2D_lineplot once for each parameter tuple.
The results are saved as matlab arrays and loaded by the plotting scripts plotDensitySections, plotFWCHeatMap,
and plotFWCvTime, which make the project figures.

The script mainSolver2D immediately plots results instead of saving, serving as a sandbox of sorts.
