function gercek_dene(ayar)
if nargin < 1, ayar = struct(); end
if ~isfield(ayar, 'gorus'), ayar.gorus = [15 100]; end
[~, ~] = mkdir(fullfile('gercek', 'sonuc'));
d = dir(fullfile('gercek', '*.jpg'));
fid = fopen(fullfile('sonuclar', 'gercek.csv'), 'w');
fprintf(fid, 'dosya,beklenen,basari,merkezdeki,gorunenler,gorus,eslesen,bulunan_yildiz,sure\n');
for i = 1:numel(d)
  I = imread(fullfile('gercek', d(i).name));
  t = regexp(d(i).name, '_([A-Za-z]+)\.', 'tokens', 'once');
  beklenen = t{1};
  tic;
  Y = yildiz_bul(I);
  C = coz(Y, [size(I, 1) size(I, 2)], ayar);
  sure = toc;
  if C.basari
    [m, g] = takimyildiz_bul(C);
    ok = strcmp(m, beklenen) || any(strcmp(g, beklenen));
    gs = strjoin(g(1:min(6, end))', ' ');
  else
    m = '-';  gs = '-';  ok = -1;
  end
  fprintf(fid, '%s,%s,%d,%s,%s,%.1f,%d,%d,%.1f\n', d(i).name, beklenen, ok, m, gs, C.gorus, C.eslesen, numel(Y.x), sure);
  fprintf('%-12s beklenen %s  sonuc %d  merkez %s  gorunen %s  gorus %.1f  eslesen %d  (%.1fs)\n', ...
         d(i).name, beklenen, ok, m, gs, C.gorus, C.eslesen, sure);
  f = figure('visible', 'off', 'Position', [0 0 1000 760]);
  ciz(I, C, d(i).name);
  print(f, '-dpng', '-r90', fullfile('gercek', 'sonuc', strrep(d(i).name, '.jpg', '_sonuc.png')));
  close(f);
end
fclose(fid);
end
