%% Description
% This script solves the 2D TEM system as outlined in the associated paper. The most
% from MR03 is (1) the use of radial coordinates and (2) buoyancy fluxes on the lateral
% boundaries. All variables are in dimensional form with units specified.

% Many sub-components have been organized into smaller functions:
% calcSurfaceStress.m
% calcLatBoundaryBFlux.m
% calcLatBoundaryBuoy.m


%% Parameters
% domain
maxRadius = 2e6; % meters
minRadius = maxRadius/2; % meters
minDepth = 0; % meters
maxDepth = -2000; % meters

% integration
numIsopycnals = 100; % number of isopycnals to integrate
dx = 1; % (meters) integration step size


%% Calculate the relevant boundary data
zBoundary = linspace(minDepth,maxDepth,numIsopycnals);
wallBFlux = calcLatBoundaryBFlux(zBoundary);
[wallBuoy,wallN2] = calcLatBoundaryBuoy(zBoundary,minDepth,maxDepth);
boundaryPsiRes = calcLatBoundaryPsiRes(zBoundary,wallN2,wallBFlux);

%% Integrate system
% surfTau = calcSurfaceStress()


%% Plot results


