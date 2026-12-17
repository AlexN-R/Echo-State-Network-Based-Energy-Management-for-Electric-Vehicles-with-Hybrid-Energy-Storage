function [Wres] = DecodeWeight2Matrix(NetSizes,Nw,Weights)
   %NetSizes = [Nin,Nres,Nout]; 
   Nin  = NetSizes(1);
   Nres = NetSizes(2);
   Nout = NetSizes(3);
   
   Nbus = Nres + Nin + 1;
   
   %%%
   Wres  = zeros( (Nres),(Nbus) );
   %Addrs = zeros(Nres,Nw);
   %NetWeightsAndBias = zeros(Nres,Nw+1);
   
   for neu = 1:1:(Nres)
        %NeuronWeightsAndBias(neu,:) = Weights( (Nw*(Nres) + (neu-1)*(Nw+1) + 1):(Nw*(Nres) + (neu)*(Nw+1) ) ); 
        %NeuronAddr(neu,:) = Weights((neu-1)*Nw+1:neu*Nw); 
        
        NeuronWeightsAndBias = Weights( ( Nw*Nres + (neu-1)*(Nw+1) + 1):( Nw*Nres + (neu)*(Nw+1) ) ); 
        NeuronAddr = Weights((neu-1)*Nw+1:neu*Nw); 
   
        NeuronAddr = round(NeuronAddr);
        NeuronAddr(NeuronAddr>Nbus) = 1;
        NeuronAddr(NeuronAddr<1)  = Nbus-1;
        NeuronAddr = NeuronAddr + 1;
        
        for w=1:1:Nw
            WIndex = NeuronAddr(w);           
            Wres(neu,WIndex) = NeuronWeightsAndBias(w);
        end
        
        Wres(neu,1)= NeuronWeightsAndBias(end);
        
   end
   
   %Wres(:,end)=NeuronWeightsAndBias(:,end);
   
end

