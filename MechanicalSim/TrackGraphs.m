clear all
%%%% Load information
    %A
    DataA = load('TrackA');
    ThetaA = DataA.Theta;
    XeffA  = DataA.Xeff;
    XhorA  = DataA.Xhor;
    YA     = DataA.Y;

    %B
    DataB = load('TrackB');
    ThetaB = DataB.Theta;
    XeffB  = DataB.Xeff;
    XhorB  = DataB.Xhor;
    YB     = DataB.Y;

    %C
    DataC = load('TrackC');
    ThetaC = DataC.Theta;
    XeffC  = DataC.Xeff;
    XhorC  = DataC.Xhor;
    YC     = DataC.Y;

    %D
    DataD = load('TrackD');
    ThetaD = DataD.Theta;
    XeffD  = DataD.Xeff;
    XhorD  = DataD.Xhor;
    YD     = DataD.Y;
    
   
% Create plots.
figure(1)
t = tiledlayout(4,1);
%title('Angle by distance for different tracks')
sgtitle('Angle over distance for different tracks')

ax1 = nexttile;
plot(ax1,XeffA,ThetaA)
ylabel('Angle [rad]')
title('Track A')
ylim([-0.05 0.040])
hold on

ax2 = nexttile;
plot(ax2,XeffB,ThetaB)
ylabel('Angle [rad]')
title('Track B')
ylim([-0.05 0.040])
hold on

ax3 = nexttile;
plot(ax3,XeffC,ThetaC)
ylabel('Angle [rad]')
title('Track C')
ylim([-0.05 0.040])
hold on

ax4 = nexttile;
plot(ax4,XeffD,ThetaD)
title('Track D')
ylabel('Angle [rad]')
xlabel('Distance [km]')
ylim([-0.05 0.040])
hold on

%%%%%%%%

%E
DataE  = load('TrackE');
ThetaE = DataE.Theta;
XeffE  = DataE.Xeff;
XhorE  = DataE.Xhor;
YE     = DataE.Y;

%D
DataF  = load('TrackF');
ThetaF = DataF.Theta;
XeffF  = DataF.Xeff;
XhorF  = DataF.Xhor;
YF     = DataF.Y;

figure(2)
t = tiledlayout(4,1);
%title('Angle by distance for different tracks')
sgtitle('Angle over distance for different tracks')

ax1 = nexttile;
plot(ax1,XeffE,ThetaE)
ylabel('Angle [rad]')
title('Track e')
ylim([1.05*min(ThetaF) 1.05*max(ThetaF)])
hold on

ax2 = nexttile;
plot(ax2,XeffF,ThetaF)
ylabel('Angle [rad]')
title('Track F')
ylim([ 1.05*min(ThetaF) 1.05*max(ThetaF)])
hold on

figure(3)
plot( XeffE, ThetaE, 'b', XeffF, ThetaF, 'r')
ylim([ 1.05*min(ThetaF) 1.05*max(ThetaF)])




%%%%%%%%

%G
DataG  = load('TrackG');
ThetaG = DataG.Theta;
XeffG  = DataG.Xeff;
XhorG  = DataG.Xhor;
YG     = DataG.Y;

%H
DataH  = load('TrackH');
ThetaH = DataH.Theta;
XeffH  = DataH.Xeff;
XhorH  = DataH.Xhor;
YH     = DataH.Y;

figure(4)
t = tiledlayout(2,1);
%title('Angle by distance for different tracks')
sgtitle('Angle over distance for different tracks')

ax1 = nexttile;
plot(ax1,XeffG,ThetaG)
ylabel('Angle [rad]')
title('Track E')
%ylim([1.05*min(ThetaG) 1.05*max(ThetaG)])
ylim([ -0.04 0.04 ])
xlabel('Distance [km]')
hold on

ax2 = nexttile;
plot(ax2,XeffH,ThetaH)
ylabel('Angle [rad]')
title('Track F')
%ylim([ 1.05*min(ThetaH) 1.05*max(ThetaH)])
ylim([ -0.04 0.04 ])
xlabel('Distance [km]')
hold on

figure(5)
plot( XeffG, ThetaG, 'b', XeffH, ThetaH, 'r')
ylim([ 1.05*min(ThetaG) 1.05*max(ThetaH)])

figure(6)
histogram(ThetaG)
hold on
histogram(ThetaH)
