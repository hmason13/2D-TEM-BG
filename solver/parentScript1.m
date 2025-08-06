%% Description
% This is the first parent script for the project. This shows the effect of
% both diffusivity structure and lateral buoyancy flux on the results. Plots
% are made and exported here.

%% Initialization
% Solver loop init
kTypes = ["constant", "decaying"]; % ni=2
bSizes = [0, 6e-6]; % nj=2, m2 / s3, max through lateral boundary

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

    % Add results to plot
    cax = nexttile;
    for n = 1:2:22
      rVals = isopycnalCoords(n,:,1);
      rValsKM = rVals ./ 1000;
      zVals = isopycnalCoords(n,:,2);
      plot(rValsKM,zVals,Color="black",LineWidth=2.0);
      ylim([-400 0])
      cax.LineWidth = 1;
      cax.GridLineWidth = 1.5;
      hold on
    end
    hold off
    title("Density section")
    grid on

  end
end

%% Finalize figure
fig.TileSpacing = "compact";
fig.Padding = "compact";
xlabel(fig,"Across gyre distance (km)", ...
  "FontSize",20, ...
  "FontName","Dejavu Serif");
ylabel(fig,"Depth (m)", ...
  "FontSize",20, ...
  "FontName","Dejavu Serif");

ax1 = nexttile(1);
set(ax1,"xTickLabels",[])
title("Constant diffusivity, No boundary flux", ...
  "FontWeight","normal")

ax2 = nexttile(2);
set(ax2,"xTickLabels",[])
set(ax2,"yTickLabels",[])
title("Constant diffusivity, Strong boundary flux", ...
  "FontWeight","normal")

ax3 = nexttile(3);
title("Decaying diffusivity, No boundary flux", ...
  "FontWeight","normal")

ax4 = nexttile(4);
set(ax4,"yTickLabels",[])
title("Decaying diffusivity, Strong boundary flux", ...
  "FontWeight","normal")

exportgraphics(fig,"../plots/proofOfConcept.pdf",ContentType="vector")