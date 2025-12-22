function B0 = calcLatBoundaryBFlux(zGrid,maxBFlux)

% calcLatBoundaryBFlux
%   maxBFlux m2/s3, maximum Buoyancy flux supplied through boundary

%% Parameters
BFluxDepthMax = 0; % meters
BFluxDepthMin = -200;

%% Calculate
zConst = abs(BFluxDepthMax-BFluxDepthMin);
B0 = sin(2*pi*zGrid/zConst) * maxBFlux;
B0(zGrid<BFluxDepthMin | zGrid>BFluxDepthMax) = 0;

% zAdjGrid = (6*zGrid/zConst) + 3;
% B0 = -zAdjGrid.*exp(-(zAdjGrid.^2));
% B0 = B0.*maxBFlux;

end