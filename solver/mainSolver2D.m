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
maxDepth = -200; % meters

% integration
numIsopycnals = 40; % number of isopycnals to integrate
dr = 1; % meters; r component of integration step size
nSteps = round((maxRadius-minRadius)/dr,0);

% physical
f0 = 1e-4; % 1 / s
rho0 = 1025; % kg / m3


%% Calculate the relevant boundary data
zBoundary = linspace(minDepth,maxDepth,numIsopycnals)';
wallBFlux = calcLatBoundaryBFlux(zBoundary);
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
    isopycnalSlopes(:,rStep));

  % calculate new slope
  slopes = ((tau./f0./rho0) + boundaryPsiRes) ./ kappa;
  isopycnalSlopes(:,rStep+1) = slopes;

  % calculate new coords
  isopycnalCoords(:,rStep+1,1) = isopycnalCoords(:,rStep,1) - dr;
  isopycnalCoords(:,rStep+1,2) = isopycnalCoords(:,rStep,2) - (dr*slopes);

end


%% Plot results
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
fontsize(16,"points")

% plot surface stress
figure(2)
plot(rVals,calcSurfaceStress(isopycnalCoords(1,:,1),maxRadius,minRadius), ...
  LineWidth=2);
title("Wind stress")
ylabel("Stress (N m-2)")
xlabel("Across gyre distance (m)")
fontsize(16,"points")

% plot boundary buoyancy flux
figure(3)
plot(wallBFlux,zBoundary,LineWidth=2)
title("Buoyancy flux through lateral boundary")
ylabel("Depth (m)")
xlabel("Buoyancy flux (m2 s-3)")
fontsize(16,"points")

% plot boundary psiRes
figure(4)
plot(boundaryPsiRes,zBoundary,LineWidth=2)
title("PsiRes at lateral boundary")
ylabel("Depth (m)")
xlabel("PsiRes (m2 s-1)")
fontsize(16,"points")

