function surfStress = calcSurfaceStress(rPosition,RMax,RMin)

% surfaceStress
%   This function returns the applied surface stress at the
%   domain surface.

%% Parameters
maxStress = 0.1; % N/m2

%% Calculate
surfStress = sin(rPosition/(RMax-RMin)) * maxStress;

end