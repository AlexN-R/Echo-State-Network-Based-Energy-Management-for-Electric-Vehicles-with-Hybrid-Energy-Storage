
%%% ----------------------------------------------------------------------------
% Echo State Network-Based Energy Management for Electric Vehicles with Hybrid Energy Storage - 1.0.
% Author: Alex do Nascimento Ribeiro (alexnascimentor@gmail.com)
% Intitution: Universidade de Brasília  (UnB)
% Department: Departamento de Engenharia Mecânica
% Local and data:  Brasília, Distrito Federal, Brasil  - 2026

% Main paper:
% Ribeiro, A. N., MUNOZ, D. M., "Echo State Network-Based Energy Management for
Electric Vehicles with Hybrid Energy Storage ", under avaliation in Journal of Energy Storage 

% 
% 
% 
%%% ----------------------------------------------------------------------------

%clear all
close all

%%% Cycle selection and Battery initial condition 
CycleStrg  = 'LightCycle';     % LightCycle HeavyCycle    %CombinedCycleA CombinedCycleB CombinedCycleC

TrackStrg  = 'TrackH';         % TrackG TrackH 

WeightStrg = '1500kg';         % 1000kg 1500kg

emsON = 1;

SoC0  = 0.8;                   % 37% 80%

LoadStrg    = append('PowerLoad_', CycleStrg,'_',TrackStrg,'_',WeightStrg,'_1mSec.mat');   %LoadStrg = 'PowerLoad_UDDS_TrackA_1mSec';  

Algo = 2;                      %0=ESN , 1= Algo1 , 2=Algo2.


%%%% Cycle load
Load  = load(LoadStrg);           %
Pload = 1*Load.Pload;
Theta = Load.theta;
Vel   = Load.V;
t     = Load.t;


%Optimal control load
cycle = load("TrainingTreatment01_DT0p5s.mat");
%Pb_neuOtm  = cycle.Pb_neu;           % Battery power neural component [W]
%Pc_neuOtm  = cycle.Pc_neu;           % Capacitor power neural component [W]
Pb_neuOtm  = t;                       % Battery power neural component [W]
Pc_neuOtm  = t;                       % Capacitor power neural component [W]


%Time
dt=t(2)-t(1);
Nt=length(t);



%%% Performance results
Fitness  = 0;
Ibat_rms = 0;               % Battery RMS current
Ibat_max = 0;               % Battery RMS current


%%% Neural Network constants and Matrices
    % Battery network dimensions
    NinBat  = 21;                               % Neural network input dimension 2*[SoCb;SoCc;Theta;VdcError] ; 5*[Pl;Vel]2*4+5*2;
    Nout = 8;                                   % Neural network output dimension

    Nbus = 48;                                  % Total number os elements in the bus
    NresBat = Nbus - (NinBat+1);                % Resevoir neurons

    NwBat = 6;                                  % Neuron individual connections
    NetSizesBat = [NinBat,NresBat,Nout];        % Echo Network dimensions
    
    
    % Auxiliary battery network dimensions
    NinBatAux  = 16;                                % Neural network input dimension 2*[SoCb;SoCc;Theta;VdcError] ; 5*[Pl;Vel]2*4+5*2;
    NoutAux = 6;                                    % Neural network output dimension

    NbusAux = 32;                                   % Total number os elements in the bus
    NresBatAux = NbusAux - (NinBatAux+1);           % Resevoir neurons

    NwBatAux = 6;                                   % Neuron individual connections
    NetSizesBatAux = [NinBatAux,NresBatAux,NoutAux];% Echo Network dimensions
    
    
    % Capacitor network dimensions
    NinCap  = 16;                               % Neural network input dimension 2*[SoCb;SoCc;Theta;VdcError] ; 5*[Pl;Vel]2*4+5*2;
    NoutCap = 2;                                % Neural network output dimension

    Nbus = 32;                                  % Total number os elements in the bus
    NresCap = Nbus - (NinCap+1);                % Resevoir neurons

    NwCap = 6;                                  % Neuron individual connections
    NetSizesCap = [NinCap,NresCap,NoutCap];     % Echo Network dimensions
    
    %Load nets particles
    %ParticleBat    = load('part41.mat');% Nw6 Nbus32 Nin_16 OutIntegralSixAux
    ParticleBat    = load('part42.mat');% Nw6 Nbus32 Nin_16 OutIntegralSixAux
    
    %ParticleBat    = load('BestParticle_2026_02_28_ErroSqrtBat_24G_Nw6_Nbus32_Nin_16_OutIntegralSixCentral_(Total).mat');
    %ParticleBat    = load('BestParticle_2026_02_22_ErroSqrtBatLF_17G_Nw6_Nbus32_Nin_16_OutIntegralSix_(Total).mat');
    ParticleBatAux = load('BestParticle_2026_03_02_ErroSqrtBat_1Gp1parcial_Nw6_Nbus32_Nin_16_OutIntegralSixAux_(Total).mat');
    ParticleCap    = load('BestParticle_2026_02_18_R2Cap_86_Nw6_Nbus32_Nin_16_OutIntegral_(Total).mat');
    %ParticleBat    = load('BestParticle_2026_02_16_ErroSqrtBatLF_22G_Nw6_Nbus32_Nin_16_OutIntegral_(Total).mat');
    %ParticleBatAux = load('BestParticle_2026_02_17_ErroSqrtBatHF_21G_Nw6_Nbus32_Nin_16_OutIntegral_(Total).mat');
    %ParticleCap    = load('BestParticle_2026_02_18_R2Cap_86_Nw6_Nbus32_Nin_16_OutIntegral_(Total).mat');
    %ParticleBat  = load('BestParticle_2026_01_23_Fit_34_AreaBat_Nw4_Nbus48_OutLinSimetric_(Total).mat');
    %ParticleCap  = load('BestParticle_2026_01_24_Fit_72_R2Cap_Nw4_Nbus32_OutDuploLinCompV1_(Total).mat');
    
    %Build Wres
    Wbat    = ParticleBat.Wg;
    WbatAux = ParticleBatAux.Wg;
    Wcap    = ParticleCap.Wg;
    
    [WresBat]    = DecodeWeight2Matrix(NetSizesBat,NwBat,Wbat);
    [WresBatAux] = DecodeWeight2Matrix(NetSizesBatAux,NwBatAux,WbatAux);
    [WresCap]    = DecodeWeight2Matrix(NetSizesCap,NwCap,Wcap);
    
    %Build Wout
    WoutBat = zeros(Nout, NresBat);
    WoutBat(1,NresBat-7) = 1;
    WoutBat(2,NresBat-6) = 1;
    WoutBat(3,NresBat-5) = 1;
    WoutBat(4,NresBat-4) = 1;
    WoutBat(5,NresBat-3) = 1;
    WoutBat(6,NresBat-2) = 1;
    WoutBat(7,NresBat-1) = 1;
    WoutBat(8,NresBat)   = 1;
