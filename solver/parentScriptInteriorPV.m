%% Description
% This is the first parent script for the project. This shows the effect of
% both diffusivity structure and lateral buoyancy flux on the results. Plots
% are made and exported here.

%% Initialization
% Solver loop init
kTypes = ["constantSmall", "decaying"]; % ni=2
bSizes = [0, 0.3e-6, 3e-6, 15e-6]; % nj=2, m2 / s3, max through lateral boundary
sicWinter = 0.9;
sicSummer = 0.5; % for the current BG surface stress regime

ni = length(kTypes);
nj = length(bSizes);

% QGPV section init
set(0,"defaultAxesFontName","Dejavu Serif")
set(0,"defaultTextFontName","Dejavu Serif")
set(0,"defaultAxesFontSize",16)
set(0,"defaultTextFontSize",16)

figure(1)
fig = tiledlayout(ni,nj);

%% Main loop
for i = 1:ni
  for j = 1:nj

    % Run solver
    diffusivityType = kTypes(i);
    bFluxMaximum = bSizes(j);
    run("mainSolver2D_QGPV.m")

    % Calculate QGPV gradient
    qgpvXGrid = isopycnalCoords(2:end,:,1)/1000; % km
    qgpvZGrid = 0.5*(isopycnalCoords(1:end-1,:,2)+isopycnalCoords(2:end,:,2));
    slopeDifference = isopycnalSlopes(1:end-1,:)-isopycnalSlopes(2:end,:);
    heightDifference = isopycnalCoords(1:end-1,:,2)-isopycnalCoords(2:end,:,2);
    qgpv = -f0*slopeDifference./heightDifference;
    qgpv = real(qgpv);

    % Initialize plot
    cax = nexttile;
    hold on
    valMax = 0.5e-9 / 1e-9 ; % scaling factor included

    % Add QGPV shading to plot

    levs = linspace(-valMax,valMax,256);
    [m,c] = contourf(qgpvXGrid,qgpvZGrid,qgpv./1e-9,levs); % scaling factor included
    clim([-valMax valMax]);
    c.LineStyle = "none";
    cmocean('curl');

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
    ylim([-400 0])
    xlim([300 600])
    cax.LineWidth = 1;
    cax.GridLineWidth = 1.5;
    hold off

  end
end

%% Finalize section figure
% colorbar
cbar = colorbar;
cbar.Layout.Tile = "east";
set(cbar,"YTick",[-0.4,-0.2,0.0,0.2,0.4])
cbar.Title.String = "  m^{-1}s^{-1}10^{-9}"; % Label includes scaling factor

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
ylabel(ax1,"Constant\it k")
title("$\tilde{B}_0 = 0.0 \times 10^{-6}$", ...
  "FontWeight","normal","Interpreter","latex")

ax2 = nexttile(2);
set(ax2,"xTickLabels",[])
set(ax2,"yTickLabels",[])
title("$\tilde{B}_0 = 0.3 \times 10^{-6}$", ...
  "FontWeight","normal","Interpreter","latex")

ax3 = nexttile(3);
set(ax3,"xTickLabels",[])
set(ax3,"yTickLabels",[])
title("$\tilde{B}_0 = 3 \times 10^{-6}$", ...
  "FontWeight","normal","Interpreter","latex")


ax4 = nexttile(4);
set(ax4,"xTickLabels",[])
set(ax4,"yTickLabels",[])
title("$\tilde{B}_0 = 15 \times 10^{-6}$", ...
  "FontWeight","normal","Interpreter","latex")

ax5 = nexttile(5);
ylabel(ax5,"Decaying\it k");

ax6 = nexttile(6);
set(ax6,"yTickLabels",[])

ax7 = nexttile(7);
set(ax7,"yTickLabels",[])

ax8 = nexttile(8);
set(ax8,"yTickLabels",[])

% Two file paths for my two systems
% projLoc = "/Users/hassan/Documents/2D-TEM-BG/";
projLoc = "/Users/hmaso/Documents/2D-TEM-BG/";
exportgraphics(fig,projLoc+"plots/qgpvSectionsFirstSet"+string(slopeExponent)+".pdf",ContentType="image")
% exportgraphics(fig,projLoc+"plots/qgpvSectionsFirstSet"+string(slopeExponent)+".pdf",ContentType="vector")

%% Figure boundary conditions
figure(4)
fig = tiledlayout("horizontal");
fig.TileSpacing = "compact";
fig.Padding = "loose";

% % plot surface stress
% nexttile
% plot(rVals,calcSurfaceStress(isopycnalCoords(1,:,1),maxRadius,minRadius), ...
%   LineWidth=2);
% title("Wind stress")
% ylabel("Stress (N m^{-2})")
% xlabel("Across gyre distance (m)")
% grid on

% plot boundary buoyancy flux
nexttile
plot(wallBFlux,zBoundary,LineWidth=2)
title("Buoyancy flux")
ylabel("Depth (m)")
xlabel("m^2 s^{-3}")
ylim([-300 0])
grid on

% plot boundary n2
nexttile
plot(wallN2,zBoundary,LineWidth=2)
title("Stratification")
xlabel("s^{-2}")
ylim([-300 0])
xlim([0 2.5e-4])
grid on

% plot boundary psiRes
nexttile
plot(boundaryPsiRes,zBoundary,LineWidth=2)
title("Residual streamfunction")
xlabel("m^2 s^{-1}")
ylim([-300 0])
xlim([-0.13 0.13])
grid on

exportgraphics(fig,projLoc+"plots/qgpvBoundaryConditions"+string(slopeExponent)+".pdf",ContentType="image")

%% Figure residual flow at outer boundary
% calculate
uGrid = zBoundary(1:end-1)+diff(zBoundary)/2;
uRes = diff(boundaryPsiRes)./diff(zBoundary);
% plot
fig = figure(5);
plot(uRes,uGrid,LineWidth=2);
title("Residual flow through outer boundary")
xlabel("m s^{-1}")
ylim([-300 0])
xlim([-0.5e-2 0.5e-2])
grid on
% save
exportgraphics(fig,projLoc+"plots/qgpvBoundaryResVel"+string(slopeExponent)+".pdf",ContentType="image")

