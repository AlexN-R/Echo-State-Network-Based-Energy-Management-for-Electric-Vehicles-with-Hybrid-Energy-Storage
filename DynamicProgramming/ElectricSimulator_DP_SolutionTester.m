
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

%clear all
close all

%%% Cycle and control selection and Battery initial condition 
CycleStrg = 'US06'; % UDDS US06 WLTCClass2    %Manhattan LA92 Jap1015

TrackStrg = 'TrackA';     % TrackA TrackB TrackC TrackD

SoC0 = 0.25;

EMSON = 1;

SoC0Strg = string(100*SoC0);

ControlStrg = append('OptU_', CycleStrg,'_',TrackStrg,'_0p',SoC0Strg,'SOCb_499X51U_.mat'); %'SOCb_499X51U_.mat' SOCb_299X91U_Alt  %%% append('OptU_', CycleStrg,'_',TrackStrg,'_0p',SoC0Strg,'SOCb_499X51U_.mat')   %%%  append('OptU_', CycleStrg,'_',TrackStrg,'_0p',SoC0Strg,'SOCb_999X21U_TesteFinal2.mat')
LoadStrg    = append('PowerLoad_', CycleStrg,'_',TrackStrg,'_1mSec.mat');

%ControlStrg = 'OptU_US06_TrackA_0p50SOCb_499X31U_TesteFinal.mat';

%%% Times series loading 
%ControlStrg = "OptU_UDDS_trackA_0p85SOCb_499X51U_Iabs.mat";
%ControlStrg = "OptU_UDDS_trackA_0p55SOCb_499X51U_IabsTeste5.mat";

Control = load(ControlStrg); % US06 // UDDS // WLTCClass2
%Control = load("OptU_UDDS_trackA_0p55SOCb_499X51U_Iabs.mat"); % US06 // UDDS // WLTCClass2

OldTime = Control.t;                    % Time [s]
PbOpt = Control.Pb;                     % Velocity [m/s]
PcOpt = Control.Pc;                     % Velocity [m/s]

%Novo Tempo
dt=0.001;
t=OldTime(1):dt:OldTime(end);
nt=length(t);

[PbOptRS,PbOptRSFilt,PbOptStair] = ResampleAndFilter(PbOpt,OldTime,t,dt,nt);
[PcOptRS,PcOptRSFilt,PcOptStair] = ResampleAndFilter(PcOpt,OldTime,t,dt,nt);

%Pb_ext =    1*PbOptStair;
%Pc_ext =    1*PcOptStair;
Pb_ext = PbOptRSFilt;
Pc_ext = PcOptRSFilt;
%Pb_ext = PbOptRS;
%Pc_ext = PcOptRS;

% save("OptU_UDDS_Simples_451X71U_Resample_0p001s.mat","t","Pb_ext","Pc_ext")

%%%%
Load  = load(LoadStrg);                           % PowerLoad_UDDS_Track1_1mSec %PowerLoad_US06_Track1_1mSec %PowerLoad_WLTCClass2_Track1_1mSec
Pload = Load.Pload;
Theta = Load.theta;
Vel   = Load.V;

%[PloadRS,PloadRSFilt] = ResampleAndFilter(Pload,OldTime,t,dt,nt);
%Pload = PloadRSFilt;

%Ucap0=1;
%t=1;
%Pload=1;
figure(1)
plot(t,PbOptRS,'b.-',t,PcOptRS,'r.-',OldTime,PbOpt,'b',OldTime,PcOpt,'r',[t(1) t(end)],[0 0],'k')
title('Power')

figure(2)
%plot(t,PbOptStair/1000,'b-.',t,PcOptStair/1000,'r-.',OldTime,PbOpt,'b',OldTime,PcOpt,'r',[t(1) t(end)],[0 0],'k')
plot(OldTime,PbOpt/1000,'b',OldTime/1000,PcOpt,'r',[t(1) t(end)],[0 0],'k')
title('Battery and SC EMS ideal command for treatment 17')
xlabel('Time [s]')
ylabel('Power [kW]')
legend('Battery command','SC command')

