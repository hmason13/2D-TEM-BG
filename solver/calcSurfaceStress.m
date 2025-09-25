function surfStress = calcSurfaceStress(rPosition,RMax,RMin,cs,cw)

% surfaceStress
%   This function returns the applied surface stress at the
%   domain surface.
%   cs = summer sea ice concentration
%   cw = winter sea ice concentration

%% Parameters
maxStress = 0.015; % N / m2

%% Calculate
r = rPosition/RMax;
if cs >= 0.7
  tau0summer = ((1-cs)/0.3) * maxStress; % N / m2 
else
  tau0summer = maxStress;
end

if cw >= 0.7
  tau0winter = ((1-cw)/0.3) * maxStress; % N / m2
else
  tau0winter = maxStress;
end

surfStress = r * (0.75*tau0winter + 0.25*tau0summer);

end