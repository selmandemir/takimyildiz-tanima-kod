function [r1, r2, sira, yon, a] = ucgen_ozellik(P1, P2, P3, uzaklik)
if nargin < 4, uzaklik = 'duz'; end
if strcmp(uzaklik, 'aci')
  d = @(A, B) acosd(min(max(sum(A .* B, 2), -1), 1));
else
  d = @(A, B) hypot(A(:, 1) - B(:, 1), A(:, 2) - B(:, 2));
end
k = [d(P2, P3), d(P1, P3), d(P1, P2)];
[k, sira] = sort(k, 2, 'descend');
a = k(:, 1);
r1 = k(:, 2) ./ a;
r2 = k(:, 3) ./ a;
yon = [];
if nargout > 3 && size(P1, 2) == 2
  P = cat(3, P1, P2, P3);
  n = size(P1, 1);  i = (1:n)';
  A = [P(sub2ind(size(P), i, ones(n,1), sira(:,1))), P(sub2ind(size(P), i, 2*ones(n,1), sira(:,1)))];
  B = [P(sub2ind(size(P), i, ones(n,1), sira(:,2))), P(sub2ind(size(P), i, 2*ones(n,1), sira(:,2)))];
  C = [P(sub2ind(size(P), i, ones(n,1), sira(:,3))), P(sub2ind(size(P), i, 2*ones(n,1), sira(:,3)))];
  yon = sign((B(:,1) - A(:,1)) .* (C(:,2) - A(:,2)) - (B(:,2) - A(:,2)) .* (C(:,1) - A(:,1)));
end
end
