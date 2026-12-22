function [xi, eta, on] = tegetsel(ra, dec, ra0, dec0)
r = pi / 180;
sd = sin(dec * r);  cd = cos(dec * r);  sd0 = sin(dec0 * r);  cd0 = cos(dec0 * r);
dra = (ra - ra0) * r;
cr = cos(dra);
c = sd0 .* sd + cd0 .* cd .* cr;
xi = cd .* sin(dra) ./ c;
eta = (cd0 .* sd - sd0 .* cd .* cr) ./ c;
on = c > 0;
end
