function [SF_red,rfgrid] = red_fac(SF,rf_lonlat,prevcalc)

% outputs:
% --------
% lon         = SF.lon;
% lat         = SF.lat;
% z           = SF.z;
% wb          = SF.wb;
% FloodDepth  = SF.FloodDepth;
% rfgrid      = reduction factor;

% In case of spatially uniform reduction factor (only one value of
% reduction factor is inputed)
if size(rf_lonlat,1)== 1

    rfgrid = rf_lonlat(1,end).*ones(size(SF.z,1),size(SF.z,2));

    % Calculate spatally varying reduction factor
else

    % find the optimal value of the interpolation lenght (L)
    L_opt = find_opt_L(SF,rf_lonlat);

    % calculates reduction factor using the full resolution
    rfgrid= red_fac_grid(SF.lon,SF.lat,SF.z,rf_lonlat,L_opt);

end

%% Apply the reduction factor to the inundated area

if exist('prevcalc','var')== 0 % to calculate coastline and distmat_int
    SF_red= red_fac_appl(SF.lon,SF.lat,SF.z,SF.wb,SF.FloodDepth,rfgrid);
else
    SF_red= red_fac_appl(SF.lon,SF.lat,SF.z,SF.wb,SF.FloodDepth,rfgrid,prevcalc);
end
































