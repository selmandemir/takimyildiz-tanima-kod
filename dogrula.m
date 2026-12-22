function [e, beklenen] = dogrula(K, dog, ra0, dec0, A, B, Pd, boy, yaricap)
v0 = yon_vektoru(ra0, dec0);
yakin = dog(K.v(dog, :) * v0 > 0.342);
[xi, eta, on] = tegetsel(K.ra(yakin), K.dec(yakin), ra0, dec0);
pk = A * complex(xi, eta) + B;
ic = on & real(pk) > 0 & real(pk) < boy(2) & imag(pk) > 0 & imag(pk) < boy(1);
pk = pk(ic);  mag = K.mag(yakin(ic));
e = 0;  beklenen = Inf;
if isempty(pk), return; end
[~, s] = sort(mag);
M = min(numel(pk), 2 * numel(Pd));
pk = pk(s(1:M));
e = sum(min(abs(Pd(:) - pk.'), [], 2) <= yaricap);
beklenen = numel(Pd) * min(1, M * pi * yaricap^2 / (boy(1) * boy(2)));
end
