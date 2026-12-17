clear all
close all 

x=-1:0.01:2;
y=x;
y(x>0)=0;
y(x>0.8)=x(x>0.8)-0.8;

figure(1)
plot(x,y,'LineWidth',1.5)
xlabel('P_{l}')
ylabel('P_{sc, neu}')
title('Flowchart 2 supercapacitor control curve')
xlim([-1 2])
ylim([-1 1])
hold on
plot([-1 2],[0 0],'k',[0 0],[-1 1],'k')
hold on;
plot(0.8, 0, 'k.', 'MarkerSize', 10, 'LineWidth', 2);
text(0.8, 0-0.1, sprintf('P_{k}', 1));  % escreve ao lado do ponto
hold on
plot(1.975, 0, '>', 'MarkerSize', 5, 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k');
hold on
plot(0, 0.975, '^', 'MarkerSize', 5, 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k');
set(gca, 'XTick', 0, 'YTick', 0);

%%%%%%%%%%%%

x=-1:0.01:2;
y=x;
y(x<0)=0;
y(x>0.8)=0.8;

figure(2)
plot(x,y,'LineWidth',1.5)
xlabel('P_{l}')
ylabel('P_{b, neu}')
title('Flowchart 2 battery control curve')
hold on
plot([-1 2],[0 0],'k',[0 0],[-1 1],'k') % Eixos

plot([0 0.8],[0.8 0.8],'k--',[0 0],[-1 1],'k')%Linhas
plot([0.8 0.8],[0 0.8],'k--',[0 0],[-1 1],'k')%Linhas

plot(0, 0.8, 'k.', 'MarkerSize', 10, 'LineWidth', 2);%Pontos
text(-0.15, 0.8, sprintf('P_{k}', 1));  
plot(0.8, 0, 'k.', 'MarkerSize', 10, 'LineWidth', 2);
text(0.8, 0-0.1, sprintf('P_{k}', 1));  


plot(1.975, 0, '>', 'MarkerSize', 5, 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k');
plot(0, 0.975, '^', 'MarkerSize', 5, 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k');
set(gca, 'XTick', 0, 'YTick', 0);


%%%%%%%%%%%%

x=-1:0.01:2;
y(y>-1000)=0.8;

figure(3)
plot(x,y,'LineWidth',1.5)
xlabel('P_{l}')
ylabel('P_{b, neu}')
title('Flowchart 1 battery control curve')
hold on
plot([-1 2],[0 0],'k',[0 0],[-1 1],'k') % Eixos

%plot([0 0.8],[0.8 0.8],'k--',[0 0],[-1 1],'k')%Linhas
%plot([0.8 0.8],[0 0.8],'k--',[0 0],[-1 1],'k')%Linhas

plot(0, 0.8, 'k.', 'MarkerSize', 10, 'LineWidth', 2);%Pontos
text(-0.15, 0.70, sprintf('P_{k}', 1));  
%plot(0.8, 0, 'k.', 'MarkerSize', 10, 'LineWidth', 2);
%text(0.8, 0-0.1, sprintf('P_{k}', 1));  


plot(1.975, 0, '>', 'MarkerSize', 5, 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k');%setas
plot(0, 0.975, '^', 'MarkerSize', 5, 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k');
set(gca, 'XTick', 0, 'YTick', 0);



%%%%%%%%%%%%

x=-1:0.01:2;
y=x-0.8;

figure(4)
plot(x,y,'LineWidth',1.5)
xlabel('P_{l}')
ylabel('P_{sc, neu}')
xlim([-1 2])
ylim([-1 1])
title('Flowchart 1 supercapacitor control curve')
hold on
plot([-1 2],[0 0],'k',[0 0],[-1 1],'k') % Eixos

%plot([0 0.8],[0.8 0.8],'k--',[0 0],[-1 1],'k')%Linhas
%plot([0.8 0.8],[0 0.8],'k--',[0 0],[-1 1],'k')%Linhas

plot(0, -0.8, 'k.', 'MarkerSize', 10, 'LineWidth', 2);%Pontos
text(-0.15, -0.75, sprintf('P_{k}', 1));  
plot(0.8, 0, 'k.', 'MarkerSize', 10, 'LineWidth', 2);
text(0.8, 0-0.1, sprintf('P_{k}', 1));  


plot(1.975, 0, '>', 'MarkerSize', 5, 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k');
plot(0, 0.975, '^', 'MarkerSize', 5, 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k');
set(gca, 'XTick', 0, 'YTick', 0);
%%%%%%



%%%%%%%%%%%%
x=-1:0.01:2;
y1=0.8*ones(1,length(x));
y2=x-0.8;

figure(5)
plot(x,y1,'b',x,y2,'r--','LineWidth',1.5)
xlabel('P_{l}')
ylabel('storage device power')
xlim([-1 2])
ylim([-1 1])
title('Flowchart 1 HESS control curves')
legend('P_{b, neu}','P_{sc, neu}')
hold on
plot([-1 2],[0 0],'k',[0 0],[-1 1],'k', 'HandleVisibility', 'off') % Eixos

plot(0, -0.8, 'k.', 'MarkerSize', 10, 'LineWidth', 2, 'HandleVisibility', 'off');%Pontos
text(0+0.03, -0.8-0.07, sprintf('P_{flow}', 1));  
plot(0.8, 0, 'k.', 'MarkerSize', 10, 'LineWidth', 2, 'HandleVisibility', 'off');
text(0.8+0.03, 0-0.07, sprintf('P_{flow}', 1));
plot(0, 0.8, 'k.', 'MarkerSize', 10, 'LineWidth', 2, 'HandleVisibility', 'off');
text(0+0.03, 0.8-0.07, sprintf('P_{flow}', 1));

plot(1.975, 0, '>', 'MarkerSize', 5, 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k', 'HandleVisibility', 'off');%Setas
plot(0, 0.975, '^', 'MarkerSize', 5, 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k', 'HandleVisibility', 'off');
set(gca, 'XTick', 0, 'YTick', 0);



