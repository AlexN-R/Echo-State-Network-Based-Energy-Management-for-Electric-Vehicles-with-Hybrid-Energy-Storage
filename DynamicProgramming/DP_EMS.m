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

clear all

% Power load time serie  
    load('PowerLoad_US06_TrackB_1Sec.mat');   % Cycle
    PlDis = 0;                                % Discretized load power
    LoadCoord = 0;                            % Discretized load power coordinate
    
% Time Vectors
    dt=t(2)-t(1);                             % Delta Time
    Nt=length(t);                             % Time vector length

% Limits and discretization
    Xmax = [ 0.50; 0.97];                    % SoCb and SoCc maximum limit
    Xmin = [ 0.48; 0.37];                    % SoCb and SoCc minimum limit
    
    Nxres = [999; 999];                       % State resolution 499 999(padrão)
    DeltaX = (Xmax-Xmin)./(Nxres-1);          % State step size
    
    
    Umax = [12500];% 55000                    % Control action maximum value (Battery power) max(Pload)
    Umin = [-100];%-55000                     % Control action minimum value
    
    Nures = [31];                             % Control action resolution 21(padrão)
    DeltaU = (Umax-Umin)./(Nures-1);          % Control action step size
    
    
    Plmax = [ max(Pload) + 1];                % Pertubation maximum value (Load Power)
    Plmin = [ min(Pload) - 1];                % Pertubation minimum value 
    
    Nlres = [Nures];                             % Pertubation resolution
    DeltaPl = (Plmax-Plmin)./(Nlres-1);       % Perturbation step size
    
% State Vectors
    Nd = 2;                    % State dimension number
    Ns = Nxres(1)*Nxres(2);    % Total number of states
    
    X1  = zeros(Nd,1);         % Current continous State
    X2  = zeros(Nd,1);         % Next continous State
    
    X2dis = zeros(Nd,1);       % Next discrete State
    
    Xcoord1 = zeros(Nd,1);     % Current State coordinates
    Xcoord2 = zeros(Nd,1);     % Next State coordinates
        
    Nu = 1;                    % Input vector dimension
    U = zeros(Nu,1);           % Input vector
    
    Yref = zeros(1,Nt);        % Output reference

    X0 = [Xmax(1);  0.74];        % Initial State
% Dynamic programming Matrix
     StateTransitions = zeros(Ns,Nures*Nlres,'single');     % Matrix that stores every state transition for every input
       StateTransCost = zeros(Ns,Nures*Nlres,'single');     % Matrix that stores every state transition cost
       %StateTransCost = zeros(Ns,Nures);                   % Matrix that stores every state transition cost
       
      ControlPolicies2 = zeros(Ns,Nt,'single');             % Every possível optimal control policy 
    
    StatePrevious = zeros(Ns,Nt,'single');                  % Matrix that stores the previous state that lead to the current state
        
              Cost = 0;                                     % Instant transition cost
    TrajectoryCost = 0;                                     % Cost of a particular trajectory
    CostAcumullated1 = zeros(Ns,1);                         % Acumullated cost until the iteration begining
    CostAcumullated2 = (10^99)*ones(Ns,1);                  % Acumullated cost at the iteration end
    
    StateIndex1 = 1;                                        % Current State position within StateTransitions matrix
    StateIndex2 = 1;                                        % Next State position within StateTransitions matrix
      
    ControlIndex = 1;                                       % Control position within StateTransitions matrix
    ControlLoadIndexTable = zeros(Nures,Nlres);             % Table that relates every pair control/perturbation to a index
    LoadIndex=1;                                            % Cardinal index of every possible perturbation
    
    
    IndexToStateTable = zeros(Nd+1,Ns);                     % Matriz that relates every state index to a discretized state
    
         OptimalU = zeros(1,Nt);                            % Optimal control policy
    OptimalXIndex = zeros(1,Nt);                            % Index sequence of the optimal policy
         OptimalX = zeros(Nd,Nt);                           % Optimal sequence os states
         
         OptimalY = zeros(7,Nt);                            % Optimal outputs
         % YXUmap = zeros(Ns,Nures);                        % O mapa é função da saída e da perturbação
        
           YXUmap = zeros(Ns,Nures*Nlres,'single');         % Map that correlates every state/input/perturbation to a output
         
         
    TerminalState1 = zeros(Ns,1);                           % Terminal state of the active trajectories in last iteration
    TerminalState2 = zeros(Ns,1);                           % Terminal state of the active trajectories in current iteration
    
    TerminalStateList1 = zeros(Ns,1);                       % Terminal states listed in order at the iteration begining
    TerminalStateList2 = zeros(Ns,1);                       % Terminal states listed in order at the iteration end
    
    Nact1 = 1;                                              % Total active trajectories at the iteration begining
    Nact2 = 0;                                              % Total active trajectories at the iteration end
    
    Cost=0;                                                 % Cost of a particular state transition
    
