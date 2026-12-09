% =========================================================================
%  DENEY: GA KAC CALISTIRMADA GLOBAL MINIMUMU BULUYOR?
% =========================================================================
%  GA rastgelelige dayanir; tek bir calistirma sans eseri iyi ya da kotu
%  olabilir. Bu yuzden ayni problemi 200 farkli tohumla cozup global
%  minimumun (x = 25) kac kez bulundugunu sayiyoruz. Sonra Pm, N ve G
%  parametrelerini tek tek degistirip etkilerine bakiyoruz.
%
%  200 tohum, ana tohumdan (ogrenci numarasi) rasgele.m ile uretilir;
%  ardisik tamsayilar kullanilmaz cunku bu uretecte ardisik tohumlar
%  birbirine cok benzeyen ilk sayilar verir.
%
%  Sure: birkac saniye - bir dakika (ortama gore).
% =========================================================================

clear; clc;

f  = @(x) (x - 25).^2 / 20 + 10 * (1 - cos(2*pi*(x - 25) / 8));
L  = 5;  Pc = 0.8;
K  = 200;                         % deneme sayisi

% 200 bagimsiz tohum uret
tohumlar = zeros(1, K);
s = 232801068;
for k = 1:K
    [~, s] = rasgele(s);
    tohumlar(k) = s;
end

% Denenecek ayarlar:  [N  G  Pm]   (ilk satir: sunumdaki varsayilan ayar)
ayarlar = [ 6  30  0.05
            6  30  0.00
            6  30  0.01
            6  30  0.10
            4  30  0.05
           10  30  0.05
            6  10  0.05
            6  60  0.05 ];

fprintf('   N    G     Pm    Basari (global min bulundu)\n');
for a = 1:size(ayarlar, 1)
    N = ayarlar(a, 1);  G = ayarlar(a, 2);  Pm = ayarlar(a, 3);
    basari = 0;
    for k = 1:K
        [~, fb] = ga_calistir(f, tohumlar(k), N, L, Pc, Pm, G);
        if fb < 1e-9
            basari = basari + 1;
        end
    end
    fprintf('  %2d   %2d   %.2f     %3d / %d  (%%%.1f)\n', ...
        N, G, Pm, basari, K, 100 * basari / K);
end
