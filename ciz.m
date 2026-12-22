function ciz(I, C, baslik)
if nargin < 3, baslik = ''; end
imshow(I, []);  hold on;
if ~C.basari
  title([baslik ' - cozulemedi'], 'Interpreter', 'none');  return;
end
[merkezdeki, gorunen, cz] = takimyildiz_bul(C);
for k = 1:size(cz.xy, 1)
  plot(cz.xy(k, [1 3]), cz.xy(k, [2 4]), '-', 'Color', [0.2 0.8 1], 'LineWidth', 1.2, 'Clipping', 'on');
end
for k = 1:numel(gorunen)
  m = strcmp(cz.con, gorunen{k});
  x = mean([cz.xy(m, 1); cz.xy(m, 3)]);  y = mean([cz.xy(m, 2); cz.xy(m, 4)]);
  x = min(max(x, 30), C.boy(2) - 60);  y = min(max(y, 15), C.boy(1) - 15);
  text(x, y, cz.ad(gorunen{k}), 'Color', [1 0.85 0.3], 'FontSize', 10, 'FontWeight', 'bold');
end
set(gca, 'XLim', [0.5 C.boy(2) + 0.5], 'YLim', [0.5 C.boy(1) + 0.5], 'Clipping', 'on');
axis off;
title(sprintf('%s merkez: %s (RA %.1f, Dec %.1f), gorus %.0f derece, %d yildiz dogrulandi', ...
      baslik, cz.ad(merkezdeki), C.ra0, C.dec0, C.gorus, C.eslesen), 'Interpreter', 'none');
hold off;
end
