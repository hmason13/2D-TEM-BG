function kappa = calcKappa(rPos,zPos,localIsopSlope)

% calcKappa Summary of this function goes here
%   Detailed explanation goes here

%% Parameters
% Standard parameterization
slopeExponent = 0; % 0 constant kappa, 1 linear dependence on slope, etc.
kList = [500, 0, 0, 0, 0]; % m2 /s, 1 value for each slopeExponent

% Custom parameterization

%% Calculate
% Standard parameterization
k = kList(1+slopeExponent); % select the relevant constant
kappa = k * (localIsopSlope)^slopeExponent;

% Custom parameterization

end