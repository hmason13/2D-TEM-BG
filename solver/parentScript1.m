%% Description
% This is the first parent script for the project. This shows the effect of
% both diffusivity structure and lateral buoyancy flux on the results. Plots
% are made and exported here.

%% Initialization
% Solver loop init
kTypes = ["constant", "decaying"]; % ni=2
bSizes = [0, 6e-3]; % nj=2, m2 / s3, max through lateral boundary

ni = length(kTypes);
nj = length(bSizes);

% Figure init
set(0,"defaultAxesFontName","Dejavu Serif")
set(0,"defaultTextFontName","Dejavu Serif")
set(0,"defaultAxesFontSize",12)
set(0,"defaultTextFontSize",12)

figure(1)
tiledlayout(ni,nj)

%% Main loop
for i = 1:ni
  for j = 1:nj

    % Run solver
    diffusivityType = kTypes(i);
    bFluxMaximum = bSizes(j);
    run(mainSolver2D.m)

    % Add results to plot
    for n = 1:2:22
      rVals = isopycnalCoords(n,:,1);
      zVals = isopycnalCoords(n,:,2);
      plot(rVals,zVals,Color="black",LineWidth=2.0);
      hold on
    end
    hold off
    title("Density section")
    ylabel("Depth (m)")
    xlabel("Across gyre distance (m)")
    grid on
    nexttile

  end
end

%% Finalize figure
exportgraphics(figure(1),"../plots/proofOfConcept.pdf",ContentType="vector")