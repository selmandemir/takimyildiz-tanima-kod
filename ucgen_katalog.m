function U = ucgen_katalog()
dosya = fullfile('veri', 'ucgenler.mat');
if exist(dosya, 'file'), U = load(dosya); return; end
K = katalog_oku();
p = find(K.mag <= 4.5);
V = K.v(p, :);
n = numel(p);
D = acosd(min(max(V * V', -1), 1));
T = zeros(0, 3, 'int32');
for i = 1:n
  j = find(D(i, :) <= 30 & D(i, :) >= 3 & (1:n) > i);
  if numel(j) < 2, continue; end
  [J1, J2] = meshgrid(j, j);
  m = J1 < J2;
  J1 = J1(m);  J2 = J2(m);
  ok = D(sub2ind([n n], J1, J2)) <= 30 & D(sub2ind([n n], J1, J2)) >= 3;
  T = [T; int32([repmat(i, nnz(ok), 1), J1(ok), J2(ok)])];
end
[r1, r2, sira] = ucgen_ozellik(V(T(:,1),:), V(T(:,2),:), V(T(:,3),:), 'aci');
c = V(T(:,1),:) + V(T(:,2),:) + V(T(:,3),:);
c = c ./ sqrt(sum(c.^2, 2));
ra0 = atan2d(c(:,2), c(:,1));  dec0 = asind(c(:,3));
xy = cell(1, 3);
for k = 1:3
  q = p(T(:, k));
  [xi, eta] = tegetsel(K.ra(q), K.dec(q), ra0, dec0);
  xy{k} = [xi, eta];
end
[~, ~, ~, yon] = ucgen_ozellik(xy{1}, xy{2}, xy{3});
i = (1:size(T, 1))';
Ts = [T(sub2ind(size(T), i, sira(:,1))), T(sub2ind(size(T), i, sira(:,2))), T(sub2ind(size(T), i, sira(:,3)))];
U.yildiz = int32(p(Ts));
[U.r1, s] = sort(single(r1));
U.r2 = single(r2(s));  U.yon = int8(yon(s));  U.yildiz = U.yildiz(s, :);
U.a = single(acosd(min(max(sum(V(Ts(s,2),:) .* V(Ts(s,3),:), 2), -1), 1)));
save(dosya, '-struct', 'U', '-v7');
end
