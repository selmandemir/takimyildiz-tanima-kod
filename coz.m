function C = coz(Y, boy, ayar)
if nargin < 3, ayar = struct(); end
if ~isfield(ayar, 'gorus'), ayar.gorus = [35 75]; end
if ~isfield(ayar, 'N'), ayar.N = 18; end
if ~isfield(ayar, 'tol'), ayar.tol = 0.012; end
if ~isfield(ayar, 'sure'), ayar.sure = 30; end
saat = tic;
K = katalog_oku();
U = ucgen_katalog();
C = struct('basari', false, 'ra0', NaN, 'dec0', NaN, 'aci', NaN, 'olcek', NaN, 'gorus', NaN, 'eslesen', 0, 'boy', boy);
n = min(ayar.N, numel(Y.x));
if n < 4, return; end
pd = [boy(2) / ayar.gorus(2), boy(2) / ayar.gorus(1)];
T = nchoosek(1:n, 3);
P = [Y.x(:), Y.y(:)];
[r1, r2, sira, yon, a] = ucgen_ozellik(P(T(:,1),:), P(T(:,2),:), P(T(:,3),:));
i = (1:size(T, 1))';
Ts = [T(sub2ind(size(T), i, sira(:,1))), T(sub2ind(size(T), i, sira(:,2))), T(sub2ind(size(T), i, sira(:,3)))];
kesin = a <= 30 * pd(1) & a >= 3.5 * pd(2);
ok = a <= 30 * pd(2) & a >= 3 * pd(1) & r2 > 0.1;
Ts = Ts(ok, :);  r1 = r1(ok);  r2 = r2(ok);  yon = yon(ok);  a = a(ok);  kesin = kesin(ok);
[~, s] = sortrows([~kesin, max(Ts, [], 2), -a]);
Ts = Ts(s, :);  r1 = r1(s);  r2 = r2(s);  yon = yon(s);  a = a(s);
dog = find(K.mag <= 5.5);
nd = min(40, numel(Y.x));
Pd = complex(Y.x(1:nd), Y.y(1:nd));
yaricap = 0.008 * boy(2);
merkez = complex(boy(2) / 2 + 0.5, boy(1) / 2 + 0.5);
enIyi = 0;
for k = 1:numel(r1)
  lo = find(U.r1 >= r1(k) - ayar.tol, 1);
  hi = find(U.r1 <= r1(k) + ayar.tol, 1, 'last');
  if isempty(lo) || isempty(hi) || hi < lo, continue; end
  j = lo - 1 + find(abs(U.r2(lo:hi) - r2(k)) <= ayar.tol & U.yon(lo:hi) == yon(k) & ...
      a(k) ./ U.a(lo:hi) >= 0.9 * pd(1) & a(k) ./ U.a(lo:hi) <= 1.1 * pd(2));
  for m = j(:)'
    q = double(U.yildiz(m, :));
    p = complex(Y.x(Ts(k, :)), Y.y(Ts(k, :)));
    v = sum(K.v(q, :), 1);  v = v / norm(v);
    ra0 = atan2(v(2), v(1)) * 180 / pi;  dec0 = asin(v(3)) * 180 / pi;
    for tekrar = 1:2
      [xi, eta] = tegetsel(K.ra(q), K.dec(q), ra0, dec0);
      [A, B] = benzerlik_uydur(complex(xi, eta), p);
      tc = (merkez - B) / A;
      [ra0, dec0] = ters_tegetsel(real(tc), imag(tc), ra0, dec0);
    end
    [xi, eta] = tegetsel(K.ra(q), K.dec(q), ra0, dec0);
    [A, B] = benzerlik_uydur(complex(xi, eta), p);
    olcek = abs(A) * pi / 180;
    if olcek < 0.9 * pd(1) || olcek > 1.1 * pd(2), continue; end
    [e, beklenen] = dogrula(K, dog, ra0, dec0, A, B, Pd, boy, yaricap);
    puan = e - beklenen;
    if puan > enIyi && e >= beklenen + 4 * sqrt(beklenen) + 3 && e >= max(6, 0.35 * nd)
      enIyi = puan;
      C.ra0 = ra0;  C.dec0 = dec0;  C.A = A;  C.B = B;  C.eslesen = e;  C.beklenen = beklenen;
    end
  end
  if enIyi >= max(8, 0.5 * nd), break; end
  if toc(saat) > ayar.sure, break; end
end
if enIyi > 0 && C.eslesen >= 6
  C.basari = true;
  C.olcek = abs(C.A);
  C.aci = mod(rad2deg(angle(-C.A)), 360);
  C.gorus = 2 * atand((boy(2) / 2) / C.olcek);
  C = iyilestir(C, Y, K);
end
end
