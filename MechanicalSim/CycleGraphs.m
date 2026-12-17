close all
clear all

%%%%

%%%% Ciclo 1
Cycle = readtable('epa_gov_sites_default_files_2015-10_uddscol.txt');
OriginalTime1 = Cycle.Var1';                 % in [s]
OriginalVelocity1 = Cycle.Var2';             % in [mph]
OriginalVelocity1 = 1.60934*OriginalVelocity1;

%%%% Ciclo 2
Cycle = readtable('US06mph.txt');
OriginalTime2 = Cycle.Var1';                 % in [s]
OriginalVelocity2 = Cycle.Var2';             % in [mph]
OriginalVelocity2 = 1*OriginalVelocity2;

%%%% Ciclo 3
Cycle = readtable('WLTC_CLASS_2mph.txt');
OriginalTime3 = Cycle.Var1';                 % in [s]
OriginalVelocity3 = Cycle.Var2';             % in [mph]
OriginalVelocity3 = 1.60934*OriginalVelocity3;

%%%% Ciclo 4
Cycle = load('ManhattanCycle');
OriginalTime4 = Cycle.Var1;                 % in [s]
OriginalVelocity4 = Cycle.Var2;             % in [mph]
OriginalVelocity4 = 1.60934*OriginalVelocity4;

%%%% Ciclo 5
Cycle = readtable('LA92mph.txt');
OriginalTime5 = Cycle.Var1';                 % in [s]
OriginalVelocity5 = Cycle.Var2';             % in [mph]
OriginalVelocity5 = 1.60934*OriginalVelocity5;

%%%% Ciclo 6
Cycle = readtable('Jap1015col.txt');
OriginalTime6 = Cycle.Var1(662:end)';        % in [s]
OriginalVelocity6 = Cycle.Var2(662:end)';    % in [mph]
OriginalVelocity6 = 1*OriginalVelocity6;


% Create plots.
figure(1)
%t = tiledlayout(3,2);
sgtitle('Drive cycles for training and validation')

subplot(3,2,1)
plot([OriginalTime1 OriginalTime1(end) 1735],[OriginalVelocity1 0 0])
ylabel('Speed [km/h]')
title('UDDS Cycle')
xlim([0 1735])
ylim([0 110])
hold on

subplot(3,2,3)
plot([OriginalTime2 OriginalTime2(end) 1735],[OriginalVelocity2 0 0])
ylabel('Speed [km/h]')
title('US06 Cycle')
xlim([0 1735])
ylim([0 110])
hold on

subplot(3,2,5)
plot([OriginalTime3 OriginalTime3(end) 1735],[OriginalVelocity3 0 0])
ylabel('Speed [km/h]')
title('WLTC Cycle')
xlabel('time [s]')
xlim([0 1735])
ylim([0 110])
hold on

subplot(3,2,2)
plot([OriginalTime4 OriginalTime4(end) 1735],[OriginalVelocity4 0 0])
title('Manhattan Cycle')
ylabel('Speed [km/h]')
xlim([0 1735])
ylim([0 110])
hold on

subplot(3,2,4)
plot([OriginalTime5 OriginalTime5(end) 1735],[OriginalVelocity5 0 0])
title('LA92 Cycle')
ylabel('Speed [km/h]')
xlim([0 1735])
ylim([0 110])
hold on

subplot(3,2,6)
plot([OriginalTime6 OriginalTime6(end) 1735],[OriginalVelocity6 0 0])
title('Jap1015 Cycle')
ylabel('Speed [km/h]')
xlabel('time [s]')
xlim([0 1735])
ylim([0 110])
hold on



figure(2)
%t = tiledlayout(3,2);
sgtitle('Drive cycles for training')

subplot(3,1,1)
plot([OriginalTime1 OriginalTime1(end) 1477],[OriginalVelocity1 0 0])
ylabel('Speed [km/h]')
title('UDDS Cycle')
xlim([0 1477])
ylim([0 110])
hold on

subplot(3,1,2)
plot([OriginalTime2 OriginalTime2(end) 1477],[OriginalVelocity2 0 0])
ylabel('Speed [km/h]')
title('US06 Cycle')
xlim([0 1477])
ylim([0 110])
hold on

subplot(3,1,3)
plot([OriginalTime3 OriginalTime3(end) 1477],[OriginalVelocity3 0 0])
ylabel('Speed [km/h]')
title('WLTC Cycle')
xlabel('time [s]')
xlim([0 1477])
ylim([0 110])
hold on



figure(3)
%t = tiledlayout(3,2);
sgtitle('Drive cycles for validation')