%     WoutBat(1,NresBat-5) = 1;
%     WoutBat(2,NresBat-4) = 1;
%     WoutBat(3,NresBat-3) = 1;
%     WoutBat(4,NresBat-2) = 1;
%     WoutBat(5,NresBat-1) = 1;
%     WoutBat(6,NresBat)   = 1;
%     
    WoutBatAux = zeros(NoutAux, NresBatAux);
    WoutBatAux(1,NresBatAux-5) = 1;
    WoutBatAux(2,NresBatAux-4) = 1;
    WoutBatAux(3,NresBatAux-3) = 1;
    WoutBatAux(4,NresBatAux-2) = 1;
    WoutBatAux(5,NresBatAux-1) = 1;
    WoutBatAux(6,NresBatAux)   = 1;
    
    
    WoutCap = zeros(NoutCap, NresCap);
    WoutCap(1,NresCap-1) = 1;
    WoutCap(2,NresCap) = 1;
    
    %Nets States, inputs and output
    NetStateBatLF = 0*ones(NresBat,1);             % Net State
    NetStateBatHF = 0*ones(NresBatAux,1);          % Net State
    NetStateCap   = 0*ones(NresCap,1);             % Net State
    
    NetInputBat    = zeros(NinBat,1);               %
    NetInputBatAux = zeros(NinBatAux,1);
    NetInputCap    = zeros(NinCap,1);
    
    NetOutputBatLF = zeros(Nout,1);                %
    NetOutputBatHF = zeros(NoutAux,1);
    NetOutputCap   = zeros(Nout,1);
    
    %%%%
    NetInputBatTime =  zeros(NinBat,Nt);
    
    
%%% Neural Input normalization constants
    %Pload_max = max(Pload);                     % Maximum electric load [W]
    Pload_max = 26000;                           % [W] 30000
    
    %Vmax = 28;                                  % Maximum velocity [m/s]
    %Vel_med = 14;                                  % Medium Velocity [m/s]
    
    Vel_med = 50/3.6;                   % [m/s]
    DeltaVel= 50/3.6;                   % [m/s]
    
    Udc_erro_max = 60;                          % DC link voltage normalization constant [V]
    
    
