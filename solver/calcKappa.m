function kappa = calcKappa(rPos,zPos,localIsopSlope,type,slopeExponent,cw)

% calcKappa Summary of this function goes here
%   Given domain coords and bSlope, return kappa
%   type: is either "constant" for spatially uniform diffusivity
%         or "decaying" for vertically decaying diffusivity
%   slopeExponent: 0 for constant diffusivity, 1 for visbeck, etc.
%   kRef: if "constant" then defines coefficient everywhere
%         if "decaying" then defines coefficient at surface (less kappaMin)
%   kMin: only used if "decaying", defines deep water coefficient


%% Parameters
if slopeExponent == 0
  decayScale = 200; % m, parameter inside exponential
  kMin = 100; % gives deep water value for decaying wintertime profile
  kRefDecay = 400; % coefficient for decaying wintertime profile
  kRefConstant = 4000; % coefficient for constant summertime profile
  kRefConstantSmall = 500; % coefficient for small constant value
elseif slopeExponent == 1
  fac = 3e3;
  decayScale = 200;
  kMin = 100*fac;
  kRefDecay = 500*fac;
  kRefConstant = 4000*fac;
  kRefConstantSmall = 500*fac;
end

decayScale = 100; % for testingBranch

kappaNumericalFloor = 0.1; % m2 / s, prevents dividing by zero

slopeExponent = 0; % bugfix line that is potentially confusing..
% moving the dependence on this parameter to mainSolver2d...

%% Calculate

if type == "constantLarge"
  % Constant diffusivity
  k = kRefConstant; % select the relevant constant
  kappa = k * (localIsopSlope).^slopeExponent;
elseif type == "constantSmall"
  % Smaller constant diffusivity
  k = kRefConstantSmall;
  kappa = k * (localIsopSlope).^slopeExponent;
elseif type == "decaying"
  % Depth decaying diffusivity
  k = (kRefDecay * exp(zPos/decayScale)) + kMin;
  kappa = k .* (localIsopSlope).^slopeExponent;
elseif type == "sicDependent"
  % sic dependent diffusivity
  kappaStaticIce = (kRefDecay * exp(zPos/decayScale)) + kMin;
  kappaMotileIce = kRefConstant;
  if cw >= 0.7
    kappa = kappaMotileIce*((1-cw)/0.3) + kappaStaticIce*((cw-0.7)/0.3);
  else
    kappa = kappaMotileIce * 1;
  end
elseif type == "sicDependentShifted"
  % sic dependent diffusivity, transition begins at 85% concentration
  kappaStaticIce = (kRefDecay * exp(zPos/decayScale)) + kMin;
  kappaMotileIce = kRefConstant;
  icStart = 0.85;
  icEnd = 0.65;
  icRange = icStart-icEnd;
  if cw >= icStart
    kappa = kappaStaticIce;
  elseif cw >= icEnd
    kappa = kappaMotileIce*((icStart-cw)/icRange) ...
            + kappaStaticIce*((cw-icEnd)/icRange);
  else
    kappa = kappaMotileIce * 1;
  end
elseif type == "sicDependentShiftedwExponential"
   % sic dependent diffusivity, decaying profile for both regimes
  kappaStaticIce = (kRefDecay * exp(zPos/decayScale)) + kMin;
  kappaMotileIce = ((kRefConstant-kMin) * exp(zPos/decayScale)) + kMin;
  icStart = 0.85;
  icEnd = 0.65;
  icRange = icStart-icEnd;
  if cw >= icStart
    kappa = kappaStaticIce;
  elseif cw >= icEnd
    kappa = kappaMotileIce*((icStart-cw)/icRange) ...
            + kappaStaticIce*((cw-icEnd)/icRange);
  else
    kappa = kappaMotileIce * 1;
  end
end

% Apply floor
if kappa < kappaNumericalFloor
  kappa = kappaNumericalFloor;
end

end