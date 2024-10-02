function rfgrid = red_fac_grid_FOL(lon,lat,z,rf,L)
% red_fac_grid_FOL calculates spatially varying reduction factor based on a
% given set of reduction factors located in the study area. The function
% was designed to find the optimal value of the correlation length (L). To
% do so, several iterations are needed. In order to improve the
% computational time, red_fac_grid_FOL is run over a 500x500 (ore less)
% grid cell.
% 
% Inputs:
% lon:      longitude grid (columns)
% lat:      latitude grid (rows)
% z:        elevation (bathy-topography)
%           lon, lat, and z may have the same size [M,N]
% rf:       given set of reduction factors levels. Must contain: [lon,lat,rf];
% L:        correlation length. Defined by user
%
% ---------
% Outputs:
% rfgrid:   two dimensinal spatially varying reduction factor [M,N]

land = [lon(:),lat(:),z(:)];

%% Parameters    
g  = 0.01;              % gamma, obs error = (E,inst+E,rep)/Var;
Rt = 6371;              % earth radio

%% Input data

rf(isnan(rf(:,3)),:)= [];

%% Reduction factor values on vector
Vback   = mean(rf(:,end));                          % background
Vo      = [rf(:,1:2) rf(:,end)-Vback];              % anomalies and coordinates
Va      = land(:,1:2);                              % topography grid

%% Covariance matrix
% Calculate distances between topography coordinates and tide gauge/ model observations

r_lat = (2*pi*Rt)/360;
DE    = zeros(size(Va,1),size(Vo,1));

for i = 1: size(Va,1)
        
    for j = 1: size(Vo,1)
        
       r_lon   = 2*pi*Rt*cosd((Va(i,2)+Vo(j,2))/2)/360;
       DE(i,j) = sqrt(((Va(i,1) - Vo(j,1))*r_lon)^2+((Va(i,2) - Vo(j,2))*r_lat)^2);
       
    end    
end

% Weitgh matrix (topography vs observations)
WD = exp((-DE.^2)./(2*L^2));
 
%% Covariance matrix
% Calculate distances among observations

TE = zeros(size(Vo,1),size(Vo,1));

for i=1:size(Vo,1)
    for j=1:size(Vo,1)
        
        r_lon   = 2*pi*Rt*cosd((Vo(i,2)+Vo(j,2))/2)/360;
        TE(i,j) = sqrt((( Vo(i,1) - Vo(j,1))*r_lon)^2+((Vo(i,2) - Vo(j,2))*r_lat)^2);
        
    end
end

%  Weight matrix between observations
WT = exp((-TE.^2)./(2*L^2));

%% Gamma = diagonal matrix (error among observations/ model points)
gamma      = g(1)*ones(size(WT,1),1);
gamma      = diag(gamma);
TTT        = WT + gamma;

%% normalizing the matrix
P         = WD*inv(TTT); 
P(P < 0)  = 0;           % remove negative values
sumapeso  = sum(P,2);
sumapeso  = max(sumapeso,1);
Pnorm     = P./repmat(sumapeso,1,size(P,2));

% topography vector
Vares   = [Va(:,1) Va(:,2) Pnorm*Vo(:,3)];
Vinterp = [Vares(:,1:2) Vares(:,end)+Vback];

% getting it back to the original grid
rfgrid = reshape(Vinterp(:,end),size(z));



