%%% Electric constants 
    Cdc  = 0.005;               % DC capacitance [F]
    Ccap = 5;                   % Super capacitor capacitance [F]3.55;

    Rcap = 0.1;                 % Super capacitor internal resistance [ohm]
    Rbat = 0.3;                 % Battery internal resistance [ohm]

    ConvTau = 0.1;              % DC/DC converter time constant [s]

    Ucap_max = 486;             % Supercapacitor maximum voltage [V]
    Ucap_min = 486*0.35;        % Supercapacitor minimum voltage [V]

    Qbat_max = 2.1*60*60*100;   % Battery maximum charge
    Qbat_min = 0.1*Qbat_max;    % Battery minimum charge

    Qcap_max = Ccap*Ucap_max;   % Super capacitor maximum charge
    Qcap_min = Ccap*Ucap_min;   % Super capacitor minimum charge

    Pbat_max=(257^2)/(4*Rbat);          % Baterry máximum power
    Pcap_max=(Ucap_min^2)/(4*Rcap);     % Capacitor máximum power

%%% PID controller constants
    KP = (1*10^4);
    KI = (1*10^4);
    KD = (0.3*10^3);

    
%%% Time varying vectors
    % Current [A]
    Icap_dc = 0*t;                  % Capacitor current (On DC bus side)
    Ibat_dc = 0*t;                  % Battery current   (On DC bus side)
    Iload   = 0*t;                  % Load current 
    Idc     = 0*t;                  % DC capacitor current 

    Icap   = 0*t;                   % Supercapacitor current (storage side)
    Ibat   = 0*t;                   % Battery current        (storage side)
    
    % Charge [C]
    Qbat = 0*t;                     % Battery charge 
    Qcap = 0*t;                     % Super capacitor charge
    
    SoCb = 0*t;                     % Battery state of charge
    SoCc = 0*t;                     % Super capacitor state of charge
    
    % Voltage [V]
    Udc    = 0*t;                   % DC bus voltage
    Ubat   = 0*t;                   % Battery terminal voltage
    Ucap   = 0*t;                   % Supercapacitor terminal voltage

    Uibat   = 0*t;                  % Battery internal voltage
    Uicap   = 0*t;                  % Supercapacitor internal voltage
    
    
    % PID controller error voltage
    V_dcError   = 0*t;               % Voltage control error
    VdcError_I = 0*t;               % Voltage control error integral
    VdcError_D = 0*t;               % Voltage control error derivative
    VdcPID    = 0*t;                % PID controller action
    
    
    % Power [W]
    Pdc  = 0*t;                      % DC bus capacitor power

    Pbat = 0*t;                      % Battery power
    Pcap = 0*t;                      % Supercapacitor power

    Pbat_ref = 0*t;                  % Battery DC/DC converter power reference
    Pcap_ref = 0*t;                  % Supercapacitor DC/DC converter power reference

    Pbat_neu = 0*t;                  % Battery DC/DC converter neural controller power component
    Pcap_neu = 0*t;                  % Supercapacitor DC/DC converter neural controller power component

    % Neural network time vectors
        %NetInput = zeros(NetNeurons(1),nt);
        %NetOutput = zeros(NetNeurons(end),nt);
    
    Pload_norm    = 0*t;            %Normalized input values
    V_norm        = 0*t;
    Udc_erro_norm = 0*t;
    Ucap_norm     = 0*t;


%%% time loop %%%
    % Initial conditions
    Udc0 = 600;                  % DC bus initial voltage
    Ubat0 = 300;                 % Battery internal voltage
    
    Udc(1) = Udc0;              
    
    %Super capacitor
    Ucap(1)  = 486*0.7;
    Qcap(1)  = Ccap*Ucap(1);     % 0.7*Qbat_max;
    Uicap(1) = 486*0.7;
    
    %Battery
    %Uibat(1:end)= 300; 
    
    Qbat(1)  = SoC0*Qbat_max;    % 0.7*Qbat_max;
    Uibat(1) = 290;              % 280; 
    Ubat(1)  = Uibat(1);
   
