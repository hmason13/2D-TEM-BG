%% Script that makes the FWC line plot

% Save figure
projLoc = "/Users/hassan/Documents/2D-TEM-BG/";
saveTitle = "plots/fwcHeatmap"+diffusivityType+".pdf";
exportgraphics(figure(2),projLoc+saveTitle,ContentType="image")

% Save figure with a figure title
fig2.Title = "Freshwater Volume:    \kappa = "+diffusivityType;
if diffusivityType == "sicDependentShifted"
  fig2.Title = "Freshwater Volume, ice-modulated eddies";
elseif diffusivityType == "constantSmall"
  fig2.Title = "Freshwater Volume, constant eddies";
elseif diffusivityType == "decaying"
  fig2.Title = "Freshwater Volume, decaying eddies";
end
saveTitle = "plots/fwcHeatmap"+diffusivityType+"wTitle.pdf";
exportgraphics(figure(2),projLoc+saveTitle,ContentType="image")
% exportgraphics(figure(2),projLoc+saveTitle,ContentType="vector")

%% Make and finalize fwc line plot
% Initialize
yrsSince2000 = 0:1.0:80; % Initialize time dim
winterSICbyYear = zeros(81); % Initialize wsic by year
summerSICbyYear = zeros(81); % Initialize ssic by year

% Set winter SIC through time
winterSICbyYear(1:59) = 1.0;
winterSICbyYear(60:81) = 1.0:0.2:0.6; % Eyeballed from Shan 2025

% Set summer SIC through time
% Summer is actually the 9 months not winter
% On second thought, maybe annual average SIC is better
summerSICbyYear(1:81) = 0.8:0.1:0; % Eyeballed from brain

% Make the plot




meanFWC = squeeze(mean(fwcGrid(3:4,:,:), 1)); % Average FWC across SICs
figure(3);
plot(iceConcentrations, meanFWC(1,:), 'b-', 'LineWidth', 2); % Plot for summer
hold on;
plot(iceConcentrations, meanFWC(2,:), 'r-', 'LineWidth', 2); % Plot for winter
xlabel('Ice Concentration');
ylabel('Freshwater Volume (km^3)');
title('Mean Freshwater Volume vs Ice Concentration');
legend('Summer', 'Winter');
grid on;