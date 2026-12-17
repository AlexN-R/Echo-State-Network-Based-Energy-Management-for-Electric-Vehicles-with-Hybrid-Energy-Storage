%%% ----------------------------------------------------------------------------
% Echo State Network-Based Energy Management for Electric Vehicles with Hybrid Energy Storage - 1.0.
% Author: Alex do Nascimento Ribeiro (alexnascimentor@gmail.com)
% Intitution: Universidade de Brasília  (UnB)
% Department: Departamento de Engenharia Mecânica
% Local and data:  Brasília, Distrito Federal, Brasil  - 2026
% Main paper:
% Ribeiro, A. N., MUNOZ, D. M., "Echo State Network-Based Energy Management for
%Electric Vehicles with Hybrid Energy Storage ", under avaliation in Journal of Energy Storage 
% 
% 
% 
%%% ----------------------------------------------------------------------------

close all
clear all

%%%%
%Cycle = readtable("epa_gov_sites_default_files_2015-10_uddscol.txt");
%Cycle = readtable("US06mph.txt");
%Cycle = load('WLTC_CLASS_2');
%Cycle = readtable('WLTC_CLASS_2mph.txt');
%Cycle = load('ManhattanCycle');
%Cycle  = readtable("Jap1015col.txt");
%Cycle  = readtable("LA92mph.txt");
%Cycle  = readtable("CombinedCycleA.txt");
%Cycle  = readtable("CombinedCycleB.txt");
%Cycle  = readtable("CombinedCycleC.txt");

%Cycle = load('LightCycleMeterPerSec');
Cycle = load('HeavyCycleMeterPerSec');

OriginalTime = Cycle.Var1';                 % in [s]
OriginalVelocity = Cycle.Var2';             % in [mph]


TrackData  = load('TrackH.mat');            % Track profile 

ThetaTrack =      TrackData.Theta;          % in [rad]
    Xtrack = 1000*TrackData.Xeff;           % in [m]

M   = 1500;                  % Mass [kg] 1000kg 
   
%%% Final time and velocity
dt = 0.001;                                 % Sample time [s]  0.001;   
t  = OriginalTime(1):dt:OriginalTime(end);  % Time Vector [s]
V  = 0*t;                                   % Velocity [mph]
nt = length(t);                             % Number of samples


%%% Resample
j = 2;

T1 = OriginalTime(1);
T2 = OriginalTime(2);

V2 = OriginalVelocity(1);
V1 = OriginalVelocity(2);

V(1) = OriginalVelocity(1);

for i=1:1:nt                                % Resample loop
    
    if t(i)>T2
        
        j=j+1;
        
        T1 = T2;
        V1 = V2;
        
        T2 = OriginalTime(j);
        V2 = OriginalVelocity(j);
        
    end
    
    V(i) = V1 + (V2-V1)*(t(i)-T1)/(T2-T1); % Linear interpolation
    
end

%Speed units convertion
%V=V*0.44704;                                % Convert from mph to [m/s]
%V=V/3.6;                                   % Convert from kph to [m/s]
V(V<0)=0;                                   % remove negative speed 
%V(V>16.6667)=16.6667;                      % Speed limit
%V = V*25/35.8973;                           % Re-escalonamento US06

%%% Vehicle Constants
g   = 9.8;                   % Gravity acceleration [m/s^2]
%M   = 1000;                  % Mass [kg] 1000kg 
Cd  = 0.37;                  % Drag coefficient 0.37
Ad  =  2.2;                  % Effective area [m^2] 2.2m^2
rho = 1.226;                 % Air density [kg/m^3]
Kat = 0.5*rho*Ad*Cd;         % Total Air drag
Crr = 0.012;                 % Rolling Resistance Coefficient
n   = 0.85;                  % Electromechanical conversion rate 0.85


%%% Time variable vectors
X = 0*V;                    % traveled distance [m]
theta = 0*V;                % Angle [rad]
a=0*V;                      % Acceleration [m/s^2]

Fnet = 0*V;                 % Net force [N]
Fair = 0*V;                 % Air drag force [N]
Frl = 0*V;                  % Rolling resistance [N]
Wtg = 0*V;                  % Weight tangent component [N]
Fm = 0*V;                   % Motive force [N]

Pm = 0*V;                   % Motive power [W]
Pload = 0*V;                % Electrical load power [J]

Em = 0*V;                   % Motive energy [W]
Eload = 0*V;                % Electrical load energy [J]


%%% Power calculation
X(1:2)=0.00001;
XDiscount=0;

for i=2:1:nt
    %Correção de velocidade e ângulo