%%% Time Loop
    PloadVector          = zeros(1,34);
    VelVector            = zeros(1,200); %TROCAR POR VelVector            = zeros(1,26);
    FeedBackVectorBatLF  = zeros(1,34);
    FeedBackVectorBatHF  = zeros(1,34);
    FeedBackVectorCap    = zeros(1,34);
    AccelVector          = zeros(1,34);
    i = 6;
    ErrorArea = 0;
    RefArea = 0;
    
    StateComposedBat=[];
    StateComposedCap=[];
    
    j=1;
    %Acc=0;
    PowerBatLF = zeros(1,5);
    PowerBatHF = zeros(1,5);
    PowerCap   = zeros(1,5);
    ert=[];
    for i=2:1:Nt
        % Control action 
            
            % Input Sampling
            %if ( ResetFlag(i) >= 0 )
            %    PloadVector = 0*PloadVector;
            %    VelVector   = 0*VelVector;
            %    NetStateBat  = 0*ones(Nres,1);                              
            %    NetStateCap  = 0*ones(Nres,1);
            %end
            
            NetInputBatTime(:,i) = NetInputBatTime(:,i-1);
            if ( mod(t(i),0.5) == 0 )               % Sample
                j=j+1;
                
                if Algo==0

                    %Sample shift
                    PloadVector(1:end-1)          = PloadVector(2:end);
                    VelVector(1:end-1)            = VelVector(2:end);
                    FeedBackVectorCap(1:end-1)    = FeedBackVectorCap(2:end);
                    FeedBackVectorBatLF(1:end-1)  = FeedBackVectorBatLF(2:end);
                    FeedBackVectorBatHF(1:end-1)  = FeedBackVectorBatHF(2:end);
                    AccelVector(1:end-1)          = AccelVector(2:end);
                    PowerBatLF(1:end-1)           = PowerBatLF(2:end);
                    PowerBatHF(1:end-1)           = PowerBatHF(2:end);
                    PowerCap(1:end-1)             = PowerCap(2:end);


                    %Sample actualization
                    PloadVector(end)             = Pload(i-1);
                    VelVector(end)               = Vel(i-1);
                    FeedBackVectorCap(end-2:end) = [ (PowerCap(end)-5000)/6000  (PowerCap(end)+1000)/6000 (PowerCap(end)+7000)/6000];

                    %FeedBackVectorBat(end)   = (Acc/13500)^0.2;
                    %FeedBackVectorBatLF(end) = PowerBatLF(end)/4250; %Bat LF basico 
                    %FeedBackVectorBatLF(end-2:end) = [(PowerBatLF(end)-1250)/1250 (PowerBatLF(end)-2500)/1250 (PowerBatLF(end)-3750)/1250]; %Bat LF teste
                    %FeedBackVectorBatLF(end-2:end) = [(PowerBatLF(end)-2000)/2000 (PowerBatLF(end)-4000)/2000 (PowerBatLF(end)-6000)/2000]; %Bat LF teste
                    %FeedBackVectorBatLF(end-2:end) = [(PowerBatLF(end)-1000)/1000 (PowerBatLF(end)-2000)/1000 (PowerBatLF(end)-3000)/1000]; %Bat LF teste
                    %FeedBackVectorBatLF(end-2:end) = [(PowerBatLF(end)-1250)/1250 (PowerBatLF(end)-2500)/1250 (PowerBatLF(end)-3750)/1250]; %Bat LF teste
                    FeedBackVectorBatLF(end-7:end-4) = [(PowerBatLF(end)-3000)/1000 (PowerBatLF(end)-4000)/1000 (PowerBatLF(end)-5000)/1000 (PowerBatLF(end)-6000)/1000]; %Bat LF teste
                    FeedBackVectorBatLF(end-3:end)   = [(PowerBatLF(end)-7000)/1000 (PowerBatLF(end)-8000)/1000 (PowerBatLF(end)-9000)/1000 (PowerBatLF(end)-10000)/1000]; %Bat LF teste
                    %FeedBackVectorBatLF(end-2:end) = [(PowerBatLF(end)-2000)/2000 (PowerBatLF(end)-4000)/2000 (PowerBatLF(end)-6000)/2000]; %Bat LF teste
                    AccelVector(end)          = (Vel(i-1)-Vel(i-2))/dt;

                    %FeedBackVectorBatHF(end-2:end) = [ (PowerBatHF(end)-1500)/1500 (PowerBatHF(end)-3000)/1500 (PowerBatHF(end)-4500)/1500 ]; %Bat HF
                    FeedBackVectorBatHF(end-2:end) = [ (PowerBatHF(end)-500)/500 (PowerBatHF(end)-1000)/500 (PowerBatHF(end)-1500)/500 ]; %Bat HF

                    %[(Pb_neu(i-1)-1500)/1500  (Pb_neu(i-1)+1250)/1250 sum(VelVector)/(26*200)];

                    % Pré processing (Normalization)
                    PloadVectorNorm = PloadVector/Pload_max;
                    VelVectorNorm   = VelVector/(2*DeltaVel);%(VelVector-Vel_med)/DeltaVel;
                    AccelVectorNorm = AccelVector/2.0;

                    SoCcHigh = 1*(1/( 1 + exp( -40*( SoCc(i-1) - 0.8375 ) ) ))-0;
                    SoCcLow  = 1*(1/( 1 + exp(  40*( SoCc(i-1) + 0.5125 ) ) ))-0;
                    %SOCcInput  =(SoCc(i-1)-0.675)/0.325;
                    %SOCcInput = SoCcHigh - SoCcLow;
                    SOCcInput  =(SoCc(i-1)-0.75)/0.25;

                    SoCbHigh = 1*(1/( 1 + exp( -25*( SoCb(i-1) - 0.715 ) ) ))-0;
                    SoCbLow  = 1*(1/( 1 + exp(  25*( SoCb(i-1) - 0.325 ) ) ))-0;
                    %SOCbInput  =(SoCb(i-1)-0.55)/0.45;
                    %SOCbInput = SoCbHigh - SoCbLow;
                    SOCbInput = (SoCb(i-1) - 0.55)/0.45;

                    Error_dcHigh = 1*(1/( 1 + exp( -0.66*( V_dcError(i-1) - 7.5 ) ) ))-0;
                    Error_dcLow  = 1*(1/( 1 + exp(  0.66*( V_dcError(i-1) + 7.5 ) ) ))-0;
                    %Error_dcInput  = V_dcError(i-1)/15;
                    %Error_dcInput = Error_dcHigh - Error_dcLow;
                    Error_dcInput = V_dcError(i-1)/7.5;


                    ThetaHigh = 1*(1/( 1 + exp( -200*( Theta(i-1) - 0.020 ) ) ))-0;
                    ThetaLow  = 1*(1/( 1 + exp(  200*( Theta(i-1) + 0.020 ) ) ))-0;
                    %ThetaInput = Theta(i-1)/0.03;
                    %ThetaInput = ThetaHigh - ThetaLow;
                    ThetaInput = Theta(i-1)/0.020;

                    %Input assembling
                    %NetInputBat(1:3)   = [PloadVectorNorm(end) PloadVectorNorm(end-1) PloadVectorNorm(end-2)];
                    %NetInputBat(4:6)   = [VelVectorNorm(end) VelVectorNorm(end-1) VelVectorNorm(end-2)];
                    %NetInputBat(7:8)   = [SoCcHigh SoCcLow];
                    %NetInputBat(9:10)  = [SoCbHigh SoCbLow];
                    %NetInputBat(11:12) = [Error_dcHigh Error_dcLow];
                    %NetInputBat(13:14) = [ThetaHigh ThetaLow];
                    %NetInputBat(11) = [SOCcInput];
                    %NetInputBat(12) = [SOCbInput];
                    %NetInputBat(13) = [Error_dcInput];
                    %NetInputBat(14) = [ThetaInput];

                    %NetInputBat(1:3)   = [PloadVectorNorm(end) PloadVectorNorm(end-4) PloadVectorNorm(end-8)];
                    %NetInputBat(4:6)   = [VelVectorNorm(end) VelVectorNorm(end-4) VelVectorNorm(end-8)];
                    NetInputBat(1:3)   = [PloadVectorNorm(end-21) PloadVectorNorm(end-11) PloadVectorNorm(end)];
                    NetInputBat(4:6)   = [VelVectorNorm(end-21) VelVectorNorm(end-11) VelVectorNorm(end)];
                    NetInputBat(7)     = [SOCcInput];
                    NetInputBat(8)     = [SOCbInput];
                    NetInputBat(9)     = [Error_dcInput];
                    NetInputBat(10)    = [ThetaInput];
                    NetInputBat(11:13) = [AccelVectorNorm(end-11) AccelVectorNorm(end) mean(VelVector)/26];
                    %NetInputBat(14:16) = [FeedBackVectorBatLF(end)  FeedBackVectorBatLF(end-4) mean(VelVector)/26];
                    NetInputBat(14:17) = [FeedBackVectorBatLF(end-7)  FeedBackVectorBatLF(end-6) FeedBackVectorBatLF(end-5) FeedBackVectorBatLF(end-4)];
                    NetInputBat(18:21) = [FeedBackVectorBatLF(end-3)  FeedBackVectorBatLF(end-2) FeedBackVectorBatLF(end-1) FeedBackVectorBatLF(end)];


                       NetInputCap  = NetInputCap;
                    NetInputBatAux  = NetInputBatAux;

                       %NetInputBat(13) = FeedBackVectorBatLF(end-2);
                    NetInputBatAux(13) = FeedBackVectorBatHF(end-2);
                       NetInputCap(13) = FeedBackVectorCap(end-2);

                    NetInputCap(14:16)    = [FeedBackVectorCap(end-1) FeedBackVectorCap(end) mean(VelVector)/26];
                    NetInputBatAux(14:16) = [FeedBackVectorBatHF(end-1) FeedBackVectorBatHF(end) mean(VelVector)/26];

                    %Input(14:16) = [(Pc_neu(i-1)+1000)/6000  (Pc_neu(i-1)+7000)/6000 sum(VelVector)/(26*200)];%Control cap

                    NetInputBatTime(:,i)=NetInputBat;

                    %Echo State Network calculation
                    [ NetOutputBatLF, NetStateBatLF] = EchoStateNetwork(NetInputBat,    NetStateBatLF,   NetSizesBat,    WresBat,    WoutBat);
                    [ NetOutputBatHF, NetStateBatHF] = EchoStateNetwork(NetInputBatAux, NetStateBatHF,NetSizesBatAux, WresBatAux, WoutBatAux);
                    [ NetOutputCap, NetStateCap]     = EchoStateNetwork(NetInputCap,      NetStateCap,   NetSizesCap,    WresCap,    WoutCap);

                    %Main Battery output
                    PowerBatLF(end) = PowerBatLF(end-1) + 1000*(NetOutputBatLF(1)-NetOutputBatLF(2)+NetOutputBatLF(3)-NetOutputBatLF(4)+NetOutputBatLF(5)-NetOutputBatLF(6)+NetOutputBatLF(7)-NetOutputBatLF(8));

                    if(PowerBatLF(end)>11000)  %4250 %5000
                        PowerBatLF(end)=11000; %4250
                    end

                    if(PowerBatLF(end)<2000)
                        PowerBatLF(end)=2000;
                    end

                    %Auxiliary Battery output
                    PowerBatHF(end) = PowerBatHF(end) + 500*((NetOutputBatHF(1)^3) - (NetOutputBatHF(2)^3) + (NetOutputBatHF(3)^2) - (NetOutputBatHF(4)^2) + (NetOutputBatHF(5)^1) - (NetOutputBatHF(6)^1));%

                    if(PowerBatHF(end)>6000)
                        PowerBatHF(end)=6000;
                    end

                    if(PowerBatHF(end)<0)
                        PowerBatHF(end)=0;
                    end
                end
                %Output condition application
                %Algoritmo original
                %if(Algo2)
                %    PowerCap(end)  = -PowerBatLF(end) + Pload(i-1);
                %    if SoCc(i-1)>0.88 %0.9 0.88
                %        PowerCap(end)   = Pload(i-1);
                %        PowerBatLF(end) = 0;
                %    end
                %end
                if (SoCb(i-1)>0.1)&&(SoCb(i-1)<=0.2)
                    if Pload(i-1)>0
                        PowerCap(end)   = Pload(i-1);
                        PowerBatLF(end) = 0;
                    else
                        PowerCap(end)   = 0;
                        PowerBatLF(end) = Pload(i-1);
                    end
                end
                
                if (SoCb(i-1)>0.2)&&(SoCb(i-1)<0.8)
                    if Algo==0
                        PowerCap(end)  = -PowerBatLF(end) + Pload(i-1);

                        if SoCc(i-1)>0.88 %0.9 0.88
                            PowerCap(end)   = Pload(i-1);
                            PowerBatLF(end) = 0;

                        end
                    end
                    
                    if Algo==1
                        [PowerBatLF(end),PowerCap(end)] = FlowChartV1( Pload(i), SoCc(i-1) );
                    end
                    
                    if Algo==2
                        [PowerBatLF(end),PowerCap(end)] = FlowChartV2( Pload(i), SoCc(i-1) );
                    end
                end
                
                if (SoCb(i-1)>=0.8)
                    if Pload(i-1)>=0
                        PowerCap(end)   = 0;
                        PowerBatLF(end) = Pload(i-1);
                    else
                        PowerCap(end)   = Pload(i-1);
                        PowerBatLF(end) = 0;
                    end
                end
            end
            
            %StateComposedCap = [StateComposedCap [1;NetOutputCap]];
            %StateComposedBat = [StateComposedBat [1;NetOutputBat]];
            
            %Denormalziation
            
            Pbat_neu(i) = PowerBatLF(end) ;
            %Pbat_neu(i) = PowerBatLF(end) ;
            
            %if Pbat_neu(i) >= 4000
                %Pbat_neu(i) = 4000;
                %Pbat_neu(i) = Pb_neuOtm(j);
            %end
            
            Pcap_neu(i) = PowerCap(end);
            %Pbat_neu(i) = Pb_neuOtm(j);
            %Pcap_neu(i) = Pc_neuOtm(j);
            %Pcap_neu(i) = -2000 + 16800*(NetOutputCap(2)^3) - 11500*(NetOutputCap(1)^3);
            
            %if(Algo2)
            %    Pcap_neu(i)  = -Pbat_neu(i) + Pload(i-1);
            %    if SoCc(i-1)>0.88 %0.9 0.88
            %        Pcap_neu(i) = Pload(i-1);
            %        Pbat_neu(i) = 0;
            %    end
            %end
            
            
            %Reference power
            Pbat_ref(i) = emsON*1*Pbat_neu(i);
            Pcap_ref(i) = emsON*1*Pcap_neu(i);
            
            
            % PID controller
            V_dcError(i) = ( Udc0 - Udc(i-1) );                                       % DC link voltage error
            VdcError_I(i) = VdcError_I(i-1) + (V_dcError(i)+V_dcError(i-1))*(dt/2);
            VdcError_D(i) = (V_dcError(i)-V_dcError(i-1))/dt;
            
            VdcPID(i) = KP*V_dcError(i) + KI*VdcError_I(i) + KD*VdcError_D(i);
            
            
            % Controllers actions sumation (Neural+PID)
            Pbat_ref(i) = 1*Pbat_ref(i) + (1)*(0.2)*( VdcPID(i) );
            Pcap_ref(i) = 1*Pcap_ref(i) + (1)*(0.8)*( VdcPID(i) );
            
            
            %Under Voltage Protection
            %if Udc(i-1)<300
            %    Pbat_ref(i) = Pload(i-1);
            %    if Pload(i-1)<0
            %        Pbat_ref(i) = 0.9*Pload(i-1);
            %    end
            %end
            
            
            % Power limitation
            if Pbat_ref(i) > Pbat_max
               Pbat_ref(i) = Pbat_max;
            end
            if Pbat_ref(i) < -Pbat_max
               Pbat_ref(i) = -Pbat_max;
            end
            
            
            if Pcap_ref(i) > Pcap_max
               Pcap_ref(i) = Pcap_max;
            end
            if Pcap_ref(i) < -Pcap_max
               Pcap_ref(i) = -Pcap_max;
            end
            
            
        % DC/DC Converters dynamics 
        [Pbat(i)] = RK4RC(Pbat(i-1), Pbat_ref(i-1), Pbat_ref(i),dt,ConvTau);
        [Pcap(i)] = RK4RC(Pcap(i-1), Pcap_ref(i-1), Pcap_ref(i),dt,ConvTau);
        %Pbat(i) = Pbat_ref(i);
        %Pcap(i) = Pcap_ref(i);
        
        if Udc(i-1)<400
                Pbat(i) = 1.05*Pload(i-1);
                if Pload(i-1)<0
                    Pbat(i) = 0.95*Pload(i-1);
                end
        end
        
        if Udc(i-1)>800
                Pbat(i) = 0*Pload(i-1);
                if Pload(i-1)<0
                    Pbat(i) = 1*Pload(i-1);
                end
        end    
        
        if ( Uicap(i-1)>(Ucap_max-1) ) && ( Pcap(i) < 0 )                       % Block supercapacitor overvoltage
            Pcap(i)=0;
        end
        
        if ( Uicap(i-1)<(Ucap_min+1) ) && ( Pcap(i) > 0 )                       % Block supercapacitor undervoltage
            Pcap(i)=0;
        end
        
        
        % Electrical circuit solution
        
            % DC bus
            Idc(i) = ( Pbat(i)+Pcap(i)-Pload(i) )/Udc(i-1);
            
            Udc(i) = Udc(i-1) + dt*( Idc(i) + Idc(i-1) )/(2*Cdc); 
            
            Icap_dc(i) = Pcap(i)/Udc(i);
            Ibat_dc(i) = Pbat(i)/Udc(i);
            Iload(i)   = Pload(i)/Udc(i);
            
            
            % Battery
            Ibat(i) = ( Uibat(i-1) - ( (Uibat(i-1)^2) - 4*Rbat*Pbat(i) )^(1/2) )/(2*Rbat);
            Qbat(i) = Qbat(i-1) - (dt/2)*(Ibat(i)+Ibat(i-1));
            SoCb(i) = Qbat(i)/Qbat_max;
            
            Uibat(i)= 72*( ( 3.8/(1+exp(-10.6*(SoCb(i)+0.16))) ) + ((-0.4+0.8*SoCb(i))/(1+exp(-10.6*(SoCb(i)-0.5)))) ) ;
            
            Ubat(i) = Uibat(i) - Ibat(i)*Rbat; 
                        
            
            % Supercapacitor        
            Icap(i) = ( Uicap(i-1) - ( (Uicap(i-1)^2) - 4*Rcap*Pcap(i) )^(1/2) )/(2*Rcap);            
            Uicap(i) = Uicap(i-1) - dt*( Icap(i) + Icap(i-1) )/(2*Ccap); 
            Ucap(i)  = Uicap(i-1) - Icap(i)*Rcap;            
            
            Qcap(i) = Qcap(i-1) - (dt/2)*(Icap(i)+Icap(i-1));
            SoCc(i) = Qcap(i)/Qcap_max;
            
            %Vc_int = Qc_max*SoCc1/Cc;
            %Ic =  (Vc_int - ( (Vc_int^2) - 4*Rc*Pc )^(1/2))/(2*Rc);
            %Qc = Qc_max*SoCc1 - Ic*dt;
            %SoCc2 = Qc/Qc_max;
            % Fitness            
            Fitness = Fitness + dt*((Ibat(i)/1)^2);
            
            i            
    end
    
    Ibat_rms = ( Fitness/( t(end)- t(2) ) )^(1/2);
    Ibat_max = max(abs(Ibat));
    
    figure(3)
    plot(t,Udc)
    title('DC link voltage')
    xlabel('time [ s ]')
    ylabel('voltage [ V ]')
    grid on

    figure(4)
    plot(t,Pload/1000,'k','LineWidth',1.5)
    hold on
    plot(t,Pbat/1000,'b',t,Pcap/1000,'r',[t(1) t(end)],[0 0],'k')
    legend('Pload','Pbat','Pcap')
    title('DC link power components')
    xlabel('time [ s ]')
    ylabel('power [ kW ]')
    grid on

    figure(5)
    plot(t,Iload,'k','LineWidth',1.5)
    hold on
    plot(t,Icap_dc,'r',t,Ibat_dc,'b',t,Idc,'m',[t(1) t(end)],[0 0],'k')
    title('DC link current components')
    xlabel('time [ s ]')
    ylabel('current [ A ]')
    legend('Iload','Icap','Ibat','Idc')
    grid on

    figure(6)
    plot(t,Icap,'r',t,Ibat,'b',[t(1) t(end)],[0 0],'k')
    title('Storage devices currents')
    xlabel('time [ s ]')
    ylabel('current [ A ]')
    legend('Icap','Ibat')
    grid on

   

    figure(7)
    plot(t,Ucap,t,Uicap,'r',[t(1) t(end)],[Ucap_max Ucap_max],'b--',[t(1) t(end)],[Ucap_min Ucap_min],'b--')
    title('Capacitor voltage')
    xlabel('time [ s ]')
    ylabel('voltage [ V ]')
    legend('terminal','internal')
    grid on


    figure(8)
    plot(t,Ubat,t,Uibat,'r')
    title('Battery voltage')
    xlabel('time [ s ]')
    ylabel('voltage [ V ]')
    legend('terminal','internal')
    grid on

