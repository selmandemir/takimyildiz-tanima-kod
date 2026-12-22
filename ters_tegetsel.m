function [ra, dec] = ters_tegetsel(xi, eta, ra0, dec0)
r = pi / 180;
rho = hypot(xi, eta);
c = atan(rho);
sd0 = sin(dec0 * r);  cd0 = cos(dec0 * r);
dec = asin(cos(c) .* sd0 + (eta .* sin(c) .* cd0) ./ max(rho, eps)) / r;
dec(rho == 0) = dec0;
ra = ra0 + atan2(xi .* sin(c), rho .* cd0 .* cos(c) - eta .* sd0 .* sin(c)) / r;
ra = mod(ra, 360);
end
