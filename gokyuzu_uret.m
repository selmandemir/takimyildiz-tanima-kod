function [I, D] = gokyuzu_uret(tohum, ayar)
if nargin < 2, ayar.zorluk = 'orta'; end
rand('state', tohum);  randn('state', tohum);
K = katalog_oku();
boy = [600 900];
D.ra0 = 360 * rand;
D.dec0 = asind(2 * rand - 1);
D.aci = 360 * rand;
D.gorus = 40 + 30 * rand;
for a = {'ra0', 'dec0', 'aci', 'gorus'}
  if isfield(ayar, a{1}), D.(a{1}) = ayar.(a{1}); end
end
D.olcek = (boy(2) / 2) / tand(D.gorus / 2);
D.boy = boy;
switch ayar.zorluk
  case 'kolay', sinir = 6.0;  isik = 0.05;  sigma = 0.01;  sicak = 0;
  case 'orta',  sinir = 5.0;  isik = 0.25;  sigma = 0.03;  sicak = 0.0005;
  case 'zor',   sinir = 4.0;  isik = 0.50;  sigma = 0.06;  sicak = 0.002;
end
D.sinir = sinir;
[x, y, on] = gok_piksel(K.ra, K.dec, D);
g = on & K.mag <= sinir & x > -5 & x < boy(2) + 5 & y > -5 & y < boy(1) + 5;
D.x = x(g);  D.y = y(g);  D.hip = K.hip(g);  D.mag = K.mag(g);
psf = 0.9 + 0.6 * rand;
I = zeros(boy);
aki = 10 .^ (-0.4 * (D.mag - sinir));
[X, Y] = meshgrid(1:boy(2), 1:boy(1));
for k = 1:numel(D.x)
  r = ceil(4 * psf + 2);
  xs = max(1, floor(D.x(k)) - r):min(boy(2), ceil(D.x(k)) + r);
  ys = max(1, floor(D.y(k)) - r):min(boy(1), ceil(D.y(k)) + r);
  if isempty(xs) || isempty(ys), continue; end
  I(ys, xs) = I(ys, xs) + 0.12 * aki(k) * exp(-((X(ys, xs) - D.x(k)).^2 + (Y(ys, xs) - D.y(k)).^2) / (2 * psf^2));
end
yon = 2 * pi * rand;
egim = ((X - boy(2)/2) * cos(yon) + (Y - boy(1)/2) * sin(yon)) / boy(2) + 0.5;
I = I + 0.05 + isik * egim.^2;
I = I + sigma * randn(boy);
s = rand(boy) < sicak;
I(s) = 0.6 + 0.4 * rand(nnz(s), 1);
I = min(max(I, 0), 1);
end