%[Fitness,ErroQuad,Pcap,Pbat,Udc,Udc_error,Ubat,Ucap,Uibat,Uicap,Icap,Ibat,Icap_dc,Ibat_dc,Iload,Idc,Ibat_rms] = ElectricSimulator(NetNeurons,Weights,na,nb,Ucap0,t,V,Pload,capON,emsON)

%%% Time variables


%%% Performance results
Fitness  = 0;
Ibat_rms = 0;               % Battery RMS current
Ibat_max = 0;               % Battery RMS current


%%% Electric constants 
Cdc  = 0.005;               % DC capacitance [F]
Ccap = 5;                    % Super capacitor capacitance [F]3.55;

Rcap = 0.1;                 % Super capacitor internal resistance [ohm]
Rbat = 0.3;                 % Battery internal resistance [ohm]

ConvTau = 0.1;              % DC/DC converter time constant [s]

Ucap_max = 486;             % Supercapacitor maximum voltage [V]
Ucap_min = 486*0.35;        % Supercapacitor minimum voltage [V]

Qbat_max = 2.1*60*60*100;
Qbat_min = 0.1*Qbat_max;

Qcap_max = Ccap*Ucap_max;
Qcap_min = Ccap*Ucap_min;

Pbat_max=(257^2)/(4*Rbat);
Pcap_max=(Ucap_min^2)/(4*Rcap);

%%% PID controller constants
KP = (1*10^4);
KI = (1*10^4);
KD = (0.3*10^3);


%%% Neural Input normalization constants
Pload_max = max(Pload);                     % Maximum electric load [W]

Vmax = 28;                                  % Maximum velocity [m/s]
Vmed = 14;                                  % Medium Velocity [m/s]

Udc_erro_max = 60;                          % DC link voltage normalization constant [V]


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
    Udc_error   = 0*t;               % Voltage control error
    Udc_error_I = 0*t;               % Voltage control error integral
    Udc_error_D = 0*t;               % Voltage control error derivative
    Udc_PID    = 0*t;                % PID controller action

    % Power [W]
    Pdc  = 0*t;                      % DC bus capacitor power

    Pbat = 0*t;                      % Battery power
    Pcap = 0*t;                      % Supercapacitor power

    Pbat_ref = 0*t;                  % Battery DC/DC converter power reference
    Pcap_ref = 0*t;                  % Supercapacitor DC/DC converter power reference

    
    % Neural network vectors
%     NetInput = zeros(NetNeurons(1),nt);
%     NetOutput = zeros(NetNeurons(end),nt);
    
    Pload_norm    = 0*t;            %Normalized input values
    V_norm        = 0*t;
    Udc_erro_norm = 0*t;
    Ucap_norm     = 0*t;


%%% time loop %%%
    % Initial conditions
    Udc0 = 600;                  % DC bus initial voltage
    Ubat0 = 300;                 % Battery internal voltage
    
    Udc(1) = Udc0;              
    
    
    Ucap(1)  = 486*0.7;
    Qcap(1)  = Ccap*Ucap(1);     % 0.7*Qbat_max;
    Uicap(1) = 486*0.7;
    SoCc(1)  = 0.7;
    
    %Uibat(1:end)= 300;  
    Qbat(1)  = SoC0*Qbat_max;    % 0.7*Qbat_max;
    Uibat(1) = 290;              % 280; 
    Ubat(1)  = Uibat(1);
    SoCb(1)  = SoC0;
    
    for i=2:1:nt
        % Control action 
        
            % Pré processing (Normalization)            
