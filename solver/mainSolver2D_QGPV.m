%% Description
% This script solves the 2D TEM system as outlined in the associated paper. The most
% from MR03 is (1) the use of radial coordinates and (2) buoyancy fluxes on the lateral
% boundaries. All variables are in dimensional form with units specified.
% Many sub-components have been organized into smaller functions.
% The curve fitting package may need to be installed.

%% Parameters
% domain
maxRadius = 6e5; % meters
minRadius = 3e5; % meters Interior PV parent setting
% minRadius = 10; % meters, FWC parent setting, stop short of center
% minDepth = 0; % FWC parent setting
% maxDepth = -100; % FWC parent setting
minDepth = 0; % Interior PV parent setting
maxDepth = -300; % Interior PV parent setting

% integration
numIsopycnals = 16; % PV parent setting
% numIsopycnals = 11; % FWC parent setting
dr = 100.0; % meters; r component of integration step size
nSteps = round((maxRadius-minRadius)/dr,0);

% physical
f0 = 1e-4; % 1 / s
rho0 = 1025; % kg / m3

% diffusivity
% diffusivityType; either "decaying" or "constant", Parent parameter
slopeExponent = 1; % 0 gives gm, 1 gives visbeck, etc.
% **surface coefficent = kRef+kMin
% change values other values inside calcKappa.m

% boundary buoyancy flux
% bFluxMaximum; m2/s3, maximum Buoyancy flux through boundary, Parent param
% change other values insdie calcLatBoundaryBFlux.m

%% Calculate the relevant boundary data
zBoundary = linspace(minDepth,maxDepth,numIsopycnals)';
wallBFlux = calcLatBoundaryBFlux(zBoundary,bFluxMaximum);
[wallBuoy,wallN2,wallRho] = calcLatBoundaryBuoy(zBoundary);
boundaryPsiRes = calcLatBoundaryPsiRes(zBoundary,wallN2,wallBFlux);


%% Initialize solution variables
isopycnalCoords = zeros(numIsopycnals,nSteps+1,2);
isopycnalSlopes = zeros(numIsopycnals,nSteps+1);
% isopycnalSlopes = zeros(numIsopycnals,nSteps+1)+0.2e-3; % for slopeExponent=1 maybe?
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
  tau = calcSurfaceStress(isopycnalCoords(:,rStep,1), ...
    maxRadius,minRadius,sicSummer,sicWinter);
  kappa = calcKappa( ...
    isopycnalCoords(:,rStep,1), ...
    isopycnalCoords(:,rStep,2), ...
    isopycnalSlopes(:,rStep), ...
    diffusivityType, slopeExponent, sicWinter);

  % calculate new slope
  slopes = ((tau./f0./rho0) + boundaryPsiRes) ./ kappa;
  slopes = abs(slopes).^(1/(1+slopeExponent));
  isopycnalSlopes(:,rStep+1) = slopes;

  % calculate new coords
  isopycnalCoords(:,rStep+1,1) = isopycnalCoords(:,rStep,1) - dr;
  isopycnalCoords(:,rStep+1,2) = isopycnalCoords(:,rStep,2) - (dr*slopes);

end


% %% Plot results
% % plot settings
% set(0,"defaultAxesFontName","Dejavu Serif")
% set(0,"defaultTextFontName","Dejavu Serif")
% set(0,"defaultAxesFontSize",16)
% set(0,"defaultTextFontSize",16)
% 
% % figure: boundary conditions
% figure(1)
% tiledlayout("horizontal")
% 
% % plot surface stress
% nexttile
% plot(rVals,calcSurfaceStress(isopycnalCoords(1,:,1),maxRadius,minRadius), ...
%   LineWidth=2);
% title("Wind stress")
% ylabel("Stress (N m^{-2})")
% xlabel("Across gyre distance (m)")
% grid on
% 
% % plot boundary buoyancy flux
% nexttile
% plot(wallBFlux,zBoundary,LineWidth=2)
% title("Buoyancy flux through lateral boundary")
% ylabel("Depth (m)")
% xlabel("Buoyancy flux (m^2 s^{-3})")
% grid on
% 
% % plot boundary psiRes
% nexttile
% plot(boundaryPsiRes,zBoundary,LineWidth=2)
% title("Residual streamfunction at lateral boundary")
% ylabel("Depth (m)")
% xlabel("(m^2 s^{-1})")
% grid on
% 
% % figure: density section
% % plot isopycnals
% figure(2)
% for n = 1:2:22
%   rVals = isopycnalCoords(n,:,1);
%   zVals = isopycnalCoords(n,:,2);
%   plot(rVals,zVals,Color="black",LineWidth=1.5);
%   hold on
% end
% hold off
% title("Density section")
% ylabel("Depth (m)")
% xlabel("Across gyre distance (m)")
% grid on