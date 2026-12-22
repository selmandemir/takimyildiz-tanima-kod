function [x, y, on] = gok_piksel(ra, dec, C)
[xi, eta, on] = tegetsel(ra, dec, C.ra0, C.dec0);
t = complex(xi, eta) * exp(1i * deg2rad(C.aci));
x = C.boy(2) / 2 + 0.5 - C.olcek * real(t);
y = C.boy(1) / 2 + 0.5 - C.olcek * imag(t);
end
