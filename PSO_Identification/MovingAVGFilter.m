function [OutputFilt] = MovingAVGFilter(Input,Nt,Nf)
    
    %%%% Filtered time series
    %Nf=50;

    InputExtd = [zeros(1,Nf) Input zeros(1,Nf)];
    
    OutputFilt = 0*Input;
    
    Kernel = ones(1,2*Nf+1)/(2*Nf+1);

    %%%% Filtering

    for i=1:1:Nt
        OutputFilt(i) = sum(Kernel.*InputExtd(i:i+2*Nf));
    end
    
end

