cycle = load("TrainingSetComposed_DT0p5s.mat");
 
t          = cycle.t;                % time [s](1:16435) (13696:23641) (16435:end)(1:2362) (1:23627)
Vel        = cycle.Vel;              % Velocity [m/s]
Theta      = cycle.Theta;            % Track angle [rad]
Pload      = cycle.Pload;            % Load Power [W]
SoCb       = cycle.SoCb;             % State of charge [%]
SoCc       = cycle.SoCc;             % State of charge [%]
Vdc_Error  = cycle.Vdc_error;        % Voltage [V]
Pb_neuOtm  = cycle.Pb_neu;           % Battery power neural component [W]
Pc_neuOtm  = cycle.Pc_neu;           % Capacitor power neural component [W]
ResetFlag  = cycle.ResetFlag;        % Reset flag []

%%%%%
k = 1:1:length(t);
k = [k(ResetFlag>0) k(end)];


figure(1);
%tiledlayout(6, 3, 'TileSpacing', 'Compact', 'Padding', 'Compact');
%title(t, 'Meu Título Geral da Figura', 'FontSize', 16, 'FontWeight', 'bold');

t = tiledlayout(6, 3, 'TileSpacing', 'Compact', 'Padding', 'Compact');

% 2. Adicione o título global usando essa variável (coloque isso após o "end" do loop)
title(t, 'Optimal P_{bat,ref} versus P_{l} for all treatments  ', 'FontSize', 12, 'FontWeight', 'bold');

% Generate data for plotting
MaxBat  = max(Pb_neuOtm);
MinBat  = -1000;
MaxLoad = max(Pload);
MinLoad = min(Pload);

% Loop through each of the 18 tiles (3 rows * 6 columns)
for i = 1:18
    nexttile; % Move to the next available tile
    PloadSample = Pload(k(i):k(i+1));
    PBatSample  = Pb_neuOtm(k(i):k(i+1));
    
    % Plot a sample graph (e.g., a sine wave with varying frequency)
    plot(PloadSample/1000, PBatSample/1000, 'b.');
    hold on
    plot([1.05*MinLoad 1.05*MaxLoad]/1000, [0 0], 'k');
    hold on
    plot([0 0], [1.05*MinSC 1.05*MaxSC]/1000    , 'k');
    hold on
    % Add individual titles and labels
    title(['Treatment ', num2str(i)]);
    xlabel('P_{l} [kW]');
    ylabel('P_{bat,ref} [kW]');
    ylim([1.05*MinBat 1.05*MaxBat]/1000)
    xlim([1.05*MinLoad 1.05*MaxLoad]/1000)
    grid on;
end
hold off

figure(2);
t = tiledlayout(6, 3, 'TileSpacing', 'Compact', 'Padding', 'Compact');
title(t, 'Optimal P_{sc,ref} versus P_{l} for all treatments  ', 'FontSize', 12, 'FontWeight', 'bold');

% Generate data for plotting
MaxSC  = max(Pc_neuOtm);
MinSC  = min(Pc_neuOtm);

MaxLim = max(MaxLoad,MaxSC);
MinLim = min(MinLoad,MinSC);

% Loop through each of the 18 tiles (3 rows * 6 columns)
for i = 1:18
    nexttile; % Move to the next available tile
    PloadSample = Pload(k(i):k(i+1));
    PSCSample  = Pc_neuOtm(k(i):k(i+1));
    
    % Plot a sample graph (e.g., a sine wave with varying frequency)
    plot(PloadSample/1000, PSCSample/1000, 'r.');
    hold on
    plot([1.05*MinLim 1.05*MaxLim]/1000, [0 0], 'k');
    hold on
    plot([0 0], [1.05*MinLim 1.05*MaxLim]/1000    , 'k');
    hold on
    plot([1.05*MinLim 1.05*MaxLim]/1000, [1.05*MinLim  1.05*MaxLim]/1000, 'k');
    hold on
    
    title(['Treatment ', num2str(i)]);
    xlabel('P_{l} [kW]');
    ylabel('P_{sc,ref} [kW]');
    ylim([1.05*MinLim 1.05*MaxLim]/1000)
    xlim([1.05*MinLim 1.05*MaxLim]/1000)
    grid on;
end
hold off