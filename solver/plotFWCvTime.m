%% Make and finalize fwc line plot
% Initialize
yrsSince2000 = 0:1.0:80; % Initialize time dim
winterSICbyYear = squeeze(zeros(1,81)); % Initialize wsic by year
summerSICbyYear = squeeze(zeros(1,81)); % Initialize ssic by year

% Set winter SIC through time
winterSICbyYear(1:60) = 100;
winterSICbyYear(61:81) = 100:-2:60; % Eyeballed from Shan 2025

% Set summer SIC through time
% Summer is actually the 9 months not winter
% On second thought, maybe annual average SIC is better
summerSICbyYear(1:81) = 100:-1:20; % Eyeballed from brain

% Load data for the three eddy diffusivity types
fwcGridDecaying = load(projLoc+"data/fwcGridData-decaying.mat").fwcGrid;
fwcGridConstant = load(projLoc+"data/fwcGridData-constantSmall.mat").fwcGrid;
fwcGridCiceAware = load(projLoc+"data/fwcGridData-sicDependentShiftedDecaying.mat").fwcGrid;

% Initialize fwc data arrays
fwcByYearDecaying = squeeze(zeros(1,81));
fwcByYearConstant = squeeze(zeros(1,81));
fwcByYearCiceAware = squeeze(zeros(1,81));

% Use correct indices to get fwc for each pair of wsic and ssic
for year = 1:1:81
  winterIndex = winterSICbyYear(year)+1;
  summerIndex = summerSICbyYear(year)+1;
  fwcByYearDecaying(year) = fwcGridDecaying(4,summerIndex,winterIndex);
  fwcByYearConstant(year) = fwcGridConstant(4,summerIndex,winterIndex);
  fwcByYearCiceAware(year) = fwcGridCiceAware(4,summerIndex,winterIndex);
end

% Make plot
figure(3);
clf(3);
hold on

% Left axis
yyaxis left
ax = gca;
plot(yrsSince2000,fwcByYearDecaying,"Color",[0.4 0 0.9], ...
     "DisplayName"," Decaying diffusivity", ...
     "LineWidth",3,"LineStyle","--");
plot(yrsSince2000,fwcByYearCiceAware,"Color",[0 0 1], ...
     "DisplayName"," Sea ice aware diffusivity", ...
     "LineWidth",3,"LineStyle",":");
plot(NaN,NaN,"LineStyle","None","Marker","None", ...
     "DisplayName"," "); % dummy plot for space in legend
ylabel("Freshwater Volume (km^3)");
ax.YColor = [0 0 1];

% Right axis
yyaxis right
ax = gca;
plot(yrsSince2000,winterSICbyYear,'-k', ...
     "DisplayName"," Winter SIC", "LineWidth", 3);
plot(yrsSince2000,summerSICbyYear,'--k', ...
     "DisplayName"," Summer SIC", "LineWidth", 3);
ylabel("SIC (%)");
ax.YColor = [0 0 0];
ax.YLim = [15 101];

% Both
xlabel("Years elapsed");
legend("Location","west");

hold off

% Save figure
projLoc = "/Users/hassan/Documents/2D-TEM-BG/";
saveTitle = "finalFigs/fwcVsTimeAugust6.pdf";
exportgraphics(figure(3),projLoc+saveTitle,ContentType="image")

% Save version with smaller peak diffusivity
% projLoc = "/Users/hassan/Documents/2D-TEM-BG/";
% saveTitle = "finalFigs/fwcVsTimeOct22PeakDiff1900.pdf";
% exportgraphics(figure(3),projLoc+saveTitle,ContentType="image")

