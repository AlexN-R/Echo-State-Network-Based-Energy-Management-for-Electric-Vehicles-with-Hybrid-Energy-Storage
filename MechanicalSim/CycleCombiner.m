%%% ----------------------------------------------------------------------------
% Neural EMS Controller for Electric Vehicle with hybrid storage - 1.0.
% Author: Alex do Nascimento Ribeiro (alexnascimentor@gmail.com)
% Intitution: Universidade de Brasília  (UnB)
% Department: Departamento de Engenharia Mecânica
% Local and data:  Brasília, Distrito Federal, Brasil  - 2024

% Main paper:
% Ribeiro, A. N., MUNOZ, D. M., "Neural Network Controller for Hybrid Energy
% Management System Applied to Electric Vehicles ", under avaliation in Journal of Energy Storage 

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
%Cycle = load('ManhattanCycle');
%Cycle  = readtable("Jap1015col.txt");
%Cycle  = readtable('LA92mph.txt');

%%%% Cycle merging
CyclesNames  = [ "epa_gov_sites_default_files_2015-10_uddscol.txt" "US06mph.txt" "WLTC_CLASS_2mph.txt"];
Combinedtime = [0];
CombinedVelocity = [0];

for k=1:1:3         %Normalmente 3
    Cycle  = readtable(CyclesNames(k));
    
    OriginalTime = Cycle(:,1);                 % in [s]
    OriginalVelocity = Cycle(:,2);             % in [mph]
    
    OriginalTime = table2array(OriginalTime)';              % in [s]
    OriginalVelocity = table2array(OriginalVelocity)';      % in [mph]
    
    %TrackData  = load('TrackD.mat');            % Track profile 
    %ThetaTrack =      TrackData.Theta;          % in [rad]
    %    Xtrack = 1000*TrackData.Xeff;           % in [m]


    %%% Final time and velocity
%     dt = 0.001;                                 % Sample time [s]  0.001;   
%     t  = OriginalTime(1):dt:OriginalTime(end);  % Time Vector [s]
%     V  = 0*t;                                   % Velocity [mph]
%     nt = length(t);                             % Number of samples
% 
% 
%     %%% Resample
%     j = 2;
% 
%     T1 = OriginalTime(1);
%     T2 = OriginalTime(2);
% 
%     V2 = OriginalVelocity(1);
%     V1 = OriginalVelocity(2);
% 
%     V(1) = OriginalVelocity(1);
% 
%     for i=1:1:nt                                % Resample loop
% 
%         if t(i)>T2
% 
%             j=j+1;
% 
%             T1 = T2;
%             V1 = V2;
% 
%             T2 = OriginalTime(j);
%             V2 = OriginalVelocity(j);
% 
%         end
% 
%         V(i) = V1 + (V2-V1)*(t(i)-T1)/(T2-T1); % Linear interpolation
% 
%     end
%     
     if (k==2)
         OriginalVelocity = 0.68*OriginalVelocity;
     end
        Combinedtime = [Combinedtime (OriginalTime + Combinedtime(end)+1)];
    CombinedVelocity = [CombinedVelocity (OriginalVelocity)];
end

figure(1)
plot(Combinedtime, CombinedVelocity)

figure(2)
plot(Combinedtime(2:end)-Combinedtime(1:end-1))


%%% Micro micromovements discrimination
Np = length(Combinedtime);
PointsList=[];
p1=1;
p2=0;
MicroMovCount=0;
DeltaVel=0;

for i=2:1:Np
    DeltaVel = CombinedVelocity(i)- CombinedVelocity(i-1);
    if (DeltaVel<0)&&(CombinedVelocity(i)==0)
        p2=i;
        PointsList = [PointsList; [p1 p2] ];
        MicroMovCount = MicroMovCount + 1;
        p1=p2;
    end
end


%%% New cycles creation
CycleLength=1000;

NewCycleTime=[0];
NewCycleVel =[0];