% Index To State Table construction
    k=1;
    for i=1:1:Nxres(1)        
       for j=1:1:Nxres(2)
            %Xcoord1 = [i;j];
            Xcoord1 = [j;i];
            IndexToStateTable(:,k) = [Xcoord1;k];
            k = k+1;
       end       
    end
    k=1;
    for i=1:1:Nures     
       for j=1:1:Nlres
            ControlLoadIndexTable(i,j)=k;
            k = k+1;
       end       
    end
    
% Time Loop

Xcoord2 = round( ((X0 - Xmin)./DeltaX) + 1 );                  % Initiation
IndexInitialState = CoordToStateIndex(Xcoord2,Nxres);

TerminalStateList1(1) = IndexInitialState;
TerminalState1(IndexInitialState)  = IndexInitialState;


    for i=1:1:Nt-1                                                    % Time loop for every instant 
       i
       for j=1:1:Nact1                                                % For every active trajectory
           %j
           StateIndex1 = TerminalStateList1(j);                    % Search the final state in the trajectories       
               Xcoord1 = IndexToStateTable(1:2,StateIndex1);         % Convert its index in coordinates
                          
           [X1] = CoordToState(Xcoord1,Xmin,DeltaX);                 % Convert its coordinates in actual state
           
           TrajectoryCost = CostAcumullated1(StateIndex1);
                      
           LoadCoord = round((Pload(i)-Plmin)/(DeltaPl))+1;
               PlDis = (LoadCoord-1)*DeltaPl + Plmin; 
           
               
           for k=1:1:Nures                                           % For every possible input
               ControlIndex = ControlLoadIndexTable(k,LoadCoord);
               % Known transition verification
               if (StateTransitions(StateIndex1,ControlIndex)==0)                         
                                                                                % Case if this transition is unknown
                    U = Umin + (k-1)*DeltaU;                                    % Build the control vector 
                    
                    %[X2,Y] = FuncPlantDisc(X1,U,dt,Xmin,DeltaX);               % Submit the control to the plant at state X1
                    %[Y,X2] = FuncElecSimSimpV2(X1,U,Pload,dt)
                    [Y,X2] = FuncElecSimSimpV3(X1,U,PlDis,dt,Xmin,DeltaX);
                    
                    Xcoord2 = round( ((X2-Xmin)./DeltaX)+1);                    % State discretization
                    
                    if(i==25)
                        asd=0;
                        %Y = [ Vb_int; Vc_int; Ib; Ic; Pb; Pc; ErrorFlag];
                    end
                    
                    if (sum(Xcoord2 > Nxres)>0)||(sum(Xcoord2 < ones(Nd,1))>0)||(Y(7)>0)   % Do the coordinates exceed the range?
                        StateIndex2=-1;                                                    % If so, that is a invalid transition
                        Cost=10^99;
                    else
                        [StateIndex2] = CoordToStateIndex(Xcoord2,Nxres);                  % Else, find the new state index
                        %Cost = (Y(3))^2; %Corrente quadrática
                        Cost = abs(Y(3)); %Corrente abs
                        %YXUmap(StateIndex2,k) = Y(3);
                        YXUmap(StateIndex2,ControlIndex) = Y(3);
                    end
                    %Y = [ Vb_int; Vc_int; Ib; Ic; Pb; Pc; ErrorFlag];
                    
                    StateTransitions(StateIndex1, ControlIndex) = StateIndex2;             % State transition assignment
                    StateTransCost(StateIndex1, ControlIndex)   = Cost;                               % Cost neste caso o custo não é fixo(Vai salvar o Y)
               
               else                                                                        % Case if this transition is known ***
                   
                   StateIndex2 = StateTransitions(StateIndex1,ControlIndex);
                   %Y = YXmap(StateIndex2); 
                   %Cost = (StateTransCost(StateIndex1,k)-Y)^2;
                   %Cost = StateTransCost(StateIndex1,k);           % ***
                   Cost = StateTransCost(StateIndex1,ControlIndex);           % ***
               end
               
               if(StateIndex2==10151)
                   asd=0;
               end
               %qwe = [qwe StateIndex2];
               
               %StateIndex2
               % Trajectory assignment
               if (StateIndex2>0)
                   
                    if(TrajectoryCost+Cost) < CostAcumullated2(StateIndex2)
                        %    TrajectoriesCost2(StateIndex2,(i)) = TrajectoryCost + Cost;
                        % StateTrajectories2(StateIndex2,(1:i)) = [ StateTrajectories1(StateIndex1,(1:i-1)) StateIndex2];
                        %   ControlPolicies2(StateIndex2,1:(i)) = [ ControlPolicies1(StateIndex1,1:(i-1)) k ];
                        
                        CostAcumullated2(StateIndex2) = TrajectoryCost + Cost;
                        % ControlPolicies2(StateIndex2,i) = [ k ];        %Política aplicada antes que trouxe até esse estado
                        ControlPolicies2(StateIndex2,i+1) = [ k ];        %Política aplicada antes que trouxe até esse estado
                        
                        StatePrevious(StateIndex2,i+1) = StateIndex1;
                        
                        if(TerminalState2(StateIndex2)==0)                            
                            Nact2=Nact2+1;
                            TerminalState2(StateIndex2)=1;
                            TerminalStateList2(Nact2)=StateIndex2;                            
                        end
                        
                    end
               end
               
               
           end
           
       end
       %figure(89)
       %plot(1:101,qwe(1,:),'b',1:101,qwe(2,:),'r')
       
       TerminalState1     = TerminalState2;
       TerminalStateList1 = TerminalStateList2;
       Nact1 = Nact2;
       
       TerminalState2     = 0*TerminalState2;
       TerminalStateList2 = 0*TerminalStateList2;
       Nact2 = 0;
       
       CostAcumullated1 = CostAcumullated2;
       
       CostAcumullated2 = (10^99)*ones(Ns,1);
       
       %StateTrajectories1(:,(1:i)) = StateTrajectories2(:,(1:i));
       %ControlPolicies1(:,(1:i))   = ControlPolicies2(:,(1:i));
       
       %TrajectoriesCost1  = TrajectoriesCost2;
       %StateTrajectories1 = StateTrajectories2;
       %ControlPolicies1   = ControlPolicies2;
       %qwe = [];
    end


