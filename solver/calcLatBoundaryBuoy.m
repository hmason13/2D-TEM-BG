function [bProfile,N2Profile,rhoProfile] = calcLatBoundaryBuoy(zGrid)

% calcLatBoundaryBuoy Summary of this function goes here
%   Detailed explanation goes here

%% Parameters
rhoSurf = 1024; % ocean surface density at lateral boundary
rhoDelta = 5; % density change from surface to bottom
zC = 200; % some scaling depth

%% Calculate
rhoProfile = -exp((zGrid+2000)/zC) + 1;
rhoProfile = rhoProfile * rhoDelta / exp(2000/zC);
rhoProfile = rhoProfile + rhoSurf;
bProfile = (rhoProfile-rhoSurf) * -9.81 / rhoSurf;

% Analytic derivative for colocated grid
dRhodZProfile = -exp((zGrid+2000)/zC) * rhoDelta / exp(2000/zC) / zC;
N2Profile = dRhodZProfile * -9.81 / rhoSurf;

end