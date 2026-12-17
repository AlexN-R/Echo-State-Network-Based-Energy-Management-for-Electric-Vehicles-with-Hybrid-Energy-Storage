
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
rng('shuffle')
%%% Load the training cycle
%cycle = load("TrainingSetComposed.mat");
%cycle = load("TrainingTreatment18_DT0p5s.mat");
cycle = load("TrainingSetComposed_DT0p5s.mat");
 
t          = cycle.t;                % time [s](1:16435) (13696:23641) (16435:end)(1:2362) (1:23627)
Vel        = cycle.Vel;              % Velocity [m/s]
Theta      = cycle.Theta;            % Track angle [rad]
Pload      = cycle.Pload;            % Load Power [W]
SoCb       = cycle.SoCb;             % State of charge [%]
SoCc       = cycle.SoCc;             % State of charge [%]
Vdc_Error  = cycle.Vdc_error;        % Voltage [V]
Pb_neuOtm  = cycle.Pb_neu;           % Battery power neural component [W]
Pc_neuOtm  = cycle.Pc_neu;           % Capacitor power neural component [W]
ResetFlag  = cycle.ResetFlag;        % Reset flag []

dt = t(3)-t(2);
Nt=length(t);

%%% Time series filtering
[VelFilt] = MovingAVGFilterBasic(Vel,200,ResetFlag);
[Pb_neuOtm,Pb_neuOtmHF,Pb_neuOtmLF] = MovingAVGFilterSeparator(Pb_neuOtm,40,600,t,ResetFlag);

%[Pc_neuOtm,Pc_neuOtmHF,Pc_neuOtmLF] = MovingAVGFilterSeparator(Pc_neuOtm,5,50,t,ResetFlag);
%[Pb_neuOtm] = MovingAVGFilter(Pb_neuOtm,Nt,40);
[Pc_neuOtm] = MovingAVGFilter(Pc_neuOtm,Nt,5);

%Pb_neuOtm(Pb_neuOtm>=5000)=5000; %Base
%Pb_neuOtm = Pb_neuOtm - 5000;  %Auxiliar
Pb_neuOtm(Pb_neuOtm<2000) = 2000;  %Auxiliar
%Pb_neuOtm = Pb_neuOtm - 5300;

%Pb_neuOtm = Pb_neuOtmLF;
%Pb_neuOtm = Pb_neuOtmHF;
%Pb_neuOtm(Pb_neuOtm>=3000) = 3000;

%figure(766)
%plot(t,(VelFilt/max(VelFilt)),'r',t,Pb_neuOtmLF/max(Pb_neuOtmLF),'b')

%figure(768)
%plot(t,Pb_neuOtmHF,'b')
%%% Neural Network size %%%

Nin  = 21;                               % Neural network input dimension 2*[SoCb;SoCc;Theta;VdcError] ; 5*[Pl;Vel] 2*4+5*2;
Nout = 8;                                % Neural network output dimension

Nbus = 48;                               % Total number os elements in the bus
Nres = Nbus - (Nin+1);                   % Resevoir neurons

Nw = 6;                                  % Neuron individual connection
NetSizes = [Nin,Nres,Nout];              % Echo Network dimensions

%%% Capacitor and EMS action 
%capON=1;                                 
% Capacitor action (ON=1)
%emsON=1;                                                    % EMS action (ON=1)

%%% Opmization %%%

    % Opmization dimension
    Ne = 1;                                                 % Epoch      %32
    Ni = 1;                                                % Iterations %100
    Np = 11;                                                 % Particles  %20
    Nd = (Nres)*(2*Nw+1);                                    % Dimensões
    
   % PSO Constants 
    u0 = 1.05;                                                % Initual inertial value 1.2                
    uf = 0.8;                                                % Final inertial value 0.8 0.2

    c1 = 2.05;                                               % Cognitive coefficient 2.05; 
    c2 = 2.05;                                               % Social coefficient 2.05; 
                                    
                                                             % Displacement constants
    WLim = 2;                                                % Space limit %40
    DeltaWMax = 2;                                           % Maximum displacement 40
    
    wLimAddr = Nbus-1;                                       % Addres Space limit
    DeltaWAddrMax = 2*round(Nbus/2);                         % Addres Maximum displacement
    
     
                                                             % Initial sort constants
    InitialWmax = WLim;                                      % Initial coordinate range  12
    InitialDeltaWMax = DeltaWMax;                            % Initial coordinate displacement range 12
    
    InitialWmaxAddr = Nbus;                                  
    % Initial adress coordinate range value  
    InitialDeltaWAddrMax = DeltaWAddrMax;                    % Initial adress coordinate displacement range value

    
