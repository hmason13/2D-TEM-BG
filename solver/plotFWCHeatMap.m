%% Make and finalize fwc heatmap plot

%% Initialize figure
heatmapFigure = tiledlayout(1,2);
clf(heatmapFigure);

% initialize other relevant values
numIsopycnals = 11;
projLoc = "/Users/hassan/Documents/2D-TEM-BG/";
kTypes2 = ["decaying","sicDependentShiftedDecaying"];
tileTitles = ["K_{decay}","K_{ice-aware}"];

% sic values desired for heatmap
indices = 61:5:101;

% format parent figure
set(0,"defaultAxesFontName","STIX Two Text")
set(0,"defaultTextFontName","STIX Two Text")
set(0,"defaultAxesFontSize",20)
set(0,"defaultTextFontSize",20)


%% Loop over tiles
for i = 1:2
  cax = nexttile;
  
  % load data
  diffType = kTypes2(i);
  fwcGrid = load(projLoc+"data/fwcGridData-"+diffType+".mat").fwcGrid;
  
  % make heatmap plot
  % fwcGrid(3 for calc, fwcGrid(4 for deep calc
  % hmap = heatmap(squeeze(fwcGrid(4,indices,indices)/1e3)', ... % 1e3 for units
  % ...
  % "FontName","Dejavu Serif", ...
  % "FontSize",16, ...
  % "yLabel","Winter SIC", ...
  % "xLabel","Summer SIC", ...
  % "GridVisible","off", ...
  % "MissingDataColor","w", ...
  % "MissingDataLabel", " ", ...
  % "ColorbarVisible","off", ...
  % "CellLabelFormat", "%.0f,000 km^{-3}", ...
  % "ColorLimits", [15,25]);
  
  % make imagesc version
  % 3 for shallow calculation, 4 for deep calculation
  % 1e3 for units
  plotData = squeeze(fwcGrid(4,indices,indices)/1e3)';
  imsc = imagesc(cax, plotData);
  title(tileTitles(i));
  colormap(cax,"sky");

  % flip axis
  cax.XDir = "reverse";
  cax.YDir = "reverse";

  % highlight the cell defining F2 section
  hlIndexJ = 2; % row
  hlIndexI = 3; % column
  rectangle("Position", [hlIndexI-0.5, hlIndexJ-0.5, 1, 1], ...
    "EdgeColor", "r", "lineWidth", 2);

  % colorbar limits
  cmin3 = 11; cmax3 = 60;
  cmin4 = 16.5; cmax4 = 27.5;
  clim([cmin4,cmax4]);

  % make nans white via transparency
  mask = isnan(plotData);
  imsc.AlphaData = ~mask;
  cax.Color = [1 1 1];

  % ax ticks
  xticks(1:2:9)
  xticklabels(string(indices(1:2:end)-1)+"%")

  % ax specific formatting
  if i==1
    yticks(1:2:9)
    yticklabels(string(indices(1:2:end)-1)+"%")
  else
    yticks(1:2:9)
    yticklabels({})
  end

end

%% Parent figure formatting
cbar = colorbar;
cbar.Layout.Tile = "east";
cbar.Label.String = "Freshwater Content (km^3)";
cbar.Label.FontSize = 20;
cbar.Label.FontName = "STIX Two Text";

heatmapFigure.TileSpacing = "compact";

xlabel(heatmapFigure,"Summer SIC", ...
  "FontSize", 20, ...
  "FontName", "STIX Two Text");
ylabel(heatmapFigure,"Winter SIC", ...
  "FontSize", 20, ...
  "FontName", "STIX Two Text");

%% Save figure
saveTitle = "finalFigs/unifiedHeatmapsFWCAugust31.pdf";
% exportgraphics(heatmapFigure,projLoc+saveTitle,ContentType="image");