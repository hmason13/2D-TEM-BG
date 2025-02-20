function surfStress = calcSurfaceStress(rPosition,RMax,RMin)

% surfaceStress
%   This function returns the applied surface stress at the
%   domain surface.

%% Parameters
maxStress = 0.02; % N / m2

%% Calculate
r = rPosition/RMax;
% surfStress = r.^(1/2);
surfStress = r.^2;
surfStress = surfStress * maxStress;

end