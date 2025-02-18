function psiRes = calcLatBoundaryPsiRes(zGrid,N2,bFlux)

% calcLatBoundaryPsiRes Summary of this function goes here
%   Detailed explanation goes here

% 1/r d(r\psi)d(r) dbdz = div B
% bFlux is divB after integrating
% flat isopycnals at the walls

%% Parameters

%% Calculate
psiRes = bFlux ./ N2;
plot(psiRes,zGrid)

end