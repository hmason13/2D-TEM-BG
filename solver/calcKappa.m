function kappa = calcKappa(rPos,zPos,localIsopSlope,type,slopeExponent,kRef,kMin)

% calcKappa Summary of this function goes here
%   Given domain coords and bSlope, return kappa
%   type: is either "constant" for spatially uniform diffusivity
%         or "decaying" for vertically decaying diffusivity
%   slopeExponent: 0 for constant diffusivity, 1 for visbeck, etc.
%   kRef: if "constant" then defines coefficient everywhere
%         if "decaying" then defines coefficient at surface (less kappaMin)
%   kMin: only used if "decaying", defines deep water coefficient


%% Parameters
decayScale = 150; % m, parameter inside exponential

kappaNumericalFloor = 0.1; % m2 / s, prevents dividing by zero

%% Calculate
if type == "constant"
  % Constant diffusivity
  k = kRef; % select the relevant constant
  kappa = k * (localIsopSlope).^slopeExponent;
elseif type == "decaying"
% Depth decaying diffusivity
  k = (kRef * exp(zPos/decayScale)) + kMin;
  kappa = k .* (localIsopSlope).^slopeExponent;
end

% Apply floor
if kappa < kappaNumericalFloor
  kappa = kappaNumericalFloor;
end

end