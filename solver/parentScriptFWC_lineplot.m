%% Description
% This is the first parent script for the project. This shows the effect of
% both diffusivity structure and lateral buoyancy flux on the results. Plots
% are made and exported here.

%% Initialization
% Solver loop init
kTypes = ["constantLarge", "constantSmall", ...
  "decaying", "sicDependent", "sicDependentShifted"];
bSizes = [0, 6e-6]; % nj=2, m2 / s3, max through lateral boundary
iceConcentrations = 0:0.01:1;

ni = length(iceConcentrations);
nj = length(iceConcentrations);

% fwcGrid 1st dim (sicSummer, sicWinter, fwc)
fwcGrid = zeros(4,length(iceConcentrations),length(iceConcentrations));

% Figure init
set(0,"defaultAxesFontName","STIX Two Text")
set(0,"defaultTextFontName","STIX Two Text")
set(0,"defaultAxesFontSize",20)
set(0,"defaultTextFontSize",20)

% prep density section data storage
targetSIC = [0.6,0.9];
projLoc = "/Users/hassan/Documents/2D-TEM-BG/";

%% Main loop
for i = 1:ni
  for j = 1:nj

    % prep solver
    sicSummer = iceConcentrations(i);
    sicWinter  = iceConcentrations(j);
    diffusivityType = "sicDependentShiftedwExponential"; % diffusivity type
    bFluxMaximum = bSizes(1); % zero boundary buoyancy flux

    % run solver
    run("mainSolver2D.m")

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

    %% Save density section data
    % check if realization is target
    if (ismember(sicSummer,targetSIC) && ...
        ismember(sicWinter,targetSIC) && ...
        sicSummer == sicWinter)
      
      % save the data
      cwString = string(sicWinter);
      csString = string(sicSummer);
      saveTitle = "data/isoCoordsData-"+diffusivityType+cwString+csString+".mat";
      save(projLoc+saveTitle, "isopycnalCoords");


    end

  end
end

% Save data for line plot
% Prepare to save the fwcGrid data
% saveTitle = "data/fwcGridData-"+diffusivityType+".mat";
saveTitle = "data/fwcGridData-100depthscale"+diffusivityType+".mat";
save(projLoc + saveTitle, 'fwcGrid');


