function rapor_sekilleri()
[~, ~] = mkdir('sekiller');
z = {'kolay', 'orta', 'zor'};
f = figure('visible', 'off', 'Position', [0 0 1500 420]);
for k = 1:3
  [I, D] = gokyuzu_uret(5010 + k, struct('zorluk', z{k}));
  C = coz(yildiz_bul(I), size(I));
  subplot(1, 3, k);  ciz(I, C, z{k});
  [m, ~, cz] = takimyildiz_bul(C);
  title(sprintf('%s: %s (%d yildiz)', z{k}, cz.ad(m), C.eslesen), 'Interpreter', 'none');
end
print(f, '-dpng', '-r110', fullfile('sekiller', '1_zorluk_ornekleri.png'));  close(f);

[I, D] = gokyuzu_uret(5013, struct('zorluk', 'zor'));
G1 = medfilt2(I, [3 3], 'symmetric');
G2 = imfilter(G1, fspecial('gaussian', 7, 1.2), 'replicate');
A = imresize(medfilt2(imresize(G2, 1/8, 'bilinear'), [7 7], 'symmetric'), size(G2), 'bilinear');
R = G2 - A;
s = 1.4826 * median(abs(R(:) - median(R(:))));
B = bwareaopen(R > 5 * s, 2);
Y = yildiz_bul(I);
f = figure('visible', 'off', 'Position', [0 0 1300 760]);
subplot(2, 3, 1); imshow(I); title('Zor goruntu (isik kirliligi + gurultu)');
subplot(2, 3, 2); imshow(G1); title('3x3 medyan filtre');
subplot(2, 3, 3); imshow(A, []); title('Arka plan tahmini');
subplot(2, 3, 4); imshow(R, [-3*s 10*s]); title('Arka plan cikarilmis');
subplot(2, 3, 5); imshow(B); title('Esik: 5 x gurultu');
subplot(2, 3, 6); imshow(I); hold on;
plot(D.x, D.y, 'o', 'Color', [0.3 1 0.3], 'MarkerSize', 9);
plot(Y.x, Y.y, '+', 'Color', [1 0.3 0.3], 'MarkerSize', 7, 'LineWidth', 1.2);
title('Yesil: gercek yildiz, kirmizi: bulunan');  hold off;
print(f, '-dpng', '-r100', fullfile('sekiller', '2_yildiz_bulma_adimlari.png'));  close(f);

ayarlar = {'yok_yok', 'medyan_yok', 'yok_medyan', 'medyan_tophat', 'medyan_medyan', 'medyan+gauss_medyan'};
etiket = {'filtre yok / arka yok', 'medyan / arka yok', 'filtre yok / medyan', 'medyan / top-hat', 'medyan / medyan', 'medyan+Gauss / medyan'};
O = zeros(numel(ayarlar), 3);
for a = 1:numel(ayarlar)
  for k = 1:3
    d = dir(fullfile('sonuclar', sprintf('test_%s_%s_*.csv', z{k}, ayarlar{a})));
    b = [];
    for i = 1:numel(d)
      fid = fopen(fullfile('sonuclar', d(i).name));  fgetl(fid);
      c = textscan(fid, '%f %f %*[^\n]', 'Delimiter', ',');  fclose(fid);
      b = [b; c{2}];
    end
    O(a, k) = 100 * mean(b);
  end
end
f = figure('visible', 'off', 'Position', [0 0 1100 480]);
barh(O);  set(gca, 'YTickLabel', etiket, 'FontSize', 10, 'YDir', 'reverse');  xlim([0 105]);  grid on;
legend(z, 'Location', 'southeastoutside');  xlabel('Dogru cozum (%)');
title('Test kumesi (her zorlukta 100 goruntu): yildiz bulma ayarlarina gore basari');
print(f, '-dpng', '-r110', fullfile('sekiller', '3_ayarlara_gore_basari.png'));  close(f);

L = [57 81 68 31];
if exist(fullfile('gercek_noirlab', 'img', '057.jpg'), 'file')
  f = figure('visible', 'off', 'Position', [0 0 1300 1300]);
  for k = 1:4
    I = imread(fullfile('gercek_noirlab', 'img', sprintf('%03d.jpg', L(k))));
    C = coz(yildiz_bul(I), [size(I, 1) size(I, 2)], struct('gorus', [15 100]));
    subplot(2, 2, k);  ciz(I, C, '');
    m = takimyildiz_bul(C);
    title(sprintf('Merkez: %s, gorus %.0f derece, %d yildiz', m, C.gorus, C.eslesen), 'Interpreter', 'none');
  end
  print(f, '-dpng', '-r80', fullfile('sekiller', '4_gercek_fotograf_ornekleri.png'));  close(f);
end
end
