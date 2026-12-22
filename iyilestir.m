function C = iyilestir(C, Y, K)
boy = C.boy;
merkez = complex(boy(2) / 2 + 0.5, boy(1) / 2 + 0.5);
n = min(60, numel(Y.x));
P = complex(Y.x(1:n), Y.y(1:n));
dog = find(K.mag <= 6);
for tekrar = 1:3
  v0 = yon_vektoru(C.ra0, C.dec0);
  yakin = dog(K.v(dog, :) * v0 > cosd(60));
  [xi, eta, on] = tegetsel(K.ra(yakin), K.dec(yakin), C.ra0, C.dec0);
  yk = yakin(on);  t = complex(xi(on), eta(on));
  pk = C.A * t + C.B;
  ic = real(pk) > 0 & real(pk) < boy(2) & imag(pk) > 0 & imag(pk) < boy(1);
  yk = yk(ic);  t = t(ic);  pk = pk(ic);
  [~, s] = sort(K.mag(yk));  s = s(1:min(numel(s), 2 * n));
  yk = yk(s);  t = t(s);  pk = pk(s);
  [d, j] = min(abs(P - pk.'), [], 2);
  e = d <= 0.008 * boy(2);
  if nnz(e) < 4, return; end
  [C.A, C.B] = benzerlik_uydur(t(j(e)), P(e));
  tc = (merkez - C.B) / C.A;
  [C.ra0, C.dec0] = ters_tegetsel(real(tc), imag(tc), C.ra0, C.dec0);
  [xi, eta] = tegetsel(K.ra(yk), K.dec(yk), C.ra0, C.dec0);
  [C.A, C.B] = benzerlik_uydur(complex(xi(j(e)), eta(j(e))), P(e));
end
C.eslesen = nnz(e);
C.olcek = abs(C.A);
C.aci = mod(rad2deg(angle(-C.A)), 360);
C.gorus = 2 * atand((boy(2) / 2) / C.olcek);
end
