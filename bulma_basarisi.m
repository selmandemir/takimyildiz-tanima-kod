function [dogru, yanlis, kacan] = bulma_basarisi(Y, D, r)
gx = D.x(:);  gy = D.y(:);
icerde = gx >= 1 & gx <= D.boy(2) & gy >= 1 & gy <= D.boy(1);
gx = gx(icerde);  gy = gy(icerde);
if isempty(Y.x), dogru = 0; yanlis = 0; kacan = numel(gx); return; end
d = hypot(Y.x(:) - gx', Y.y(:) - gy');
eslesti = min(d, [], 2) <= r;
dogru = sum(eslesti);
yanlis = sum(~eslesti);
kacan = sum(min(d, [], 1) > r);
end
