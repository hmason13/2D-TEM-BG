%% Description
% This script solves the 2D TEM system as outlined in the associated paper. The most
% from MR03 is (1) the use of radial coordinates and (2) buoyancy fluxes on the lateral
% boundaries. All variables are in dimensional form with units specified.
% Many sub-components have been organized into smaller functions.
% The curve fitting package may need to be installed.

%% Parameters
% domain
maxRadius = 6e5; % meters
minRadius = maxRadius/2; % meters
minDepth = 0; % meters
maxDepth = -400; % meters

% integration
numIsopycnals = 40; % number of isopycnals to integrate
dr = 1000.0; % meters; r component of integration step size
nSteps = round((maxRadius-minRadius)/dr,0);

% physical
f0 = 1e-4; % 1 / s
rho0 = 1025; % kg / m3

% diffusivity
diffusivityType = "constant"; % either "decaying" or "constant"
slopeExponent = 0; % 0 gives constant diffusivity, 1 gives visbeck, etc.
kRef = 1000; % coefficient everywhere (constant) or at surface** (decaying)
kMin = 100; % used for "decaying", gives deep water coefficent
% **surface coefficent = kRef+kMin
% change values other values inside calcKappa.m

% boundary buoyancy flux
bFluxMaximum = 6e-6; % m2/s3, maximum Buoyancy flux through boundary
% change other values insdie calcLatBoundaryBFlux.m

%% Calculate the relevant boundary data
zBoundary = linspace(minDepth,maxDepth,numIsopycnals)';
wallBFlux = calcLatBoundaryBFlux(zBoundary,bFluxMaximum);
[wallBuoy,wallN2] = calcLatBoundaryBuoy(zBoundary);
boundaryPsiRes = calcLatBoundaryPsiRes(zBoundary,wallN2,wallBFlux);


%% Initialize solution variables
isopycnalCoords = zeros(numIsopycnals,nSteps+1,2);
isopycnalSlopes = zeros(numIsopycnals,nSteps+1);
isopycnalCoords(:,1,2) = zBoundary; % defines initial z coord
isopycnalCoords(:,1,1) = maxRadius; % defines initial r coord


%% Integrate system
% Simple explicit integrator. The price of simplicity:
% - kappa is determined by isopycnal slope of the previous step
% - kappa must not be zero, so a minimum value is employed
% ***- first order accurate?
% The more robust (and expensive!) alternative is to use Newton's method etc 
% at every integration step.

% Main integration loop
for rStep = 1:nSteps

  % determine surface stress and kappa
  tau = calcSurfaceStress(isopycnalCoords(:,rStep,1),maxRadius,minRadius);
  kappa = calcKappa( ...
    isopycnalCoords(:,rStep,1), ...
    isopycnalCoords(:,rStep,2), ...
    isopycnalSlopes(:,rStep), ...
    diffusivityType, slopeExponent, kRef, kMin);

  % calculate new slope
  slopes = ((tau./f0./rho0) + boundaryPsiRes) ./ kappa;
  isopycnalSlopes(:,rStep+1) = slopes;

  % calculate new coords
  isopycnalCoords(:,rStep+1,1) = isopycnalCoords(:,rStep,1) - dr;
  isopycnalCoords(:,rStep+1,2) = isopycnalCoords(:,rStep,2) - (dr*slopes);

end


%% Plot results
% plot settings
set(0,"defaultAxesFontName","Dejavu Serif")
set(0,"defaultTextFontName","Dejavu Serif")
set(0,"defaultAxesFontSize",16)
set(0,"defaultTextFontSize",16)
set(0,"defaultFigureWindowStyle","docked")

% plot isopycnals
figure(1)
for n = 1:2:22
  rVals = isopycnalCoords(n,:,1);
  zVals = isopycnalCoords(n,:,2);
  plot(rVals,zVals,Color="black",LineWidth=1.5);
  hold on
end
hold off
title("Density section")
ylabel("Depth (m)")
xlabel("Across gyre distance (m)")
grid on


% figure: boundary conditions
figure(2)
tiledlayout("horizontal")
set(gcf, ...
  "PaperUnits","inches", ...
  "PaperPosition",[0.5 0.5 6 4], ...
  "PaperSize",[7 5], ...
  "PaperPositionMode","manual")

% plot surface stress
nexttile
plot(rVals,calcSurfaceStress(isopycnalCoords(1,:,1),maxRadius,minRadius), ...
  LineWidth=2);
title("Wind stress")
ylabel("Stress (N m^{-2})")
xlabel("Across gyre distance (m)")
grid on

% plot boundary buoyancy flux
nexttile
plot(wallBFlux,zBoundary,LineWidth=2)
title("Buoyancy flux through lateral boundary")
ylabel("Depth (m)")
xlabel("Buoyancy flux (m^2 s^{-3})")
grid on

% plot boundary psiRes
nexttile
plot(boundaryPsiRes,zBoundary,LineWidth=2)
title("Residual streamfunction at lateral boundary")
ylabel("Depth (m)")
xlabel("(m^2 s^{-1})")
grid on

% figName="./plots/testTiledLayout2HiRes";
% if exist(figName, "file")
%   delete(figName)
% end
% figName2="./plots/testTiledLayout2";
% if exist(figName2, "file")
%   delete(figName2)
% end
% % set(gcf,"renderer","painters")
% print(gcf,figName,"-djpeg","-r400")
% print(gcf,figName2,"-djpeg")