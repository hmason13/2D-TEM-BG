%% Make and finalize fwc heatmap plot

%% Initialize figure
heatmapFigure = tiledlayout(1,3);
clf(heatmapFigure);

% initialize other relevant values
numIsopycnals = 11;
projLoc = "/Users/hassan/Documents/2D-TEM-BG/";
kTypes2 = ["constantSmall","decaying","sicDependentShifted"];
tileTitles = ["K_{constant}","K_{decay}","K_{ice-aware}"];


%% Loop over tiles
for i = 1:3
  cax = nexttile;
  
  % load data
  diffType = kTypes2(i);
  fwcGrid = load(projLoc+"data/fwcGridData-"+diffType+".mat").fwcGrid;
  
  % sic values desired for heatmap
  indices = 61:5:101;

  % make heatmap plot
  hmap = heatmap(squeeze(fwcGrid(4,indices,indices)/1e3)', ... % 1e3 for units
  "FontName","Dejavu Serif", ...
  "FontSize",16, ...
  "yLabel","Winter SIC", ...
  "xLabel","Summer SIC", ...
  "GridVisible","off", ...
  "MissingDataColor","w", ...
  "MissingDataLabel", " ", ...
  "ColorbarVisible","off", ...
  "CellLabelFormat", "%.0f,000 km^{-3}", ...
  "ColorLimits", [15,25]);

  % more plot formatting
  title(hmap,tileTitles(i));

end

%% Parent figure formatting
% cbar = colorbar;
% cbar.Layout.Tile = "east";