function [SF,fwl,L] = MatFlood_StaticFlooding(lon, lat, z, wl, wb)
tic 

% Inputs:
%---------
%
% lon:  matrix of MxN containing the values of longitude
%
% lat:  matrix of MxN containing the values of latitude
%
% z:    matrix of MxN containing the values of elevation (bathy and 
%       topography)
%
% wl:   flood water level. 
%       When using more than one value of flood water level (spatially  
%       varying flood water level), wl should be constructed as a vector 
%       containing lon, lat, and water level information. 
%       Example:
%           [-71.0285   42.3317    1.0000
%           -71.0233   42.3470    1.5000
%           -71.0342   42.3128    1.7000];
%       When using univariate water level (spatially uniform flood water 
%       level), wl can contain only the value of the flood water level, or 
%       [lon,lat,wl] information.
%       Example:
%       wl = 1.4; or wl = [-71.0342 42.3128 1.4];
%
% wb: location point [lon,lat], indicating a point on the sea

% Outputs:
%----------
%
% SF:                   structure containing:
% FloodDepth:           matrix of MxN contaning the flood depth only on  
%                       those grids where land is flooded
% FloodDepthAndSea:     matrix of MxN contaning the flood depth over land
%                       and the sea area
% Input parameters:     wb (point to indicate water), lon (longitudes), lat
%                       (latitudes), z (elevation)
% fwl:                  flood water level. fwl would be in a MxN grid 
%                       format if the spatially varying option is used
%                       and a scalar value if the uniform water level is 
%                       used instead.


%% If using spatially varying flood water level
if size(wl,1)>1

    disp('Calculating spatially varying water level...')

    % Get spatially varying flood water level
    [fwl, L] = spat_var_wl(lon,lat,z,wl);

    %% If univariate flood water level
elseif size(wl,1)== 1

    fwl = wl(1,end);
end


%% Run Flood Static Method
disp('Applying static method to simulate flooding...')

SF = StaticFlooding(lon,lat,z, fwl, wb); 
toc

