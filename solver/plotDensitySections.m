%% Make and finalize density section plot

%% Initialization
% initialize figure
demoSectionFig = tiledlayout(1,2);
clf(demoSectionFig);
set(0,"defaultAxesFontName","STIX Two Text")
set(0,"defaultTextFontName","STIX Two Text")
set(0,"defaultAxesFontSize",20)
set(0,"defaultTextFontSize",20)

% initialize other relevant values
numIsopycnals = 11;
projLoc = "/Users/hassan/Documents/2D-TEM-BG/";
kTypes2 = ["decaying","sicDependentShiftedDecaying"];
tileTitles = ["K_{decay}","K_{ice-aware}"];

%% Loop over tiles
% loop over each tile
for i = 1:2
  
  % load data
  diffType = kTypes2(i);
  isoCoords1 = load(projLoc+"data/isoCoordsData-"+diffType+"10.8.mat").isopycnalCoords;
  isoCoords2 = load(projLoc+"data/isoCoordsData-"+diffType+"0.60.6.mat").isopycnalCoords;

  % prep tile
  cax = nexttile;
  hold on;

  % plot low sic contours (future conditions)
  for n = 1:2:numIsopycnals
    rVals = isoCoords2(n,:,1);
    rValsKM = rVals ./ 1000;
    zVals = isoCoords2(n,:,2);
    lowsicLine = plot(rValsKM,zVals,Color="black", ...
      LineWidth=2.5, LineStyle="-.");
  end

  % plot high sic contours (current conditions)
  for n = 1:2:numIsopycnals
    rVals = isoCoords1(n,:,1);
    rValsKM = rVals ./ 1000;
    zVals = isoCoords1(n,:,2);
    highsicLine = plot(rValsKM,zVals,Color="black", ...
      LineWidth=2.5, LineStyle="-");
  end

  % format tiles
  grid on
  ylim([-200,0])
  xlim([0 600])
  cax.LineWidth = 1.5;
  cax.GridLineWidth = 0.5;
  if i ~= 1
    % tick label
    set(cax,"yTickLabel",[]);
  end

  % tile title
  title(cax,tileTitles(i));

  % end of loop
  hold off
end


%% Finalize figure

% parent figure attributes
demoSectionFig.TileSpacing = "compact";
% demoSectionFig.Padding = "loose";

% axis label
xlabel(demoSectionFig,"Across gyre distance (km)", ...
  "FontSize",20, ...
  "FontName","STIX Two Text");
ylabel(demoSectionFig,"Depth (m)", ...
  "FontSize",20, ...
  "FontName","STIX Two Text");

% legend
myLg = legend([highsicLine,lowsicLine], ...
         {" Current SICs"," Future SICs"}, "Location","south");
myLg.Box = "on";
myLg.LineWidth = 0.1; % box outline thickness
myLg.Position(4) = 1.5 * myLg.Position(4); % legend height

% save fig
saveTitle = "finalFigs/unifiedDensitySectionsAugust31.pdf";
exportgraphics(demoSectionFig,projLoc+saveTitle,ContentType="image");
