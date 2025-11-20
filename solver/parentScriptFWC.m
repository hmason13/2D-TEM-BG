%% Description
% This is the first parent script for the project. This shows the effect of
% both diffusivity structure and lateral buoyancy flux on the results. Plots
% are made and exported here.

%% Initialization
% Solver loop init
kTypes = ["constantLarge", "constantSmall", ...
  "decaying", "sicDependent", "sicDependentShifted"];
bSizes = [0, 6e-6]; % nj=2, m2 / s3, max through lateral boundary
iceConcentrations = 0.6:0.05:1;
% iceConcentrations = 0:0.1:1;

ni = length(iceConcentrations);
nj = length(iceConcentrations);

% fwcGrid 1st dim (sicSummer, sicWinter, fwc)
fwcGrid = zeros(4,length(iceConcentrations),length(iceConcentrations));

% Figure init
set(0,"defaultAxesFontName","Dejavu Serif")
set(0,"defaultTextFontName","Dejavu Serif")
set(0,"defaultAxesFontSize",16)
set(0,"defaultTextFontSize",16)

% figure(1);
% fig = tiledlayout(ni,nj);

%% Main loop
for i = 1:ni
  for j = 1:nj

    % prep solver
    sicSummer = iceConcentrations(i);
    sicWinter  = iceConcentrations(j);
    diffusivityType = "constantSmall"; % diffusivity type
    bFluxMaximum = bSizes(1); % zero boundary buoyancy flux

    % run solver
    run("mainSolver2D.m")

    % Calculate QGPV gradient
    % qgpvXGrid = isopycnalCoords(2:end,:,1)/1000; % km
    % qgpvZGrid = 0.5*(isopycnalCoords(1:end-1,:,2)+isopycnalCoords(2:end,:,2));
    % slopeDifference = isopycnalSlopes(1:end-1,:)-isopycnalSlopes(2:end,:);
    % heightDifference = isopycnalCoords(1:end-1,:,2)-isopycnalCoords(2:end,:,2);
    % qgpv = -f0*slopeDifference./heightDifference;

    % Calculate freshwater volume in meters cubed, then convert
    % 1) integrate down to isopycnal @ 10m depth at boundary (saltFrac=1)
    saltFrac = 1.0;
    fwc = 0;
    depthIndex = 2; % note that first isopycnal starts at 0m depth
    for ri = 1:nSteps
      fwc = fwc + (-isopycnalCoords(depthIndex,ri,2) ... % z at index ri
                    *isopycnalCoords(depthIndex,ri,1) ... % r at index ri
                    *dr*(2*pi)); % cell width
    end
    fwcGrid(3,i,j) = fwc * saltFrac / 1.0e9; % from m3 to km3

    % 2) integrate down to halocline @ 100m(?) depth at boundary (saltFrac=5/34)
    % saltFrac = deltaS/S_ref = 5/34, eq31 MST16
    saltFrac = 5.0/34;
    fwc = 0;
    depthIndex = 11; % note that first isopycnal starts at 0m depth
    for ri = 1:nSteps
      fwc = fwc + (-isopycnalCoords(depthIndex,ri,2) ... % z at index ri
                    *isopycnalCoords(depthIndex,ri,1) ... % r at index ri
                    *dr*(2*pi)); % cell width
    end
    fwcGrid(4,i,j) = fwc * saltFrac / 1.0e9; % from m3 to km3

    fwcGrid(1,i,j) = sicSummer; % add SIC labels for each FW value
    fwcGrid(2,i,j) = sicWinter;
    
    if sicSummer > sicWinter
      fwcGrid(3,i,j) = nan; % nan out unphysical parameter space
      fwcGrid(4,i,j) = nan;
    end

    %% Two demonstrative section plots
    targetCW = [0.9, 0.6];
    targetCS = [0.6];

    if ismember(sicSummer,targetCS) && ismember(sicWinter,targetCW)
      figure(3);
      clf(3);
      hold on

      % Add density contours to sections
      for n = 1:2:numIsopycnals
        rVals = isopycnalCoords(n,:,1);
        rValsKM = rVals ./ 1000;
        zVals = isopycnalCoords(n,:,2);
        plot(rValsKM,zVals,Color="black",LineWidth=1.5);
      end

      % Format sections
      grid on
      ylim([-200 0])
      xlim([0 600])
      cax.LineWidth = 1.5;
      cax.GridLineWidth = 1.5;

      % add labels to plot
      formattedTitle = sprintf("cw = %d, cs = %d",100*sicWinter,100*sicSummer);
      xlabel("Across channel distance (km)");
      ylabel("Depth (m)")

      % save without title
      saveString1 = string(100*sicWinter);
      saveString2 = string(100*sicSummer);
      projLoc = "/Users/hassan/Documents/2D-TEM-BG/";
      saveTitle = "plots/exDensitySection_cwcs-"+saveString1+saveString2+".pdf";
      exportgraphics(figure(3),projLoc+saveTitle,ContentType="image")

      % save with title
      title(formattedTitle);
      saveTitle = "plots/exDensitySection_cwcs-"+saveString1+saveString2+"_wTitle.pdf";
      exportgraphics(figure(3),projLoc+saveTitle,ContentType="image")
      
      hold off
    end

  end
