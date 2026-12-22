function ozet(kume)
d = dir(fullfile('sonuclar', [kume '_*.csv']));
anahtar = regexprep({d.name}, '_\d+\.csv$', '');
[u, ~, j] = unique(anahtar);
fprintf('%-30s %5s %8s %9s %8s %8s %8s %9s %9s %7s\n', 'ayar', 'n', 'basari%', 'tky_dogru%', 'merkez', 'aci', 'gorus', 'kesinlik%', 'duyarlik%', 'sure_s');
for k = 1:numel(u)
  M = [];  con = {};
  for f = find(j == k)'
    fid = fopen(fullfile('sonuclar', d(f).name));  fgetl(fid);
    c = textscan(fid, '%f %f %f %f %f %f %f %f %f %f %s %s %f', 'Delimiter', ',');
    fclose(fid);
    M = [M; [c{1:10}, c{13}]];
    con = [con; [c{11}, c{12}]];
  end
  if isempty(M), continue; end
  b = M(:, 2) == 1;
  tky = double(strcmp(con(:, 1), con(:, 2)));
  fprintf('%-30s %5d %8.1f %9.1f %8.3f %8.2f %8.2f %9.1f %9.1f %7.1f\n', strrep(u{k}, [kume '_'], ''), ...
    size(M, 1), 100 * mean(double(b)), 100 * mean(tky), median(M(b, 3)), median(M(b, 4)), median(abs(M(b, 5))), ...
    100 * sum(M(:, 8)) / max(1, sum(M(:, 8) + M(:, 9))), 100 * sum(M(:, 8)) / max(1, sum(M(:, 8) + M(:, 10))), mean(M(:, 11)));
end
end
