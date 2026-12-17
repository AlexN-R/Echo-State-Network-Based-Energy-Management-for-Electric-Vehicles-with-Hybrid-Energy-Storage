close all
clear all

%%%% Tempo
dt=1;

t=0:1:2000;
i=0;

%%% Constante
Tmax=18000;

%%% Loop
Vel=[];
t=[];
Tempo=0;
while Tempo<Tmax
    %Ciclo pesado
    %T1 = round(150+20*2*(rand-0.5));
    %T2 = round(10.0 + 5*rand);
    %T3 = round(200+100*2*(rand-0.5));
    %T4 = round(10.0 + 5*rand);
    
    T1 = round( 10*rand + 15  );
    T2 = round( 10*rand + 7 );
    T3 = round( 20*rand + 20 );
    T4 = round( 10*rand + 7 );
    
    Ttotal=T1+T2+T3+T4;
    
    SegTime = Tempo+1:1:(Tempo+Ttotal);
    
    VelMax=10;
    SegVel=[ zeros(1,T1) 1:(9/(T2-1)):10 10*ones(1,T3) 9:-(9/(T4-1)):0];  
    SegSine  = 2*sin(2*pi*(1:1:Ttotal)/(4*T2));                     
    SegRudio = 1*2*(rand(1,Ttotal)-0.5);                            
    
    %VelMax=30;
    %SegVel   = [ zeros(1,T1) 1:((VelMax-1)/(T2-1)):VelMax VelMax*ones(1,T3) VelMax:-((VelMax-1)/(T4-1)):0]; %Pesado
    %SegSine  = 1*sin(2*pi*(1:1:Ttotal)/(4*T2));
    %SegRudio = 2*2*(rand(1,Ttotal)-0.5);
    
    SegSum = SegVel + 1*SegSine + 1*SegRudio ;
    %SegSum = SegSine;
    
    Vel = [Vel SegSum];
    t   = [t SegTime];
    
    Tempo = Tempo+Ttotal;
end

figure(1)
plot(t,Vel)

Vel(Vel>31) = 31;
Vel(Vel>12) = 12;

Vel=Vel-2;


Vel(Vel<0) = 0;

figure(2)
plot(t,Vel)


Nt=t(end);
   
VelFilt = 0*Vel;
DelVelFilt = 0*Vel;
Dist = 0*Vel;

Tau=3*2*pi;       %0.5*2*pi; %1.5*2*pi;

for i=2:1:Nt
    if (Vel(i)-Vel(i-1))>0
        %Tau=4*2*pi; %Heavy
        Tau=0.3*2*pi;
        
    else
        %Tau=4*2*pi; %Heavy
        Tau=0.3*2*pi;
    end
    
    DelVelFilt(i) = ( Vel(i) - VelFilt(i-1) )/Tau;
    VelFilt(i) = VelFilt(i-1) + 1*DelVelFilt(i);
    Dist(i) = Dist(i-1) + VelFilt(i)*1;
    
end

t(Dist>50000)=[];
Vel(Dist>50000)=[];
VelFilt(Dist>50000)=[];
Dist(Dist>50000)=[];

figure(3)
plot(t,Vel,'b',t,VelFilt,'r')


A = Vel(2:end)-Vel(1:end-1);
Afilt = VelFilt(2:end)- VelFilt(1:end-1);

figure(4)
plot(t(2:end), A,'b', t(2:end), Afilt,'r')

figure(5)
plot(t,Dist,'b')


%SavingCycle
Var1 = t;
Var2 = VelFilt;

%save("HeavyCycleMeterPerSec.mat","Var1","Var2") 
%save("LightCycleMeterPerSec.mat","Var1","Var2") 























