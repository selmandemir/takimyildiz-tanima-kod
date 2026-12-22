function v = yon_vektoru(ra, dec)
r = pi / 180;
v = [cos(dec * r) * cos(ra * r); cos(dec * r) * sin(ra * r); sin(dec * r)];
end
