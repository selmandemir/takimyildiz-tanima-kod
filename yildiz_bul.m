function Y = yildiz_bul(I, ayar)
if nargin < 2, ayar = struct(); end
if ~isfield(ayar, 'filtre'), ayar.filtre = 'medyan+gauss'; end
if ~isfield(ayar, 'arka'), ayar.arka = 'medyan'; end
if ~isfield(ayar, 'k'), ayar.k = 5; end
if size(I, 3) == 3, I = rgb2gray(I); end
G = im2double(I);

if any(strcmp(ayar.filtre, {'medyan', 'medyan+gauss'}))
  G = medfilt2(G, [3 3], 'symmetric');
end
if any(strcmp(ayar.filtre, {'gauss', 'medyan+gauss'}))
  G = imfilter(G, fspecial('gaussian', 7, 1.2), 'replicate');
end

switch ayar.arka
  case 'yok'
    A = median(G(:)) * ones(size(G));
  case 'tophat'
    A = imopen(G, strel('square', 15));
  case 'medyan'
    k = imresize(G, 1/8, 'bilinear');
    k = medfilt2(k, [7 7], 'symmetric');
    A = imresize(k, size(G), 'bilinear');
end
R = G - A;

s = 1.4826 * median(abs(R(:) - median(R(:))));
B = R > ayar.k * s;
B = bwareaopen(B, 2);

[L, n] = bwlabel(B, 8);
if n == 0
  Y = struct('x', [], 'y', [], 'aki', []);  return;
end
[yy, xx] = find(L);
l = L(L > 0);
w = R(L > 0);
w = max(w, 0);
Y.aki = accumarray(l, w);
Y.x = accumarray(l, w .* xx) ./ Y.aki;
Y.y = accumarray(l, w .* yy) ./ Y.aki;
[Y.aki, s] = sort(Y.aki, 'descend');
Y.x = Y.x(s);  Y.y = Y.y(s);
end
