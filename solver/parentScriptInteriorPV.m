%% Description
% This is the first parent script for the project. This shows the effect of
% both diffusivity structure and lateral buoyancy flux on the results. Plots
% are made and exported here.

%% Initialization
% Solver loop init
kTypes = ["constantSmall", "decaying"]; % ni=2
bSizes = [0, 6e-6]; % nj=2, m2 / s3, max through lateral boundary
sicWinter = 0.9;
sicSummer = 0.5; % for the current BG surface stress regime

ni = length(kTypes);
nj = length(bSizes);

% Figure init
set(0,"defaultAxesFontName","Dejavu Serif")
set(0,"defaultTextFontName","Dejavu Serif")
set(0,"defaultAxesFontSize",16)
set(0,"defaultTextFontSize",16)

fig = tiledlayout(ni,nj);

%% Main loop
for i = 1:ni
  for j = 1:nj

    % Run solver
    diffusivityType = kTypes(i);
    bFluxMaximum = bSizes(j);
    run("mainSolver2D.m")

    % Calculate QGPV gradient
    qgpvXGrid = isopycnalCoords(2:end,:,1)/1000; % km
    qgpvZGrid = 0.5*(isopycnalCoords(1:end-1,:,2)+isopycnalCoords(2:end,:,2));
    slopeDifference = isopycnalSlopes(1:end-1,:)-isopycnalSlopes(2:end,:);
    heightDifference = isopycnalCoords(1:end-1,:,2)-isopycnalCoords(2:end,:,2);
    qgpv = -f0*slopeDifference./heightDifference;

    % Initialize plot
    cax = nexttile;
    hold on
    valMax = 1e-9;

    % Add QGPV shading to plot

    levs = linspace(-valMax,valMax,256);
    [m,c] = contourf(qgpvXGrid,qgpvZGrid,qgpv,levs);
    clim([-valMax valMax]);
    c.LineStyle = "none";
    cmocean('balance');

    % s = pcolor(qgpvXGrid,qgpvZGrid,qgpv);
    % clim([-valMax valMax])
    % % s.FaceColor = "interp";
    % s.EdgeColor = "none";
    % cmocean('balance');

    % Add density contours to plot
    for n = 1:1:numIsopycnals
      rVals = isopycnalCoords(n,:,1);
      rValsKM = rVals ./ 1000;
      zVals = isopycnalCoords(n,:,2);
      plot(rValsKM,zVals,Color="black",LineWidth=1.5);
    end

    % Format plot
    grid on
    ylim([-300 0])
    xlim([300 600])
    cax.LineWidth = 1;
    cax.GridLineWidth = 1.5;
    hold off

  end
end

%% Finalize figure
% colorbar
cbar = colorbar;
cbar.Layout.Tile = "east";

% parent figure attributes
fig.TileSpacing = "compact";
fig.Padding = "loose";
xlabel(fig,"Across gyre distance (km)", ...
  "FontSize",20, ...
  "FontName","Dejavu Serif");
ylabel(fig,"Depth (m)", ...
  "FontSize",20, ...
  "FontName","Dejavu Serif");

ax1 = nexttile(1);
set(ax1,"xTickLabels",[])
title("Constant \kappa, No boundary flux", ...
  "FontWeight","normal")

ax2 = nexttile(2);
set(ax2,"xTickLabels",[])
set(ax2,"yTickLabels",[])
title("Constant \kappa, Strong boundary flux", ...
  "FontWeight","normal")

ax3 = nexttile(3);
title("Decaying \kappa, No boundary flux", ...
  "FontWeight","normal")

ax4 = nexttile(4);
set(ax4,"yTickLabels",[])
title("Decaying \kappa, Strong boundary flux", ...
  "FontWeight","normal")

projLoc = "/Users/hassan/Documents/2D-TEM-BG/";
exportgraphics(fig,projLoc+"plots/qgpvSectionsPrelm.pdf",ContentType="image")
% exportgraphics(fig,projLoc+"plots/proofOfConceptVector.pdf",ContentType="vector")