% Results
close all

CostMinimum = min(CostAcumullated1);                           
PositionCostMinimum = find(CostAcumullated1==CostMinimum);

StateIndex2=PositionCostMinimum(1);
StateIndex1=PositionCostMinimum(1);
OptimalUIndex = zeros(1,Nt);

for i=1:1:Nt-1
    i
    OptimalXIndex(Nt-i+1)=(StateIndex2);
     Xcoord1 = IndexToStateTable(1:2,StateIndex2); 
    OptimalX(:,Nt-i+1) = Xmin + (Xcoord1-1).*DeltaX;
    
    OptimalUIndex(Nt-i+1) =  ControlPolicies2(StateIndex2,Nt-i+1);
    OptimalU(Nt-i+1)  = Umin + ( ControlPolicies2(StateIndex2,Nt-i+1) - 1)*DeltaU; 
    OptimalY(Nt-i+1)  = YXUmap(StateIndex2,OptimalUIndex(Nt-i+1));
       
    StateIndex2 = StatePrevious(StateIndex2,Nt-i+1);
    
end

OptimalXIndex(1)=IndexInitialState;
OptimalX(:,1) = X0;

for i=2:1:Nt-1
   
     LoadCoord = round((Pload(i-1)-Plmin)/(DeltaPl))+1;
         PlDis = (LoadCoord-1)*DeltaPl + Plmin;                
        [OptimalY(:,i),asd] = FuncElecSimSimpV3(OptimalX(:,i-1), OptimalU(:,i-1),PlDis,dt,Xmin,DeltaX);
end


Nk=2;
Kernel=ones(1,2*Nk+1)/(2*Nk+1);
OptimalUFilt = 0*OptimalU;

OptimalUExt=[zeros(1,Nk) OptimalU zeros(1,Nk)];

for i=1:1:Nt
    i
    OptimalUFilt(i) = sum(OptimalUExt(i:i+2*Nk).*Kernel);
end
%OptimalUFilt = OptimalUFilt(Nk,end-Nk);
    
    TestX = zeros(Nd,Nt);
    TestY = zeros(7,Nt);
    TestX(:,1) = X0;
    
   TestX2 = zeros(Nd,Nt);
   TestY2 = zeros(7,Nt);    
   TestX2(:,1) = X0;
    
TestXFilt = zeros(Nd,Nt);
TestYFilt = zeros(7,Nt);
TestXFilt(:,1) = X0;