subplot(3,1,1)
plot([OriginalTime4 OriginalTime4(end) 1477],[OriginalVelocity4 0 0])
ylabel('Speed [km/h]')
title('Manhattan Cycle')
xlim([0 1800])
ylim([0 110])
hold on

subplot(3,1,2)
plot([OriginalTime5 OriginalTime5(end) 1477],[OriginalVelocity5 0 0])
ylabel('Speed [km/h]')
title('LA92 Cycle')
xlim([0 1800])
ylim([0 110])
hold on

subplot(3,1,3)
plot([OriginalTime6 OriginalTime6(end) 1477],[OriginalVelocity6 0 0])
ylabel('Speed [km/h]')
title('Jap1015 Cycle')
xlabel('time [s]')
xlim([0 1800])
ylim([0 110])
hold on



figure(4)
%t = tiledlayout(3,2);
sgtitle('Drive cycles for training and validation')

subplot(6,1,1)
plot([OriginalTime1 OriginalTime1(end) 1735],[OriginalVelocity1 0 0])
%xlabel('time [s]')
ylabel('Speed [km/h]')
title('UDDS Cycle')
xlim([0 1735])
ylim([0 110])
hold on

subplot(6,1,2)
plot([OriginalTime2 OriginalTime2(end) 1735],[OriginalVelocity2 0 0])
%xlabel('time [s]')
ylabel('Speed [km/h]')
title('US06 Cycle')
xlim([0 1735])
ylim([0 110])
hold on

subplot(6,1,3)
plot([OriginalTime3 OriginalTime3(end) 1735],[OriginalVelocity3 0 0])
ylabel('Speed [km/h]')
title('WLTC Cycle')
%xlabel('time [s]')
xlim([0 1735])
ylim([0 110])
hold on

subplot(6,1,4)
plot([OriginalTime4 OriginalTime4(end) 1735],[OriginalVelocity4 0 0])
title('Manhattan Cycle')
%xlabel('time [s]')
ylabel('Speed [km/h]')
xlim([0 1735])
ylim([0 110])
hold on

subplot(6,1,5)
plot([OriginalTime5 OriginalTime5(end) 1735],[OriginalVelocity5 0 0])
title('LA92 Cycle')
ylabel('Speed [km/h]')
xlim([0 1735])
ylim([0 110])
hold on

subplot(6,1,6)
plot([OriginalTime6 OriginalTime6(end) 1735],[OriginalVelocity6 0 0])
title('Jap1015 Cycle')
ylabel('Speed [km/h]')
xlabel('time [s]')
xlim([0 1735])
ylim([0 110])
hold on


%%%%%%%%%%% CORNER CASES %%%%%%%%%%%%%%%%%%

%%%% Ciclo 7
%Cycle = readtable('LA92mph.txt');
%OriginalTime5 = Cycle.Var1';                 % in [s]
%OriginalVelocity5 = Cycle.Var2';             % in [mph]
%OriginalVelocity5 = 1.60934*OriginalVelocity5;
Cycle7 = load('LightCycleMeterPerSec');
OriginalTime7 = Cycle7.Var1;                 % in [s]
OriginalVelocity7 = Cycle7.Var2;             % in [m/s]
OriginalVelocity7 = OriginalVelocity7*3.6;    % in [km/h]


%%%% Ciclo 8
%Cycle = readtable('Jap1015col.txt');
%OriginalTime6 = Cycle.Var1(662:end)';        % in [s]
%OriginalVelocity6 = Cycle.Var2(662:end)';    % in [mph]
%OriginalVelocity6 = 1*OriginalVelocity6;
Cycle8 = load('HeavyCycleMeterPerSec');
OriginalTime8 = Cycle8.Var1;                 % in [s]
OriginalVelocity8 = Cycle8.Var2;             % in [m/s]
OriginalVelocity8 = OriginalVelocity8*3.6;    % in [km/h]

LengthTime = length(OriginalTime8);

ComposedTime8     = [OriginalTime8 OriginalTime7(LengthTime:end) ]; 
ComposedVelocity8 = [OriginalVelocity8 0*OriginalTime7(LengthTime:end) ]; 


figure(5)

t = tiledlayout(2,1);
sgtitle('Corner cases test drive cycles')

ax1 = nexttile;
plot(ax1,OriginalTime7,OriginalVelocity7)
title('Light Cycle')
ylabel('Speed [km/h]')
ylim([ 0 105 ])
xlabel('time [s]')
xlim([ 0 12001 ])
hold on

ax2 = nexttile;
plot(ax2,ComposedTime8,ComposedVelocity8)
title('Heavy Cycle')
ylabel('Speed [km/h]')
ylim([ 0 105 ])
xlabel('time [s]')
xlim([ 0 12001 ])
hold on

