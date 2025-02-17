function surfStress = calcSurfaceStress(rMax, rPosition, thetaPosition)

% surfaceStress
%   This function returns the applied surface stress for a given position at the
%   domain surface.

arguments
  rMax;
  rPosition;
  thetaPosition = 0; % radians
end

%% parameters
maxStress = 0.1; % N/m2

%% calculate
surfStress = sin(rPosition/rMax) * maxStress;

end