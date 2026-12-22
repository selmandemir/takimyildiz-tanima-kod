function [merkezdeki, gorunen, cizgi] = takimyildiz_bul(C)
persistent L T
K = katalog_oku();
if isempty(L)
  fid = fopen(fullfile('veri', 'cizgiler.csv'), 'r');  fgetl(fid);
  c = textscan(fid, '%s %f %f', 'Delimiter', ',');  fclose(fid);
  L.con = c{1};  [~, L.i1] = ismember(c{2}, K.hip);  [~, L.i2] = ismember(c{3}, K.hip);
  fid = fopen(fullfile('veri', 'takimyildizlar.csv'), 'r', 'n', 'UTF-8');  fgetl(fid);
  c = textscan(fid, '%s %s %s', 'Delimiter', ',');  fclose(fid);
  T.kisa = c{1};  T.ad = c{2};
end
v0 = [cosd(C.dec0) * cosd(C.ra0), cosd(C.dec0) * sind(C.ra0), sind(C.dec0)];
[~, k] = max(K.v * v0');
merkezdeki = K.con{k};
[x1, y1, on1] = gok_piksel(K.ra(L.i1), K.dec(L.i1), C);
[x2, y2, on2] = gok_piksel(K.ra(L.i2), K.dec(L.i2), C);
ic = @(x, y) x >= 1 & x <= C.boy(2) & y >= 1 & y <= C.boy(1);
g = on1 & on2 & (ic(x1, y1) | ic(x2, y2));
cizgi.xy = [x1(g), y1(g), x2(g), y2(g)];
cizgi.con = L.con(g);
[u, ~, j] = unique(cizgi.con);
say = accumarray(j(:), 1);
[~, s] = sort(say, 'descend');
gorunen = u(s);
cizgi.ad = containers.Map(T.kisa, T.ad);
end
