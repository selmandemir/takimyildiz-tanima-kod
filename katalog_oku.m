function K = katalog_oku()
persistent onbellek
if ~isempty(onbellek), K = onbellek; return; end
fid = fopen(fullfile('veri', 'yildizlar.csv'), 'r');
fgetl(fid);
c = textscan(fid, '%f %f %f %f %s', 'Delimiter', ',');
fclose(fid);
K.hip = c{1};  K.ra = c{2};  K.dec = c{3};  K.mag = c{4};  K.con = c{5};
K.v = [cosd(K.dec) .* cosd(K.ra), cosd(K.dec) .* sind(K.ra), sind(K.dec)];
onbellek = K;
end