TestXFilt2 = zeros(Nd,Nt);
TestYFilt2 = zeros(7,Nt);
TestXFilt2(:,1) = X0;

for i=2:1:Nt-1
                LoadCoord = round((Pload(i-1)-Plmin)/(DeltaPl))+1;
               PlDis = (LoadCoord-1)*DeltaPl + Plmin; 
               
                %[Y,X2] = FuncElecSimSimpV3(X1,U,PlDis,dt,Xmin,DeltaX);
            %[TestX(:,i),TestY(i)] = FuncPlantDisc(TestX(:,i-1), OptimalU(:,i),dt,Xmin,DeltaX);
            [TestY(:,i),TestX(:,i)] = FuncElecSimSimpV3(TestX(:,i-1), OptimalU(:,i),PlDis,dt,Xmin,DeltaX);
            
          %[TestX2(:,i),TestY2(i)] = FuncPlant(TestX2(:,i-1),OptimalU(:,i),dt);
          [TestY2(:,i),TestX2(:,i)] = FuncElecSimSimpV3(TestX2(:,i-1),OptimalU(:,i),Pload(i-1),dt,Xmin,DeltaX);
          
    %[TestXFilt(:,i) , TestYFilt(i)] =     FuncPlant( TestXFilt(:,i-1),OptimalUFilt(:,i),dt);     
    [TestYFilt(:,i), TestXFilt(:,i)] =     FuncElecSimSimpV3( TestXFilt(:,i-1),OptimalUFilt(:,i),Pload(i-1),dt,Xmin,DeltaX);     
    
    %[TestXFilt2(:,i),TestYFilt2(i)] = FuncPlantDisc(TestXFilt2(:,i-1),OptimalUFilt(:,i),dt,Xmin,DeltaX); 
    [TestYFilt2(:,i), TestXFilt2(:,i)] = FuncElecSimSimpV3(TestXFilt2(:,i-1),OptimalUFilt(:,i),Pload(i-1),dt,Xmin,DeltaX); 
            
end

%Y = [ Vb_int; Vc_int; Ib; Ic; Pb; Pc; ErrorFlag];
figure(1)
plot(t,OptimalY(3,:),'b',t,OptimalY(4,:),'r',[1 t(end)],[0 0],'k')
legend('Ib','Ic')
title('correntes')

figure(2)
plot(t,OptimalU,'b',t,OptimalY(6,:),'r',t,Pload,'g',[1 t(end)],[0 0],'k')
legend('Bat','Cap','Load')
title('power')

figure(3)
plot(t,OptimalX(1,:),'r',t,OptimalX(2,:),'b')
hold on
plot([t(1) t(end)],[0.37 0.37],'--g')
legend('SoCb','SoCc','')
title('SOC')

figure(4)
plot(t,OptimalU,'b',t,TestY(6,:),'r')
legend('bat','cap')
title('Control ')

%Y = [ Vb_int; Vc_int; Ib; Ic; Pb; Pc; ErrorFlag];
figure(5)
plot(t,OptimalY(5,:),t,OptimalY(6,:))
legend('Pb','Pc')
title('power')


figure(6)
plot(t,TestY(3,:),'r',t,TestY(4,:),'b',[t(1) t(end)],[0 0],'k')
legend('ibat','icap')
title('correntes')
ylim([-200 200])

figure(7)
plot(t,TestY(7,:))
legend('erro flag')
title('erro')

figure(8)
plot(t,TestX(1,:),'rx-',t,TestX(2,:),'bx-',t,OptimalX(1,:),'r',t,OptimalX(2,:),'b')
legend('SoCBtest','SoCCtest','SoCBideal','SoCCideal')
title('Test X')

figure(9)
plot(t,OptimalY(5,:),'b',t,OptimalY(6,:),'r',t,Pload,'g',[1 t(end)],[0 0],'k')
legend('Bat','Cap','Load')
title('power')

 Pb = OptimalY(5,:);
 Pc = OptimalY(6,:);
% save("OptU500X81U.mat","t","Pb","Pc")
% save("OptU_WLTCClass2_track1_0p55SOCb_451X71U_.mat","t","Pb","Pc")
% save("OptU_UDDS_trackA_0p25SOCb_451X71U_.mat","t","Pb","Pc")US06
% save("OptU_USO6_track2_0p85SOCb_451X71U_.mat","t","Pb","Pc")
% save("OptU_UDDS_trackA_0p25SOCb_499X51U_.mat","t","Pb","Pc")
% save("OptU_UDDS_trackA_0p25SOCb_499X51U_Iabs.mat","t","Pb","Pc")