%             Pload_norm(i)    = Pload(i)/Pload_max;
%             V_norm(i)        = (V(i)-Vmed)/(Vmax/2);
%             Udc_erro_norm(i) =  Udc_error(i-1)/Udc_erro_max;
%             Ucap_norm(i)     = ( Ucap(i-1) - 0.5*(Ucap_max+Ucap_min) )/( 0.5*(Ucap_max-Ucap_min) );
%             
%             
%             % Network input
%             NetInput(:,i)=[ Pload_norm(i-1) V_norm(i-1) Udc_erro_norm(i-1) Ucap_norm(i-1)]; 
%                         
%             
%             % Neuron output
%             NetOutput(:,i) = NeuronNetwork(NetInput(:,i),NetNeurons,Weights);            
            
            
            % Post processing (Denormalization)
%             Pbat_ref(i) = emsON*(0.5*10^5)*2*(NetOutput(1,i)-0.5);
%             Pcap_ref(i) = emsON*(0.5*10^5)*2*(NetOutput(2,i)-0.5)*capON;
            
            Pbat_ref(i) = EMSON*Pb_ext(i);
            Pcap_ref(i) = EMSON*Pc_ext(i);
            
            % PID controller
            Udc_error(i) = ( Udc0 - Udc(i-1) );                                     % DC link voltage error
            Udc_error_I(i) = Udc_error_I(i-1) + (Udc_error(i)+Udc_error(i-1))*(dt/2);
            Udc_error_D(i) = (Udc_error(i)-Udc_error(i-1))/dt;
            
            Udc_PID(i) = KP*Udc_error(i) + KI*Udc_error_I(i) + KD*Udc_error_D(i);
            
            
            % Controllers actions sumation (Neural+PID)
            Pbat_ref(i) = Pbat_ref(i) + (1)*(0.2)*( Udc_PID(i) );
            Pcap_ref(i) = Pcap_ref(i) + (1)*(0.8)*( Udc_PID(i) );
            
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
            Ubat(i) = Uibat(i) - Ibat(i)*Rbat; % Melhor mudar para um modelo que liga potência direto com corrente?
                        
            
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
    I_AH = sum(dt*abs(Ibat));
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
    plot(t,Idc,'g-.','MarkerSize',4)
    plot(t,Icap_dc,'r')
    plot(t,Ibat_dc,'b')
    %plot(t,Ibat_dc,'b.','MarkerSize',1)
    plot([t(1) t(end)],[0 0],'k')
    title('DC link current components')
    xlabel('time [ s ]')
    ylabel('current [ A ]')
    legend('I_{l}','I_{dc}','I_{sc, dc}','I_{bat, dc}')
    xlim([0 400])
    ylim([-25 40])
    grid on
    set(gcf, 'Renderer', 'painters')
    hold off  
    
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
    
    %a=[1; 0 ;0];
    %a=[0; 1 ;0];
    a=[1; 0 ;0];
    
    figure(10);
    %plot([-15000 30000],[0 0],'k',[0 0],[-15000 30000],'k',[-15000 30000],[-15000 30000],'k')
    plot([-15 30],[0 0],'k',[0 0],[-15 30],'k',[-15 30],[-15 30],'k')
    hold on
    for i=1:500:nt
      i
      %a=[i/nt; (nt-i)/nt ;0];  
      %a=[sin( (pi/2)*i/nt ); cos( (pi/2)*i/nt ) ;0];
      %a=[0; 1 ;0];
      %a=[1; 0 ;0];
      
      %if ( Uicap(i)<(Ucap_min+2) )
      %    a=[1; 0 ;0];
      %end
      
      plot(Pload(i)/1000, Pc_ext(i)/1000,'.','Color',a,'MarkerFaceColor',a);
      hold on
    end
      xlabel('P_{l} [kW]')
      ylabel('P_{sc,ref} [kW]')
      title('Optimal P_{sc,ref} versus P_{l} for Treatment 7')
      hold off
      xlim([-15 25])
      ylim([-15 25])
      alpha(0.05)
      grid on
      set(gcf, 'Renderer', 'painters')
      
      
    figure(11);
    %plot([-15 30],[0 0],'k',[0 0],[-15 30],'k',[-15 30],[-15 30],'k')
    plot([-15 25],[0 0],'k',[0 0],[-5 15],'k')
    hold on
    for i=1:500:nt
      i
      %a=[i/nt; (nt-i)/nt ;0];  
      %a=[sin( (pi/2)*i/nt ); 0 ; cos( (pi/2)*i/nt )];  
      
      a=[0; 0 ;1];
      
      %if ( Uicap(i)<(Ucap_min+2) )
      %    a=[1; 0 ;0];
      %end
      
      plot(Pload(i)/1000, Pb_ext(i)/1000,'.','Color',a,'MarkerFaceColor',a);
      %plot(Acel(i), Pc_ext(i),'o','Color',a,'MarkerFaceColor',a);
      hold on
    end
      xlabel('P_{l} [kW]')
      ylabel('P_{bat,ref} [kW]')
      %title('P_{l} vs P_{bat}')
      grid on
      title('Optimal P_{bat,ref} versus P_{l} for Treatment 1')
      xlim([-15 25])
      ylim([-5  15])
      alpha(0.05)
      set(gcf, 'Renderer', 'painters')
      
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
    plot(t,Pcap,t,Pc_ext)
    legend('dc/dc','neural')
    title('Super capacitor power')
    xlabel('time [ s ]')
    ylabel('power [ w ]')
    grid on 
    
    figure(15) 
    plot(t,Pbat,t,Pb_ext)
    legend('dc/dc','neural')
    title('Battery power')
    xlabel('time [ s ]')
    ylabel('power [ w ]')
    grid on 
    
    figure(16) 
    plot(t,PcOptRS,'r',t,PcOptRSFilt,'g',t,PcOptStair,'b')
    %legend('dc/dc','neural')
    %title('Battery power')
    %xlabel('time [ s ]')
    %ylabel('power [ w ]')
    grid on 
    
    
    figure(17)
    %plot(t,PbOptStair/1000,'b',t,PcOptStair/1000,'r',t,Pload/1000,'k',[t(1) t(end)],[0 0],'k')
    plot(t,PbOptStair/1000,'b-.',t,PcOptStair/1000,'r',[t(1) t(end)],[0 0],'k')
    title('Battery and SC EMS ideal command for treatment 1')
    xlabel('Time [s]')
    ylabel('Power [kW]')
    legend('Battery command','SC command')
    grid on
    
    
    figure(18)
    plot(OldTime,PbOpt/1000,'b-.')
    hold on
    plot(OldTime,PcOpt/1000,'r',[t(1) t(end)],[0 0],'k')
    title('Battery and SC optimal policy for treatment 7')
    xlabel('time [s]')
    ylabel('Power [kW]')
    grid on
    legend('Battery command','SC command')
    
    %Data exportation and Series composition
    ResetFlag = zeros(1,nt);
    ResetFlag(1) = SoC0;
    
    SampleCycles = mod(t,0.5);
    
    cond=false;
    %cond=true;
    if(cond)
        t   = t(SampleCycles==0);
        Vel = Vel(SampleCycles==0);
        Theta = Theta(SampleCycles==0);
        Pload = Pload(SampleCycles==0);
        SoCb = SoCb(SampleCycles==0);
        SoCc = SoCc(SampleCycles==0);
        Vdc_error = Udc_error(SampleCycles==0);
        Pb_neu = Pb_ext(SampleCycles==0);
        Pc_neu = Pc_ext(SampleCycles==0); 
        ResetFlag = ResetFlag(SampleCycles==0);
        save("TrainingTreatment18_DT0p5s.mat","t","Vel","Theta","Pload","SoCb","SoCc","Vdc_error","Pb_neu","Pc_neu","ResetFlag");
    end
    
    Ibat_rms
    
    
    
    
    