end

%% Finalize Isopycnal Section Figure
% % colorbar
% cbar = colorbar;
% cbar.Layout.Tile = "east";
% 
% % parent figure attributes
% fig.TileSpacing = "compact";
% fig.Padding = "loose";
% xlabel(fig,"Across gyre distance (km)", ...
%   "FontSize",20, ...
%   "FontName","Dejavu Serif");
% ylabel(fig,"Depth (m)", ...
%   "FontSize",20, ...
%   "FontName","Dejavu Serif");
% 
% hold off
% 
% projLoc = "/Users/hassan/Documents/2D-TEM-BG/";
% exportgraphics(figure(1),projLoc+"plots/fwcSections.pdf",ContentType="image")
% exportgraphics(fig,projLoc+"plots/holdtitleVector.pdf",ContentType="vector")

%% Finalize Heatmap Figure
% Construct fwc heatmap plot
figure(2)
fwcGridScaled = ones(size(fwcGrid));
fwcGridScaled(3,:,:) = fwcGrid(3,:,:) / 1e3; % formatting, factor in CellLabelFormat
fig2 = heatmap(squeeze(fwcGridScaled(3,:,:))', ...
  "FontName","Dejavu Serif", ...
  "FontSize",20, ...
  "yLabel","Winter SIC", ...
  "xLabel","Summer SIC", ...
  "GridVisible","off", ...
  "MissingDataColor","w", ...
  "MissingDataLabel", " ", ...
  "ColorbarVisible","off", ...
  "CellLabelFormat", "%.0f,000 km^{-3}", ...
  "ColorLimits", [11,65]);

% Format table labels
xlabs = cell(1,length(iceConcentrations));
ylabs = cell(1,length(iceConcentrations));
for i = 1:length(xlabs)
  ylabs{i} = sprintf("%d%%",100*iceConcentrations(i));
  xlabs{i} = sprintf("%d%%",100*iceConcentrations(i));
end
fig2.XDisplayLabels = xlabs;
fig2.YDisplayLabels = ylabs;

% Save figure
projLoc = "/Users/hassan/Documents/2D-TEM-BG/";
saveTitle = "plots/fwcHeatmap"+diffusivityType+".pdf";
exportgraphics(figure(2),projLoc+saveTitle,ContentType="image")

% Save figure with a figure title
fig2.Title = "Freshwater Volume:    \kappa = "+diffusivityType;
if diffusivityType == "sicDependentShifted"
  fig2.Title = "Freshwater Volume, modulated eddies";
elseif diffusivityType == "constantSmall"
  fig2.Title = "Freshwater Volume, independent eddies";
end
saveTitle = "plots/fwcHeatmap"+diffusivityType+"wTitle.pdf";
exportgraphics(figure(2),projLoc+saveTitle,ContentType="image")
% exportgraphics(figure(2),projLoc+saveTitle,ContentType="vector")