%     if abs(theta(i))>0.025
%         if V(i)>12
%             V(i) = 12;
%         end
%     end
    %Movment
    a(i) = (V(i)-V(i-1))/dt;        % Acceleration in [m/s^2]
    X(i) = X(i-1) + (dt/2)*(V(i)+V(i-1));
    
    %Angle calculation
    TraveledX = Xtrack( Xtrack < ( X(i)-XDiscount ) ); 
     CurrentX = TraveledX(end);
     theta(i) = ThetaTrack(Xtrack == CurrentX);
    theta(i) = 1*theta(i);
%     if  theta(i) >= 0.04
%        theta(i) = 0.04;
%     end
%     if  theta(i) <= -0.04
%        theta(i) = -0.04;
%     end
    
    if CurrentX >= Xtrack(end)
        XDiscount = XDiscount + Xtrack(end) ;
    end
    
    
    
    
    %Forces
    Fair(i) = Kat*(V(i)^2);
    Frl(i)  = Crr*M*g*cos(theta(i))*sign( V(i) );
    Wtg(i)  = M*g*sin(theta(i));
end

Fnet = M*a;    
Fm = Fnet + Fair + Frl + Wtg;
Pm = Fm.*V;

Pload = Pm;
Pload(Pload>0)=Pload(Pload>0)/n;    % Electromechanical conversion
Pload(Pload<0)=Pload(Pload<0)*n;


%%% Energy calculation
for i=2:1:nt
    Em(i) = Em(i-1)+(Pm(i)+Pm(i-1))*dt/2;
    Eload(i) = Eload(i-1)+(Pload(i)+Pload(i-1))*dt/2;
    
end


%%%
figure(1)
plot(t,V*3.6)
title('Vehicle velocity in a micromovement')
xlabel('time [ s ]')
ylabel('Velocity [ km/h ]')
grid on

figure(2)
yyaxis left
plot(t,3.6*V)
ylim([-1.1*max(3.6*V) 1.1*max(3.6*V)])
ylabel('Velocity [ km/h ]')

yyaxis right
plot(t,3.6*a)
ylim([-1.1*max(abs(3.6*a)) 1.1*max(abs(3.6*a))])
title('Vehicle velocity and acceleration')
xlabel('time [ s ]')
ylabel('Acceleration [ (km/h)/s ]')
legend('Speed','Acceleration')
grid on


figure(3)
yyaxis left
plot(t,V*3.6,'b--')
ylim([-1.1*max(3.6*V) 1.1*max(3.6*V)])
ylabel('Velocity [ km/h ]')

yyaxis right
plot(t,Fnet,'k',t,Fm,'r-',t,Fair,'g-',t,Frl,'c-',t,Wtg,'m-')
ylim([-1.1*max(Fm) 1.1*max(Fm)])
ylabel('Force [ N ]')
xlabel('time [ s ]')
title('Motive force and speed')
legend('Speed','Net force','Motive force','Air drag','Rolling resistance','Tangent Weight')
grid on


figure(4)
yyaxis left
plot(t,V*3.6)
ylim([-1.1*max(3.6*V) 1.1*max(3.6*V)])
ylabel('Velocity [ km/h ]')

yyaxis right
plot(t,Pm)
ylim([-1.1*max(abs(Pm)) 1.1*max(abs(Pm))])
ylabel('Power [ W ]')
xlabel('time [ s ]')
title('Motive power and speed')
legend('Speed','Motive force')
grid on


figure(5)
plot(t,Pm,'r',t,Pload,'b')
ylabel('Power [ W ]')
xlabel('time [ s ]')
title('Motive power and electrical load')
legend('Motive power','Electrical load')
grid on

figure(6)
plot(t,Em,t,Eload)
ylabel('Energy [ J ]')
xlabel('time [ s ]')
title('Motive energy and electrical load')
legend('Motive energy','Electrical load')
grid on

figure(7)
plot(t,X)
ylabel('Distance [ m ]')
xlabel('time [ s ]')
title('Traveled distance')
grid on

figure(8)
plot(t,theta)
ylabel('Angle [ rad ]')
xlabel('time [ s ]')
title('Track angle over time')
grid on


figure(9)
yyaxis left
plot(t,theta)
ylim([-1.1*max(abs(theta)) 1.1*max(abs(theta))])
ylabel('Angle [ rad ]')

yyaxis right
plot(t,Wtg)
ylim([-1.1*max(abs(Wtg)) 1.1*max(abs(Wtg))])
ylabel('Force [ N ]')
xlabel('time [ s ]')
title('Tangent Weight component and track angle')
legend('Angle','Tangent Weight')
grid on


figure(10)
plot(t,Pload/1000,'k')
ylabel('Power [ kW ]')
xlabel('time [ s ]')
title('Electrical load at DC-link')
grid on


%save("PowerLoad_Jap1015_TrackC_1mSec.mat","t","V","theta","Pload")            %US06 %UDDS %WLTCClass2 %Manhattan %Jap1015 %LA92








