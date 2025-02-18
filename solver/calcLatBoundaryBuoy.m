function bProfile = calcLatBoundaryBuoy(zGrid,zSurf,zBottom)

% calcLatBoundaryBuoy Summary of this function goes here
%   Detailed explanation goes here

% kg / m3
rhoSurf = 1024; % ocean surface density at lateral boundary
rhoBottom = 1029; % ocean surface density at lateral boundary

z = [zSurf,zBottom]';
rho = [rhoSurf,rhoBottom]'-rhoSurf;
bProfile = fit(z,rho,'exp1');
bProfile = bProfile(1) + rhoSurf;

plot(bProfile)

end