function B0 = calcLatBoundaryBFlux(zGrid)

% calcLatBoundaryBFlux
%   Detailed explanation goes here

%% Parameters
maxBFlux = 9e-6; % m2/s3, maximum Buoyancy flux supplied through boundary
BFluxDepthMax = 0; % meters, max and min depths of nonzero boundary flux B0
BFluxDepthMin = -100;

%% Calculate
zConst = abs(BFluxDepthMax-BFluxDepthMin);
B0 = sin(2*pi*zGrid/zConst) * maxBFlux;
B0(zGrid<BFluxDepthMin | zGrid>BFluxDepthMax) = 0;

end