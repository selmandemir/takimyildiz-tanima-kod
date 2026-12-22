clear; close all; clc;
if exist('OCTAVE_VERSION', 'builtin'), pkg('load', 'image'); end
dosya = fullfile('gercek', '01_Ori.jpg');

if isempty(dosya)
  [I, D] = gokyuzu_uret(7, struct('zorluk', 'orta'));
else
  I = imread(dosya);
end
if size(I, 3) == 3, G = rgb2gray(im2double(I)); else, G = im2double(I); end

G1 = medfilt2(G, [3 3], 'symmetric');
G1 = imfilter(G1, fspecial('gaussian', 7, 1.2), 'replicate');
k = medfilt2(imresize(G1, 1/8, 'bilinear'), [7 7], 'symmetric');
A = imresize(k, size(G1), 'bilinear');
R = G1 - A;
s = 1.4826 * median(abs(R(:) - median(R(:))));
B = bwareaopen(R > 5 * s, 2);

figure('Name', '1 - Yildiz bulma');
subplot(2,2,1); imshow(G, []); title('Gri goruntu');
subplot(2,2,2); imshow(A, []); title('Arka plan tahmini (buyuk medyan filtre)');
subplot(2,2,3); imhist(R(abs(R) < 10 * s)); title('Arka plan cikarilmis histogram');
[~, nb] = bwlabel(B);
subplot(2,2,4); imshow(B); title(sprintf('Esik = 5 x gurultu (%d bilesen)', nb));

Y = yildiz_bul(I);
figure('Name', '2 - En parlak yildizlar ve ucgenler');
imshow(G, []); hold on;
n = min(18, numel(Y.x));
plot(Y.x(1:n), Y.y(1:n), 'o', 'Color', [1 0.3 0.3], 'MarkerSize', 12, 'LineWidth', 1.5);
T = nchoosek(1:min(5, n), 3);
for t = 1:size(T, 1)
  plot(Y.x(T(t, [1 2 3 1])), Y.y(T(t, [1 2 3 1])), '-', 'Color', [1 1 0.4]);
end
title(sprintf('%d yildiz bulundu; ucgenler en parlak %d yildizdan kurulur', numel(Y.x), n));
hold off;

tic;
C = coz(Y, [size(I, 1) size(I, 2)], struct('gorus', [15 100]));
fprintf('Cozum suresi: %.1f s\n', toc);
figure('Name', '3 - Sonuc');
ciz(I, C, '');
if C.basari
  [m, g] = takimyildiz_bul(C);
  fprintf('Goruntu merkezi: RA %.2f, Dec %.2f derece (takimyildiz: %s)\n', C.ra0, C.dec0, m);
  fprintf('Gorus acisi: %.1f derece, donme: %.1f derece, dogrulanan yildiz: %d\n', C.gorus, C.aci, C.eslesen);
  fprintf('Gorunen takimyildizlar: %s\n', strjoin(g', ', '));
  if exist('D', 'var')
    fprintf('Dogru cevap: RA %.2f, Dec %.2f, gorus %.1f, donme %.1f\n', D.ra0, D.dec0, D.gorus, D.aci);
  end
else
  fprintf('Cozulemedi (yeterli yildiz eslesmedi).\n');
end
