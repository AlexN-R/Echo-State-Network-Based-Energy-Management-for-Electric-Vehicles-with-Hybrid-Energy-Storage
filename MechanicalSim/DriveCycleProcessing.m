clear all 
close all

%%%%
Cycle  = readtable('ManhattanBusCycle10Hz.csv');

OriginalTime = Cycle.Var1';                 % in [s]
OriginalVelocity = Cycle.Var2';   

Nt = length(OriginalTime);

%%%% Filtering

NewTime = 0:OriginalTime(end)/Nt:OriginalTime(end);

dt = NewTime(2)-NewTime(1);

Nt = length(NewTime);

dNewVel = 0*NewTime;
 NewVel = 0*NewTime;

for i=2:1:Nt-1
    dNewVel(i) = (OriginalVelocity(i)-NewVel(i-1))/(0.2);
    NewVel(i)  = NewVel(i-1) + dt*dNewVel(i);
end

%%%% Image
figure(1)
plot(OriginalTime,OriginalVelocity)

figure(2)
plot(OriginalTime,OriginalVelocity,'b',NewTime,NewVel,'r')


%%%Reshape
%NewTime2 = reshape(OriginalTime(1:end-1),[5,2]);
NewTime2 = zeros(1,1089);
 NewVel2 = zeros(1,1089);
 
SamplePos=1;

for i=0:1:1088
    TimeVector = OriginalTime(OriginalTime==i);
     VelVector = OriginalVelocity(OriginalTime==i);
     
     NewTime2(i+1) = TimeVector(SamplePos);
     NewVel2(i+1)  = VelVector(SamplePos);
     
end

figure(3)
plot(OriginalTime,OriginalVelocity,'b',NewTime2,NewVel2,'r')

figure(4)
plot(NewTime2,NewVel2,'r')

%SavingCycle
Var1 = NewTime2;
Var2 = NewVel2;

%save("ManhattanCycle.mat","Var1","Var2") 

