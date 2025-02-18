function [bProfile,N2Profile] = calcLatBoundaryBuoy(zGrid,zSurf,zBottom)

% calcLatBoundaryBuoy Summary of this function goes here
%   Detailed explanation goes here

%% Parameters
rhoSurf = 1024; % ocean surface density at lateral boundary
rhoBottom = 1029; % ocean surface density at lateral boundary

%% Calculate
z = [zSurf,zBottom]';
rho = [rhoSurf,rhoBottom]';
rhoProfile = fit(z,rho,'linear');

dRhodZProfile = differentiate(rhoProfile,zGrid)';
rhoProfile = rhoProfile(zGrid)';

bProfile = (rhoProfile-rhoSurf) * -9.81 / rhoSurf;
N2Profile = dRhodZProfile * -9.81 / rhoSurf;

end