% Training variables
    
      FitVectorEpoch = zeros(Ne,1);                          % Best fitness within epochs
    BestFitIterEpoch = zeros(Ne,Ni);                         % Best fitness within epochs
    
    WBestEpoch = zeros(Np,Nd);                               % Best Particle of all epochs 
    FBestEpoch = 10^99;                                      % Best fitness of all epochs
   
%%% Optimization Loop %%%
    %%% Previous particle loading
    LoadParticle = true;
    SaveParticle = false;
    
    LoadParticleStr = 'part42.mat';
    SaveParticleStr = 'part42.mat';
    
    Wbias = zeros(1,Nd);
    
    OldPartRatio=0.999;
    
    if (LoadParticle)
        PreviousPart  = load(LoadParticleStr);
        Wbias = PreviousPart.Wg;
    end
    
for e=1:1:Ne                                                 % Epoch loop
    
    %%% Optimization variables
    CurrentFitness = 10^99;                                  % Fitness do vetor trial
       BestFitness = 10^99;                                  % Epoch best fitness
       BestFitIter = zeros(1,Ni);                            % Best iteration fitness
    
       
    %%% PSO matrices construction
    
    W1 = zeros(Np,Nd);                                       % Current particles position 
    for part=1:1:Np
        
        Addrs = [];
        NetWeightsAndBias = [];
        
        for neu=1:1:(Nres)
            
            RandSeq = randperm(Nbus-1);                                     % 
            %RandSeq = RandSeq;                                              % Address=1 isn't allowed
            
            Addr    = RandSeq(1:Nw);
            Addrs   = [ Addrs Addr ];
            
            NeuronWeightsAndBias = ( InitialWmax*2*(rand(1,Nw+1)-0.5) );%U         
            %NeuronWeightsAndBias = normrnd(0,6,[1,Nw+1]) ;%Normal
            NetWeightsAndBias = [ NetWeightsAndBias NeuronWeightsAndBias ]; %
        end
        
        W1(part,:) = [Addrs NetWeightsAndBias];                             %Particles position matrix
        
    end
    
    if(LoadParticle)
        W1 = (1-OldPartRatio)*W1 + OldPartRatio*ones(Np,1).*Wbias;          % Biasing with a previous calculated particle
    end
    W0 = W1;                                                                % Previous particles positions

    Wb = W1;                                                                % Best particles positions
    Wg = Wb(1,:);                                                           % Best group position
    
    DeltaW1 = zeros(Np,Nd);                                                 % Current Particles displacement
    for part=1:1:Np
        Addrs = [];
        NetWeightsAndBias = [];
        for neu=1:1:(Nres)
            RandSeq = randperm(DeltaWAddrMax);
            Addr    = RandSeq(1:Nw);
            Addrs   = [ Addrs Addr ];
            
            NeuronWeightsAndBias = ( InitialDeltaWMax*2*(rand(1,Nw+1)-0.5) ) ;
            NetWeightsAndBias    = [ NetWeightsAndBias NeuronWeightsAndBias ];
        end
        DeltaW1(part,:) = [Addrs NetWeightsAndBias];
    end
    
    DeltaX0 = DeltaW1;                                  % Previous particles displacement
   
    F  = (10^99)*ones(Np,1);                            % Particles current fitness
    Fb = F;                                             % Particles best known fitness
    Fg = (10^99);                                       % Group best known fitness
    
    u = zeros(1,Ni);                                    % Inertial factor
    
    r1= zeros(Np,Nd);                                   % Cognitive random vector 
    r2= zeros(Np,Nd);                                   % Social random vector
    
    
    %%%% PSO Loop
    for iter=1:1:Ni                                     % Iteration loop
       
       u(iter)= u0 + iter*(uf-u0)/iter;                 % New inertial value 
       
       DeltaX0 = DeltaW1;                               % Vectors actualization
       W0 = W1;
       
       r1 = rand(Np,Nd);                                % Sort new r1 and r2
       r2 = rand(Np,Nd);
       
       %Calculate a new displacement       
       DeltaW1 = u(iter)*DeltaX0 + c1*r1.*(Wb-W0) + c2*r2.*( (ones(Np,1).*Wg) - W0 );  
              
       
       for part=1:1:Np                                                 % Particles loop
           %esses nomes estão ruins
           DeltaWMod    = norm( DeltaW1(part,Nw*(Nres+Nout)+1:end) );  % Displacement absolute value in Weights direction
           DeltaWModAddr = norm( DeltaW1(part,1:Nw*(Nres+Nout)) );     % Displacement absolute value in Address direction
                      
           if DeltaWMod > DeltaWMax                                  % Verifica se o módulo da velocidade ultrapassa o limite
               DeltaW1( part,Nw*(Nres+Nout)+1:end ) = DeltaWMax*( DeltaW1( part,Nw*(Nres+Nout)+1:end ) / DeltaWMod ); % Caso sim, faz a correção
           end
           
           if DeltaWModAddr > DeltaWAddrMax                            % Verifica se o módulo da velocidade ultrapassa o limite
               DeltaW1( part,1:Nw*(Nres+Nout) ) = DeltaWAddrMax*( DeltaW1( part,1:Nw*(Nres+Nout) ) / DeltaWModAddr );   % Caso sim, faz a correção
           end 
           

           %Calculate a new position
           W1(part,:) = W0(part,:) + DeltaW1(part,:);
           
           % Verificação de overflow no endereço
           PartAddr = W1(part,1:Nw*(Nres));
           PartWeightsAndBias = W1(part,Nw*(Nres)+1:end);
           
           %PartAddr( PartAddr >= (wLimAddr + 0.5) ) = mod( PartAddr( PartAddr >= (wLimAddr + 0.5) )-0.5,Nbus-1) + 0.5;
           %PartAddr( PartAddr <              0.5  ) = mod( PartAddr( PartAddr <              0.5  )-0.5,Nbus-1) + 0.5;
           PartAddr( PartAddr >= (wLimAddr + 0.5) ) = randi(wLimAddr);
           PartAddr( PartAddr <              0.5  ) = randi(wLimAddr);
           
           % Verificação de pesos indo além do limite
           PartWeightsAndBias(PartWeightsAndBias >  WLim ) =  WLim ;  % Verifica pesos indo além do limite
           PartWeightsAndBias(PartWeightsAndBias < -WLim ) = -WLim ;
           
           % Eliminação de endereços repetidos
           %[W1(part,:)] = VerifyRepeatedAddr(NetSizes,Nw,W1(part,:));
           PartAddr = VerifyRepeatedAddr(NetSizes,Nbus,Nw,PartAddr);
           
           %Particle rebuild
           %W1(part,:) = [PartAddr PartWeightsAndBias]; 
           W1(part,1:Nw*(Nres)) = PartAddr;
           W1(part,Nw*(Nres)+1:end) = PartWeightsAndBias;
           
          
           % Fitness evaluation
           %[CurrentFitness,Pcap,Pbat,Udc,Udc_error,Ubat,Ucap,Uibat,Uicap,Icap,Ibat,Icap_dc,Ibat_dc,Iload,Idc,Ibat_rms] = ElectricSimulatorEcho( NetSizes, Nw, W1(part,:), Ucap0, t, Vel, Pload, capON, emsON);
           %[Fitness,R2Treino,Input,Output,t] =                                                                       SimuladorEletricoEcho( NetNeurons, Nw, X1(part,:), 0, na, nb);
           
           if(LoadParticle)
                W1(part,:)=1*Wbias;
                LoadParticle=false;
           end
           
           [R2comb,R2cap,R2bat,R2BatEffective,R2CapEffective,ErrorSqrt,ErrorSqrtBat,ErrorSqrtCap,Pb_neu,Pc_neu,NetStateComposed] = ESNControllerInd(Nt,dt,W1(part,:),NetSizes,Nw,Pb_neuOtm,Pc_neuOtm,Pload,Vel,Theta,SoCb,SoCc,Vdc_Error,ResetFlag);
           
           
           
           %CurrentFitness = ErrorSqrt;
           %CurrentFitness = ErrorSqrtCap;
           CurrentFitness = ErrorSqrtBat;
           %CurrentFitness = -R2bat;
           %CurrentFitness = -R2BatEffective;
           %CurrentFitness = -R2CapEffective;
           %CurrentFitness = -R2cap;
           %CurrentFitness = -R2comb;
           %CurrentFitness = max(ErrorSqrtCap,ErrorSqrtBat);
           %CurrentFitness = max(-R2bat,-R2cap);
           F(part) = CurrentFitness;           
         
           
           %Fitness verification    
           if F(part) < Fg                         % Verify is the current fitness is better than the best known by the particle
                Fg = F(part);                      % Save this fitness
                Wg = W1(part,:);                   % Save this position
                                
           end 
            
           if F(part) < Fb(part)                   % Verify is the current fitness is better than the best known by the group
                Fb(part) = F(part);                % Set as best fitness
                Wb(part,:) = W1(part,:);           % Set as best position
                
           end  
           
       end
       
        % Print the iteration information
        fprintf(' Epoch nº %2.1f // Iteration nº %2.1f // Best fitness = %f\n ', e, iter, Fg);
        fprintf('\n');
        BestFitIter(iter) = Fg;
        
    end
    
    if Fg < FBestEpoch                        % Verify is the current epoch best fitness is better than other seen fitness
        FBestEpoch = Fg;                      % Save this fitness
        WBestEpoch = Wg;                      % Save this position                                
    end 
    
    BestFitIterEpoch(e,:) = BestFitIter;
    FitVectorEpoch(e) = Fg;
    
    if(SaveParticle)
        save(SaveParticleStr,"Wg");
    end
    %save("Teste_2026_01_09_RedeBat_Nw4_Nbus32_LinComp.mat","BestFitIterEpoch","FitVectorEpoch","WBestEpoch");
