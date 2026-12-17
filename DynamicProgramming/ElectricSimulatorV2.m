%%% ----------------------------------------------------------------------------
% Neural EMS Controller for Electric Vehicle with hybrid storage - 1.0.
% Author: Alex do Nascimento Ribeiro (alexnascimentor@gmail.com)
% Intitution: Universidade de Brasília  (UnB)
% Department: Departamento de Engenharia Mecânica
% Local and data:  Brasília, Distrito Federal, Brasil  - 2024

% Main paper:
% Ribeiro, A. N., MUNOZ, D. M., "Neural Network Controller for Hybrid Energy
% Management System Applied to Electric Vehicles ", under avaliation in Journal of Energy Storage 

% 
% 
% 
%%% ----------------------------------------------------------------------------
clear all
close all
%[Fitness,Pcap,Pbat,Udc,Udc_error,Ubat,Ucap,Uibat,Uicap,Icap,Ibat,Icap_dc,Ibat_dc,Iload,Idc,Ibat_rms] = ElectricSimulator(NetNeurons,Weights,Ucap0,t,V,Pload,capON,emsON)
Control = load("OptU_UDDS_Simples_451X71U_.mat");

OldTime = Control.t;                    % Time [s]
PbOpt = Control.Pb;                  % Velocity [m/s]
PcOpt = Control.Pc;                  % Velocity [m/s]


%Novo Tempo
dt=0.001;
t=OldTime(1):dt:OldTime(end);
nt=length(t);

[PbOptRS,PbOptRSFilt] = ResampleAndFilter(PbOpt,OldTime,t,dt,nt);
[PcOptRS,PcOptRSFilt] = ResampleAndFilter(PcOpt,OldTime,t,dt,nt);

Pb_ext = PbOptRSFilt;
Pc_ext = PcOptRSFilt;

%%%%
Load = load('EPAUDDSCycle01Sec.mat');
Pload = Load.Pload;

[PloadRS,PloadRSFilt] = ResampleAndFilter(Pload,OldTime,t,dt,nt);

Pload = PloadRSFilt;

%Ucap0=1;
%t=1;
%Pload=1;
figure(1)
plot(t,PbOptRS,'b.-',t,PcOptRS,'r.-',OldTime,PbOpt,'b',OldTime,PcOpt,'r',[t(1) t(end)],[0 0],'k')

figure(2)
plot(t,PbOptRSFilt,'b-.',t,PcOptRSFilt,'r-.',OldTime,PbOpt,'b',OldTime,PcOpt,'r',[t(1) t(end)],[0 0],'k')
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
    
    SOCb = 0*t;                     % Battery state of charge
    SOCc = 0*t;                     % Super capacitor state of charge
    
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
    Udc0 = 600;                 % DC bus initial voltage
    Ubat0 = 300;                % Battery internal voltage
    
    Udc(1) = Udc0;              
    
    Ubat(1) = Ubat0;
    Ucap(1) = 486*0.7;

    %Uibat(1:end)= 300;  
    Uicap(1) = 486*0.7;
    
    Qbat(1)  = 0.7*Qbat_max;
    Uibat(1) = 280; 
    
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
            
            Pbat_ref(i) = Pb_ext(i);
            Pcap_ref(i) = Pc_ext(i);
            
            % PID controller
            Udc_error(i) = ( Udc0 - Udc(i-1) );                                     % DC link voltage error
            
            Udc_error_I(i) = Udc_error_I(i-1) + Udc_error(i)*dt;
            Udc_error_D(i) = (Udc_error(i)-Udc_error(i-1))/dt;
            
            Udc_PID(i) = KP*Udc_error(i) + KI*Udc_error_I(i) + KD*Udc_error_D(i);
            
            
            % Controllers actions sumation (Neural+PID)
            Pbat_ref(i) = Pbat_ref(i) + (0.2)*( Udc_PID(i) );
            Pcap_ref(i) = Pcap_ref(i) + (0.8)*( Udc_PID(i) );
            
            
        % DC/DC Converters dynamics 
        [Pbat(i)] = RK4RC(Pbat(i-1), Pbat_ref(i-1), Pbat_ref(i),dt,ConvTau);
        [Pcap(i)] = RK4RC(Pcap(i-1), Pcap_ref(i-1), Pcap_ref(i),dt,ConvTau);
        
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
    for i=1:500:nt
      i
      a=[i/nt; (nt-i)/nt ;0];  
      %a=[sin( (pi/2)*i/nt ); cos( (pi/2)*i/nt ) ;0];  
      plot(Pload(i), Pc_ext(i),'o','Color',a,'MarkerFaceColor',a);
      hold on
    end
      hold off
      alpha(0.05)
      
    figure(11);
    plot([-15000 30000],[0 0],'k',[0 0],[-15000 30000],'k',[-15000 30000],[-15000 30000],'k')
    hold on
    for i=1:500:nt
      i
      a=[i/nt; (nt-i)/nt ;0];  
      %a=[sin( (pi/2)*i/nt ); 0 ; cos( (pi/2)*i/nt )];  
      plot(Pload(i), Pb_ext(i),'o','Color',a,'MarkerFaceColor',a);
      hold on
    end
      alpha(0.05)
      
      
      
      
      
      