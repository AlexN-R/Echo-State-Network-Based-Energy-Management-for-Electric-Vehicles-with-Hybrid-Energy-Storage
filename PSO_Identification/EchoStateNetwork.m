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

function [ Output, NetState] = EchoStateNetwork(Input,NetState,NetSizes,Wres,Wout)
   %[Output,NetState] =    RedeNeuralEcho(Input,NetState,NetNeurons,W)
   %NetSizes = [Nin,Nres,Nout]; 
   Xexp = [1; Input; NetState];
   
   Nout = NetSizes(3);
   
   Phi = Wres*Xexp;
    
   %NetState = 1./( 1 + exp(-pi.*Phi) );
   %NetState = (2./( 1 + exp(-pi.*Phi) ))-1;
   
   %Relu Activation
   NetStateMax = max(0,Phi);
   NetState = min(1,NetStateMax);
   
   
   Output = Wout*NetState;
   
end

