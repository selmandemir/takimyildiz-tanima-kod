function [a, b] = benzerlik_uydur(t, p)
t = t(:);  p = p(:);
tm = sum(t) / numel(t);  pm = sum(p) / numel(p);
a = sum(conj(t - tm) .* (p - pm)) / sum(abs(t - tm).^2);
b = pm - a * tm;
end