end

close all

figure(6)
plot(1:Ni,BestFitIterEpoch,'Color',[0.6,0.6,0.6])
ylim([-1 1])
alpha(.5)
hold on
plot(1:Ni,mean(BestFitIterEpoch),'r--','linewidth',2)
hold off

FitMean = mean(BestFitIterEpoch(:,end));
FitStd  = std(BestFitIterEpoch(:,end));
FitMin  = min(BestFitIterEpoch(:,end));
% Execute the simulation with best particle 
% Ucap0 = 486*0.675;
% [CurrentFitness,Pcap,Pbat,Udc,Udc_error,Ubat,Ucap,Uibat,Uicap,Icap,Ibat,Icap_dc,Ibat_dc,Iload,Idc,Ibat_rms] = ElectricSimulatorEcho( NetSizes, Nw,          Wg,Ucap0, t, Vel, Pload, capON, emsON);
%                                                                                                              %ElectricSimulatorEcho( NetNeurons, Nw, X1(part,:), Ucap0, t, Vel, Pload, capON, emsON);
%                                                                                                               %ElectricSimulator(NetNeurons,Xg,Ucap0,t,Vel,Pload,capON,emsON);
% [Wg] = DecodeWeightMatrix2(NetSizes,Nw,Wg);
%                                                                                                               %%% Shows best particle graphs %%%
% close all9
% CreateGraphs(CurrentFitness ,Pcap ,Pbat ,Udc ,Udc_error ,Ubat ,Ucap ,Uibat ,Uicap ,Icap ,Ibat ,Icap_dc ,Ibat_dc ,Iload ,Idc , t, Vel, Pload);
    
[R2comb,R2cap,R2bat,R2BatEffective,R2CapEffective,ErrorSqrt,ErrorSqrtBat,ErrorSqrtCap,Pb_neu,Pc_neu,NetStateComposed] = ESNControllerInd(Nt,dt,WBestEpoch,NetSizes,Nw,Pb_neuOtm,Pc_neuOtm,Pload,Vel,Theta,SoCb,SoCc,Vdc_Error,ResetFlag);
[Wres] = DecodeWeight2Matrix(NetSizes,Nw,Wg);          

%%% Linear Regression
Alpha = 0*ones(Nres + 1,1);
x = NetStateComposed(:,6:end);   
y = Pb_neuOtm(6:end);

Alpha = y*x'*inv(x*x') ;

figure(1)
plot(t,Pb_neu,t,Pb_neuOtm)
legend('neu','otm')

figure(2)
plot(t,Pc_neu,t,Pc_neuOtm)
legend('neu','otm')

Wres2=Wres;
Wres2(Wres2==0)=NaN;

figure(3)
histogram(Wres2,32)

figure(4)
plot(1:Ni,BestFitIter)

figure(5)
histogram(FitVectorEpoch,Ne)

figure(7)
plot(t,NetStateComposed-(1:2:2*Nres)')
