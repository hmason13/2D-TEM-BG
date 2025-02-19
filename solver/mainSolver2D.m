%% Description
% This script solves the 2D TEM system as outlined in the associated paper. The most
% from MR03 is (1) the use of radial coordinates and (2) buoyancy fluxes on the lateral
% boundaries. All variables are in dimensional form with units specified.
% Many sub-components have been organized into smaller functions.
% The curve fitting package may need to be installed.

%% Parameters
% domain
maxRadius = 2e6; % meters
minRadius = maxRadius/2; % meters
minDepth = 0; % meters
maxDepth = -2000; % meters

% integration
numIsopycnals = 100; % number of isopycnals to integrate
dr = 1; % meters; r component of integration step size
nSteps = round((maxRadius-minRadius)/dr,0);

% physical
f0 = 1e-4;


%% Calculate the relevant boundary data
zBoundary = linspace(minDepth,maxDepth,numIsopycnals)';
wallBFlux = calcLatBoundaryBFlux(zBoundary);
[wallBuoy,wallN2] = calcLatBoundaryBuoy(zBoundary,minDepth,maxDepth);
boundaryPsiRes = calcLatBoundaryPsiRes(zBoundary,wallN2,wallBFlux);


%% Integrate system
% Simple explicit integrator. The price of simplicity:
% - kappa is determined by isopycnal slope of the previous step
% - kappa must not be zero, so a minimum value is employed
% ***- first order accurate?
% The more robust (and expensive!) alternative is to use Newton's method etc 
% at every integration step.

% Initialize solution variables
isopycnalCoords = zeros(numIsopycnals,nSteps+1,2);
isopycnalSlopes = zeros(numIsopycnals,nSteps+1);
isopycnalCoords(:,1,2) = zBoundary; % defines initial z coord
isopycnalCoords(:,1,1) = maxRadius; % defines initial r coord

% Main integration loop
for rStep = 1:nSteps

  % determine surface stress and kappa
  tau = calcSurfaceStress(isopycnalCoords(:,rStep,1),maxRadius,minRadius);
  kappa = calcKappa( ...
    isopycnalCoords(:,rStep,1), ...
    isopycnalCoords(:,rStep,2), ...
    isopycnalSlopes(:,rStep));

  % calculate new slope
  slopes = ((tau./f0) + boundaryPsiRes) ./ kappa;
  isopycnalSlopes(:,rStep+1) = slopes;

  % calculate new coords
  isopycnalCoords(:,rStep+1,1) = isopycnalCoords(:,rStep,1) - dr;
  isopycnalCoords(:,rStep+1,2) = isopycnalCoords(:,rStep,2) - (dr*slopes);

end


%% Plot results


