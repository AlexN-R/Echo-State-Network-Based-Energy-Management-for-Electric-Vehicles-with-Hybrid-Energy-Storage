clear all
close all 

trat=1:18;

%Treinamento
%Idp  = [16.17 16.05 15.44 13.84 13.80 13.28 21.56 21.31 20.54 18.65 18.47 17.74 14.13 13.91 13.24 15.32 15.69 14.71];
Idp  = [16.17 16.05 15.44 13.84 13.80 13.28 21.56 21.31 20.54 18.65 18.47 17.74 14.13 13.91 13.24 15.32 15.69 14.71];

Iems = [20.12 19.87 19.05 19.29 19.05 18.26 25.32 25.02 24.03 23.05 22.77 21.86 18.37 18.15 17.45 19.81 19.58 18.80];%rEGULATION

Ialg1 = [18.78 18.56 17.81 17.32 17.11 16.42 23.65 23.37 22.45 19.46 19.23 18.49 15.72 15.55 14.96 16.59 16.39 15.76];%TROCADO NA IMAGEM

Ialg2  = [17.22 17.02 16.32 16.02 15.82 15.17 23.78 23.50 22.57 20.20 19.97 19.18 14.67 14.50 13.95 16.88 16.68 16.02];

%Itec  = [17.15 16.94 16.25 16.29 16.09 15.44 23.60 23.32 22.40 17.48 17.28 16.62 14.17 14.01 13.48 16.68 16.48 15.84];%ESN
Itec   = [17.15 16.94 16.25 16.29 16.09 15.44 23.60 23.32 22.40 18.78 18.58 17.92 14.17 14.01 13.48 16.68 16.48 15.84];%ESN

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
Iems  = [5.23 5.17 5.00 6.78 6.70 6.49 33.07 32.51 31.41 31.90 31.42 30.36 16.79 16.59 16.04 24.85 24.54 23.72];

Ialg1 = [7.40 7.32 7.09 7.81 7.72 7.47 29.21 28.78 27.80 28.91 28.49 27.52 15.35 15.17 14.68 21.82 21.56 20.85];

%Ialg2 = [5.33 5.21 4.98 6.06 5.92 5.66 28.94 27.97 26.58 28.15 27.21 25.87 11.48 11.21 10.71 22.14 21.58 20.55];
Ialg2 = [5.37 5.31 5.15 6.08 6.01 5.82 28.07 27.65 26.71 27.37 26.96 26.04 10.88 10.76 10.42 21.20 20.94 20.25];

%Itec  = [8.15 8.00 7.67 8.21 8.12 7.81 29.61 28.62 27.22 28.86 27.87 26.49 15.31 14.91 14.21 24.23 23.61 22.48];
Itec  = [4.50 4.49 4.31 5.08 5.02 4.87 28.24 27.82 26.87 28.21 27.79 26.84 11.28 11.16 10.80 22.03 21.76 21.03];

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

