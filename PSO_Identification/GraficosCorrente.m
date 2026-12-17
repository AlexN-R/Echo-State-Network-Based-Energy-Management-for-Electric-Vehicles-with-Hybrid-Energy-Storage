clear all
close all 

trat=1:18;

%Treinamento
%Idp  = [15.12 14.75 13.75 13.76 13.43 12.54 21.11 20.62 19.27 17.16 16.17 15.69 14.44 14.1 13.19 16.44 16.05 14.98];
Idp  = [15.12 14.75 13.75 13.76 13.43 12.54 21.11 20.62 19.27 17.16 16.17 15.69 13.46 13.15 12.31 14.75 14.41 13.48];
Iems = [20.23 19.72 18.36 19.39 18.90 17.60 25.45 24.84 23.18 23.16 22.60 21.09 18.47 18.03 16.84 19.92 19.44 18.13];

Ialg1 = [18.88 18.42 17.18 17.41 16.98 15.84 23.77 23.20 21.68 19.55 19.10 17.86 15.81 15.44 14.45 16.68 16.28 15.21];

%Ialg2 = [17.45 17.01 15.84 16.37 15.96 14.86 23.41 23.30 21.76 20.40 19.91 18.59 15.00 14.05 13.70 17.11 16.69 15.58];
Ialg2  = [17.32 16.89 15.73 16.11 15.70 14.63 23.90 23.33 21.78 20.31 19.82 18.50 14.74 14.40 13.47 16.97 16.56 15.46];

%Itec = [17.34 16.90 15.73 15.84 15.47 14.40 24.36 23.77 22.20 20.16 19.70 18.39 14.42 14.11 13.23 15.86 15.50 14.48];
%Itec  = [17.34 16.90 15.74 15.85 15.48 14.41 24.31 23.72 22.15 20.17 19.71 18.41 14.53 14.22 13.31 16.28 15.92 14.87];
Itec  = [16.47 16.06 14.97 15.35 14.97 13.96 24.03 23.46 21.91 19.60 19.13 17.86 14.98 14.63 13.68 17.41 17.02 15.88];

figure(99)
plot(trat,Idp,'-*b',trat,Iems,'-or','LineWidth',1)
hold on
plot(trat,Ialg1,'->y',trat,Ialg2,'-pentagra m')
hold on
plot(trat,Itec,'-xg','LineWidth',2)
legend('Dynamic Prog.','Only regulation','Technique 2','Technique 1','ESN')
xlim([0.5 18.5])
xlabel('treatment number')
ylabel('RMS current [A]')
title('Battery RMS current for different EMS approaches in the training set')
grid on
xticks(1:18)

AvgDeltaITec1 = mean((Iems-Itec));
AvgDeltaIAlg1 = mean((Iems-Ialg1));
AvgDeltaIAlg2 = mean((Iems-Ialg2));

AvgEffectTec1 = mean((Iems-Itec)./Iems);
AvgEffectAlg1 = mean((Iems-Ialg1)./Iems);
AvgEffectAlg2 = mean((Iems-Ialg2)./Iems);

AvgEffectDP = mean((Iems-Idp)./Iems);



%Validação

%Idp  = [15.12 14.75 13.75 13.76 13.43 12.54 21.11 20.62 19.27 17.16 16.17 15.69 13.46 13.15 12.31 14.75 14.41 13.48];
Iems = [5.31 5.18 4.94 6.89 6.72 6.41 33.73 32.60 31.00 32.59 31.51 29.96 17.05 16.63 15.84 25.25 24.61 23.43];

Ialg1 = [7.51 7.33 7.01 7.92 7.74 7.39 29.84 28.85 27.44 29.54 28.56 27.17 15.58 15.21 14.51 22.17 21.62 20.60];

%Ialg2 = [5.33 5.21 4.98 6.06 5.92 5.66 28.94 27.97 26.58 28.15 27.21 25.87 11.48 11.21 10.71 22.14 21.58 20.55];
Ialg2 = [5.45 5.32 5.09 6.17 6.03 5.76 28.68 27.73 26.35 27.96 27.03 25.70 11.04 10.79 10.30 21.54 21.00 20.00];

%Itec  = [8.15 8.00 7.67 8.21 8.12 7.81 29.61 28.62 27.22 28.86 27.87 26.49 15.31 14.91 14.21 24.23 23.61 22.48];
Itec  = [4.69 4.58 4.38 5.25 5.14 4.91 28.63 27.68 26.32 29.22 27.30 26.08 11.66 11.39 10.87 22.69 22.11 21.05];

figure(101)
plot(trat,Iems,'-or','LineWidth',1)
hold on
plot(trat,Ialg1,'->y',trat,Ialg2,'-pentagra m')
hold on
plot(trat,Itec,'-xg','LineWidth',2)
%legend('No EMS','Technique 1','Technique 2','ESN')
legend('Only regulation','Technique 2','Technique 1','ESN')
xlim([0.5 18.5])
xlabel('treatment number')
ylabel('RMS current [A]')
title('Battery RMS current for different EMS approaches in the validation set')
grid on
xticks(1:18)


AvgDeltaITec1Val = mean((Iems-Itec));
AvgDeltaIAlg1Val = mean((Iems-Ialg1));
AvgDeltaIAlg2Val = mean((Iems-Ialg2));

AvgEffectTec1Val = mean((Iems-Itec)./Iems);
AvgEffectAlg1Val = mean((Iems-Ialg1)./Iems);
AvgEffectAlg2Val = mean((Iems-Ialg2)./Iems);

%AvgEffectDPVal = mean((Iems-Idp)./Iems);

