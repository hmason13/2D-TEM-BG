%% Make and finalize density section plot

%% Initialization
% initialize figure
demoSectionFig = tiledlayout(1,3);
clf(demoSectionFig);
set(0,"defaultAxesFontName","STIX Two Text")
set(0,"defaultTextFontName","STIX Two Text")
set(0,"defaultAxesFontSize",20)
set(0,"defaultTextFontSize",20)

% initialize other relevant values
numIsopycnals = 11;
projLoc = "/Users/hassan/Documents/2D-TEM-BG/";
% kTypes2 = ["constantSmall","decaying","sicDependentShifted"];
% tileTitles = ["K_{constant}","K_{decay}","K_{ice-aware}"];

% for testingbranch
kTypes2 = ["sicDependentShiftedwExponential","decaying","sicDependentShifted"];
tileTitles = ["K_{ice-aware-2}","K_{decay}","K_{ice-aware}"];

%% Loop over tiles
% loop over each tile
for i = 1:3
  
  % load data
  diffType = kTypes2(i);
  isoCoords1 = load(projLoc+"data/isoCoordsData-"+diffType+"0.60.6.mat").isopycnalCoords;
  isoCoords2 = load(projLoc+"data/isoCoordsData-"+diffType+"0.90.9.mat").isopycnalCoords;

  % prep tile
  cax = nexttile;
  hold on;

  % plot low sic contours
  for n = 1:2:numIsopycnals
    rVals = isoCoords1(n,:,1);
    rValsKM = rVals ./ 1000;
    zVals = isoCoords1(n,:,2);
    lowsicLine = plot(rValsKM,zVals,Color="blue",LineWidth=2.0);
  end

  % plot high sic contours
  for n = 1:2:numIsopycnals
    rVals = isoCoords2(n,:,1);
    rValsKM = rVals ./ 1000;
    zVals = isoCoords2(n,:,2);
    highsicLine = plot(rValsKM,zVals,Color="black",LineWidth=2.0);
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
 legend([highsicLine,lowsicLine], {"c_w=c_s=0.9","c_w=c_s=0.6"}, ...
   "Location","south")

% save fig
% saveTitle = "plots/unifiedDensitySections.pdf";
% exportgraphics(demoSectionFig,projLoc+saveTitle,ContentType="image");

% for testingbranch
saveTitle = "plots/unifiedDensitySectionstestingbranch-100depthscale.pdf";
exportgraphics(demoSectionFig,projLoc+saveTitle,ContentType="image");

