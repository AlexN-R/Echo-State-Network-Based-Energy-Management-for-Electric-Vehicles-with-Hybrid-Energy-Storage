Cycle  = readtable('WLTC_CLASS_2.txt');

figure(1)
OriginalTime = table2array(Cycle(:,1))';              % in [s]
OriginalVelocity = table2array(Cycle(:,2))';



IndexVector=1:1:length(OriginalVelocity);
OneIndex = IndexVector(OriginalTime==1);

OriginalTime(OneIndex(2):end) = OriginalTime(OneIndex(2):end) + (OneIndex(2)-2);
OriginalTime(OneIndex(3):end) = OriginalTime(OneIndex(3):end) +  OneIndex(3)-(OneIndex(2));

figure(1)
plot(OriginalTime)

figure(2)
plot(OriginalTime(2:end)-OriginalTime(1:end-1))

figure(3)
plot(OriginalTime,OriginalVelocity)

Time= OriginalTime;
Vel = 0.621371*OriginalVelocity; %km/h to mph

T = table(Time',Vel');
writetable(T,'WLTC_CLASS_2mph.txt');