%     figure(9)
%     yyaxis left
%     plot(t,Ucap,'r',t,Uicap,'b--')
%     ylim([Ucap_min Ucap_max])
%     ylabel('Velocity [ km/h ]')
    
    
    figure(10);
    plot([-15000 30000],[0 0],'k',[0 0],[-15000 30000],'k',[-15000 30000],[-15000 30000],'k')
    hold on
    for i=1:500:Nt
      i
      a=[i/Nt; (Nt-i)/Nt ;0];  
      %a=[sin( (pi/2)*i/nt ); cos( (pi/2)*i/nt ) ;0];  
      plot(Pload(i), Pcap_neu(i),'o','Color',a,'MarkerFaceColor',a);
      hold on
    end
      xlabel('Pload[W]')
      ylabel('Pcap[W]')
      hold off
      alpha(0.05)
      
    figure(11);
    plot([-15000 30000],[0 0],'k',[0 0],[-15000 30000],'k',[-15000 30000],[-15000 30000],'k')
    hold on
    for i=1:500:Nt
      i
      a=[i/Nt; (Nt-i)/Nt ;0];  
      %a=[sin( (pi/2)*i/nt ); 0 ; cos( (pi/2)*i/nt )];  
      plot(Pload(i), Pbat_neu(i),'o','Color',a,'MarkerFaceColor',a);
      hold on
    end
      xlabel('Pload[W]')
      ylabel('Pbat[W]')
      alpha(0.05)
      
      
    figure(12) 
    plot(t,100*SoCb,'b',t,100*SoCc,'r')
    hold on
    title('States of Charge')
    xlabel('time [ s ]')
    ylabel('State of charge [ % ]')
    plot([t(1) t(end)],[100 100],'k',[t(1) t(end)],[35 35],'r--',[t(1) t(end)],[10 10],'b--')
    legend('SoCb','SoCc','','','')
    grid on  
      
    figure(13) 
    plot(t,Vel)
    hold on
    title('Speed')
    xlabel('time [ s ]')
    ylabel('Speed [ m/s ]')
    grid on 
    
    Notm = length(Pc_neuOtm);
    
    figure(14) 
    plot(t,Pcap,t,Pcap_neu,(t(end)/Notm).*(1:Notm),Pc_neuOtm,'g-.')
    legend('dc/dc','neural','ideal')
    title('Super capacitor power')
    xlabel('time [ s ]')
    ylabel('power [ w ]')
    grid on 
    
    figure(15) 
    plot(t,Pbat,t,Pbat_neu,(t(end)/Notm).*(1:Notm),Pb_neuOtm,'g-.')
    legend('dc/dc','neural','ideal')
    title('Battery power')
    xlabel('time [ s ]')
    ylabel('power [ w ]')
    grid on 
    
    figure(16)
    tiledlayout(3,5)
    %tiledlayout(13,1)
    for i=1:1:13
        nexttile
        plot(t, NetInputBatTime(i,:))
          title(sprintf('i = %d',i))
    end
    
    
    SoCbFinal=SoCb(end)
