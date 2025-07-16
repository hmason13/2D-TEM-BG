function surfStress = calcSurfaceStress(rPosition,RMax,RMin)

% surfaceStress
%   This function returns the applied surface stress at the
%   domain surface.

%% Parameters
maxStress = 0.02; % N / m2

%% Calculate
r = rPosition/RMax;
boundaryDecay = (((1-r).^(1)));
surfStress = r.^2;
surfStress = surfStress .* boundaryDecay;
surfStress = surfStress * maxStress;

end