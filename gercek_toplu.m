function gercek_toplu(klasor, parca, toplam)
if nargin < 2, parca = 1; toplam = 1; end
fid = fopen(fullfile(klasor, 'liste.csv'), 'r', 'n', 'UTF-8');  fgetl(fid);
c = textscan(fid, '%f %s %*[^\n]', 'Delimiter', ',');  fclose(fid);
no = c{1};  con = c{2};
out = fopen(fullfile(klasor, sprintf('sonuc_%02d.csv', parca)), 'w');
fprintf(out, 'no,beklenen,sonuc,merkezdeki,gorunenler,ra0,dec0,aci,olcek,gorus,eslesen,bulunan_yildiz,sure\n');
for i = parca:toplam:numel(no)
  dosya = fullfile(klasor, 'img', sprintf('%03d.jpg', no(i)));
  try
    I = imread(dosya);
  catch
    continue;
  end
  if size(I, 3) > 3, I = I(:, :, 1:3); end
  tic;
  Y = yildiz_bul(I);
  C = coz(Y, [size(I, 1) size(I, 2)], struct('gorus', [15 100]));
  sure = toc;
  if C.basari
    [m, g] = takimyildiz_bul(C);
    ok = double(strcmp(m, con{i}) || any(strcmp(g, con{i})));
    gs = strjoin(g(1:min(8, end))', ' ');
  else
    m = '-';  gs = '-';  ok = -1;
  end
  fprintf(out, '%d,%s,%d,%s,%s,%.5f,%.5f,%.4f,%.3f,%.2f,%d,%d,%.1f\n', no(i), con{i}, ok, m, gs, ...
          C.ra0, C.dec0, C.aci, C.olcek, C.gorus, C.eslesen, numel(Y.x), sure);
end
fclose(out);
end
