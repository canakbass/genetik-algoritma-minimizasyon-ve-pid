function [r, tohum] = rasgele(tohum)
% RASGELE  (0,1) araliginda bir rastgele sayi uretir.
%
%   [r, tohum] = rasgele(tohum)
%
%   Park-Miller "minimal standard" ureteci (Park & Miller, 1988):
%       tohum_yeni = (16807 * tohum) mod (2^31 - 1)
%       r          = tohum_yeni / (2^31 - 1)
%
%   Neden MATLAB'in rand() fonksiyonunu kullanmiyoruz?
%   MATLAB ve Octave'in rand() ureteci ayni tohumla bile FARKLI sayilar
%   uretir. Bu ureteci kendimiz yazdigimiz icin kod MATLAB'da da Octave'da
%   da birebir ayni sayilari uretir; boylece sunumdaki tablolar her
%   ortamda kodun ciktisiyla ayni olur.
%
%   16807 * (2^31 - 1) < 2^53 oldugundan islem double tipinde tam
%   (yuvarlama hatasiz) yapilir.

    M = 2147483647;                 % 2^31 - 1 (bir asal sayi)
    tohum = mod(16807 * tohum, M);  % durumu guncelle
    r = tohum / M;                  % (0,1) araligina olcekle
end
