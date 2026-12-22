function degerlendir(kume, zorluk, parca, toplam, ayar)
if nargin < 5, ayar = struct(); end
if ~isfield(ayar, 'ad'), ayar.ad = 'varsayilan'; end
bas = 1000 * strcmp(kume, 'ayar') + 5000 * strcmp(kume, 'test');
[~, ~] = mkdir('sonuclar');
fid = fopen(fullfile('sonuclar', sprintf('%s_%s_%s_%02d.csv', kume, zorluk, ayar.ad, parca)), 'w');
fprintf(fid, 'tohum,basari,merkez_hata,aci_hata,gorus_hata,eslesen,bulunan,dogru_yildiz,yanlis_yildiz,kacan_yildiz,gercek_con,bulunan_con,sure\n');
for t = bas + (parca:toplam:100)
  [I, D] = gokyuzu_uret(t, struct('zorluk', zorluk));
  tic;
  Y = yildiz_bul(I, ayar);
  cayar = struct();
  if isfield(ayar, 'N'), cayar.N = ayar.N; end
  C = coz(Y, size(I), cayar);
  sure = toc;
  [dy, yy, ky] = bulma_basarisi(Y, D, 2.5);
  v = @(r, d) [cosd(d) * cosd(r), cosd(d) * sind(r), sind(d)];
  gc = takimyildiz_bul(D);
  if C.basari
    h = acosd(min(1, v(C.ra0, C.dec0) * v(D.ra0, D.dec0)'));
    ah = abs(mod(C.aci - D.aci + 180, 360) - 180);
    gh = C.gorus - D.gorus;
    bc = takimyildiz_bul(C);
  else
    h = NaN;  ah = NaN;  gh = NaN;  bc = '-';
  end
  fprintf(fid, '%d,%d,%.4f,%.3f,%.3f,%d,%d,%d,%d,%d,%s,%s,%.2f\n', t, C.basari && h < 1, h, ah, gh, ...
          C.eslesen, numel(Y.x), dy, yy, ky, gc, bc, sure);
end
fclose(fid);
end
