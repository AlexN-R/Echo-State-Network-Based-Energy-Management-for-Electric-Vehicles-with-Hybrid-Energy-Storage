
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
CycleStrg = 'Jap1015';        % UDDS US06 WLTCClass2     %Manhattan LA92 Jap1015     %CombinedCycleA CombinedCycleB CombinedCycleC

TrackStrg = 'TrackD';         % TrackA TrackB TrackC TrackD

emsON = 1;

SoC0  = 0.65;                  % 30% 50% 70% // 25% 46% 65% //17,5% , 40%, 70%

Algo = 1;

LoadStrg    = append('PowerLoad_', CycleStrg,'_',TrackStrg,'_1mSec.mat');

%%%% Cycle load
Load  = load(LoadStrg);           %
Pload = Load.Pload;
Theta = Load.theta;
Vel   = Load.V;
t     = Load.t;


%Time
dt=t(2)-t(1);
Nt=length(t);



%%% Performance results
Fitness  = 0;
Ibat_rms = 0;               % Battery RMS current
Ibat_max = 0;               % Battery RMS current


%%% Neural Network constants and Matrices

    Nin  = 2*4+5*2;                          % Neural network input dimension 2*[SoCb;SoCc;Theta;VdcError] ; 5*[Pl;Vel]
    Nout = 2;                                % Neural network output dimension

    Nbus = 2^5;                              % Total number os elements in the bus
    Nres = Nbus - (Nin+1);                   % Resevoir neurons

    Nw = 4;                                  % Neuron individual connections
    NetSizes = [Nin,Nres,Nout];              % Echo Network dimensions
    
    %Load nets particles
    ParticleBat  = load('BestParticle_2026_01_12_Fit_72_R2Bat_Nw4_Nbus32_OutDuploLin_(Total).mat');
    ParticleCap  = load('BestParticle_2026_01_11_Fit_88_R2Cap_Nw4_Nbus32_OutDuploLin_(Total).mat');
    
    %Build Wres
    Wbat = ParticleBat.Wg;
    Wcap = ParticleCap.Wg;
    
    [WresBat] = DecodeWeight2Matrix(NetSizes,Nw,Wbat);
    [WresCap] = DecodeWeight2Matrix(NetSizes,Nw,Wcap);
    
    %Build Wout
    Wout = zeros(Nout, Nres);
    Wout(1,Nres-1) = 1;
    Wout(2,Nres) = 1;
    
    %Nets States, inputs and output
    NetStateBat  = 0*ones(Nres,1);                               % Net State
    NetStateCap  = 0*ones(Nres,1);                               % Net State
    
    NetInputBat  = zeros(Nin,1);
    NetOutputBat = zeros(Nout,1);
    
    NetInputCap  = zeros(Nin,1);
    NetOutputCap = zeros(Nout,1);

    
%%% Neural Input normalization constants
    %Pload_max = max(Pload);                     % Maximum electric load [W]
    Pload_max = 30000;                   % [W]
    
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

    %Pbat_neu = 0*t;                  % Battery DC/DC converter neural controller power component
    %Pcap_neu = 0*t;                  % Supercapacitor DC/DC converter neural controller power component
    Pbat_Ext = 0;
    Pcap_Ext = 0;
    
    Pbat_ExtTime = 0*t;
    Pcap_ExtTime = 0*t;
    
    Pbat_neu = 0*t;
    Pcap_neu = 0*t;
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
    PloadVector = zeros(1,5);
    VelVector   = zeros(1,5);
    
    V0=0;
    
    for i=2:1:Nt
        % Control action 
            
            % Input Sampling
            %if ( ResetFlag(i) >= 0 )
            %    PloadVector = 0*PloadVector;
            %    VelVector   = 0*VelVector;
            %    NetStateBat  = 0*ones(Nres,1);                              
            %    NetStateCap  = 0*ones(Nres,1);
            %end
            
            
            if ( mod(t(i),0.5) == 0 )               % Sample
                   if (SoCb(i-1)>0.1)&&(SoCb(i-1)<=0.2)
                        asd=0; 
                        if Pload(i-1)>0
                            Pcap_Ext(end) = Pload(i-1);
                            Pbat_Ext(end) = 0;
                        else
                            Pcap_Ext(end) = 0;
                            Pbat_Ext(end) = Pload(i-1);
                        end
                   end
                   
                   if (SoCb(i-1)>0.2)&&(SoCb(i-1)<0.8)
                        if Algo==1
                             asd=0;
                            [Pbat_Ext,Pcap_Ext] = FlowChartV1( Pload(i), SoCc(i-1) );
                        else
                             asd=0;
                            [Pbat_Ext,Pcap_Ext] = FlowChartV2( Pload(i), SoCc(i-1) );
                        end
                   end
                   
                   if (SoCb(i-1)>=0.8)
                       asd=0;
                       if Pload(i-1)>0
                            Pcap_Ext(end) = 0;
                            Pbat_Ext(end) = Pload(i-1);
                       else
                            Pcap_Ext(end) = Pload(i-1);
                            Pbat_Ext(end) = 0;
                       end
                   end
                   
                   
                   %[Pbat_Ext,Pcap_Ext,V0] = FilterControllerEMS( 3, dt, V0, V_dcError(i-1) );
            end
            %[Pbat_Ext,Pcap_Ext] = FlowChartV2( Pload(i), SoCc(i-1) );
            %Pbat_ExtTime(i) = Pbat_Ext;
            %Pcap_ExtTime(i) = Pcap_Ext;
            
            
            %Denormalziation
            Pbat_neu(i) = Pbat_Ext;
            %Pbat_neu(i) =   11000*( NetOutputBat(1) - 0.0 );
            
            %Pcap_neu(i) = 18500*2*( NetOutputCap(2) - 0.5 );
            Pcap_neu(i) = Pcap_Ext;
            
                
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
            
            
            % Power limitation
            if Pbat_ref(i) > Pbat_max
               Pbat_ref(i) = Pbat_max;
            end
            
            
            if Pcap_ref(i) > Pcap_max
               Pcap_ref(i) = Pcap_max;
            end
            
            
        % DC/DC Converters dynamics 
        [Pbat(i)] = RK4RC(Pbat(i-1), Pbat_ref(i-1), Pbat_ref(i),dt,ConvTau);
        [Pcap(i)] = RK4RC(Pcap(i-1), Pcap_ref(i-1), Pcap_ref(i),dt,ConvTau);
        %Pbat(i) = Pbat_ref(i);
        %Pcap(i) = Pcap_ref(i);
        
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
    
    figure(14) 
    plot(Pload,Ibat,'.')
    
    figure(15) 
    plot(t,Pbat_neu,'.b',t,Pcap_neu,'r')
    
    figure(16) 
    plot(t,Pbat_ref,'b',t,Pbat_neu,'r')%,t,0.2*VdcPID,'g--'
    title('bat')
    legend('ref','ext')
    
    figure(17) 
    plot(t,Pbat_ref,'b',t,Pbat_neu,'r')
    title('cap')
    legend('ref','ext')
    
    figure(18) 
    plot(t,Pbat_neu,'ro',t,Pcap_neu,'g',t,Pload,'b')
    title('Pload, Pcap, Pbat')
    legend('bat','cap')
    
    
    
    
    
    
    
    
    
