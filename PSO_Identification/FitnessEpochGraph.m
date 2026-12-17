Dados = load("BestFitEpoch_12_07.mat");

Dados = Dados.BestFitIterEpoch;

MaxDados = max(Dados);
MinDados = min(Dados);
AvgDados = mean(Dados);

iter=1:1:500;

K=10^9;

figure(1)

plot(iter,Dados/K,'Color',[0.9 0.8 0.8],'LineWidth',0.5)
hold on
h(1) = plot(iter,AvgDados/K,'Color','b','LineWidth',2);
h(2) = plot(iter,MaxDados/K,'Color','r','LineStyle','-.','LineWidth',1);
h(3) = plot(iter,MinDados/K,'Color','r','LineStyle','-.','LineWidth',1);
legend(h, {'Average fitness','Max. fitness value','Min. fitness value'})

xlabel('Iterations')
ylabel('Squared Error [GW^2]')
title('Swarm fitness reduction for 32 epochs')
grid on