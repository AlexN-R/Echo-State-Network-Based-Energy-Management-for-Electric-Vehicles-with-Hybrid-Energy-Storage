function [Pbat_Ext,Pcap_Ext] = FlowChartV2(Pload,SOCc)
    %Based on: Adaptive energy management of a battery-supercapacitor energy storage
    %system for electric vehicles based on flexible perception and neural
    %network fitting
    
    PloadThres = 2960;             %26930;
    SOCc_Min = 0.35;
    SOCc_Max = 1;
    
    SOCc_Thres = 0.88;
    
    if (SOCc >= SOCc_Thres)%(Pload >= 0)
        
        Pbat_Ext = 0;
        Pcap_Ext = Pload;

        %if (Pload < 0)&&( SOCc >= SOCc_Max )
        %    Pbat_Ext = Pload;
        %    Pcap_Ext = 0;
        %end        
        
    else
        
        Pbat_Ext = PloadThres;
        Pcap_Ext = Pload - PloadThres;
        
        if (Pload > 0)&&( SOCc <= SOCc_Min )
            Pbat_Ext = Pload;
            Pcap_Ext = 0;
        end
        
    end
    
end

