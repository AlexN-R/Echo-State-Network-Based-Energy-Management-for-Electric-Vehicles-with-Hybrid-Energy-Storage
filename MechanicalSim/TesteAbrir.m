Cycle = readtable("WLTC_CLASS_2.txt");

OriginalTime = Cycle.time;                 % in [s]
OriginalVelocity = Cycle.V; 

figure(1)
plot(OriginalTime,OriginalVelocity)

Time = OriginalTime;
Time(591:end) = Time(591:end)+589;
Time(1024:end) = Time(1024:end)+433;

figure(2)
plot([1:1478],OriginalTime,[1:1478],Time)

figure(2)
plot(Time,OriginalVelocity)

V=OriginalVelocity;

Var1=Time;
Var2=V;


%save("WLTC_CLASS_2.mat","Var1","Var2")

%Cycle2 = readtable("WLTC_CLASS_2V2.txt");