while (NewCycleTime(end)<CycleLength)
    A = randi(MicroMovCount);
    B = randi(MicroMovCount);
    
    CycleAVel = CombinedVelocity(PointsList(A,1):PointsList(A,2));
    CycleBVel = CombinedVelocity(PointsList(B,1):PointsList(B,2));
    
    Na = length(CycleAVel);
    Nb = length(CycleBVel);
    
    Nmax=max(Na,Nb);
    
    CycleAVel = [CycleAVel zeros(1,Nmax-Na)];
    CycleBVel = [CycleBVel zeros(1,Nmax-Nb)];
    
    CycleACoef = sign(CycleAVel);
    CycleBCoef = sign(CycleBVel);
    
    CycleDiv = CycleACoef+CycleBCoef+0.00001;
    
    
    CombinedCycleRaw = (CycleAVel+CycleBVel)./CycleDiv;
    CombinedCycleRaw(isnan(CombinedCycleRaw))=0;
    CombinedCycleRaw = CombinedCycleRaw + 20*rand - 10;
    CombinedCycleRaw(CombinedCycleRaw<0)=0;
    
    
    %%%Filtering
    Nkernel = 3;
    Kernel = ones(1,2*Nkernel+1)/(2*Nkernel+1);
    CombinedCycle = 0*CombinedCycleRaw;
    CombinedCycleRaw=[zeros(1,Nkernel) CombinedCycleRaw zeros(1,Nkernel)];
    
    for k=1:1:Nmax
        CombinedCycle(k) = sum(Kernel.*CombinedCycleRaw(k:2*Nkernel+k));
    end
    
    NewCycleTime = [NewCycleTime ((1:Nmax)+NewCycleTime(end))];
    NewCycleVel  = [NewCycleVel CombinedCycle];%+ 4*rand(1,Nmax) - 2 
    
end

NewCycleVel(NewCycleVel<0)=0;

figure(3)
plot(NewCycleTime,1.60934*NewCycleVel)
ylabel('Vel[km/h]')

figure(4)
plot(Combinedtime(1:end-1), (CombinedVelocity(2:end)-CombinedVelocity(1:end-1)),'b',NewCycleTime(1:end-1), (NewCycleVel(2:end)-NewCycleVel(1:end-1)),'r')

Time = NewCycleTime;
Vel  = NewCycleVel;

T = table(Time',Vel');

%save("CombinedCycleB.mat","Time","Vel")            %US06 %UDDS %WLTCClass2 %Manhattan %Jap1015 %LA92
%writetable(T,'CombinedCycleA.txt');

CycleVel   = 1.60934*CombinedVelocity/3.6;           %m/s
CycleTime  = Combinedtime;
CycleAccel = (CycleVel(2:end)-CycleVel(1:end-1))/1;


%%%%%%%%%% Cycle Features %%%%%%%%%%%
figure(5)
plot(CycleTime,CycleVel)

figure(6)
plot(CycleTime(2:end),CycleAccel)



%%% Micro micromovements discrimination
PointsList3 = [];
p1=0;
p2=0;
p3=0;

MicroMovCount=0;
DeltaVel=0;

for i=2:1:Np
    DeltaVel = CombinedVelocity(i)- CombinedVelocity(i-1);
    if (DeltaVel>0)&&(CombinedVelocity(i-1)==0)
        p2=i-1;        
    end
    if (DeltaVel<0)&&(CombinedVelocity(i)==0)
        p3=i-1;
        PointsList3 = [PointsList3; [p1 p2 p3] ];
        p1=p3;
    end
end

DeltaT1 = PointsList3(:,2) - PointsList3(:,1);
DeltaT3 = PointsList3(:,3) - PointsList3(:,2);

T1Medio = mean(DeltaT1);
T3Medio = mean(DeltaT3);

SigT1 = std(DeltaT1);
SigT2 = std(DeltaT3);











