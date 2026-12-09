% =========================================================================
%  KARSILASTIRMA: YEREL ARAMA (TEPE TIRMANMA) AYNI PROBLEMDE NE YAPAR?
% =========================================================================
%  Yerel arama, bulundugu noktanin iki komsusuna (x-1 ve x+1) bakar;
%  daha iyi olan komsu varsa oraya gider, yoksa durur.
%  Gradyan inis yontemi gibi "hep yokus asagi" gider; bu yuzden
%  basladigi vadinin dibinde (yerel minimumda) takilir.
%
%  Bu script 32 olasi baslangic noktasinin hepsini dener ve kacinin
%  global minimuma (x = 25) ulastigini sayar.
% =========================================================================

clear; clc;

f = @(x) (x - 25).^2 / 20 + 10 * (1 - cos(2*pi*(x - 25) / 8));

varis = zeros(1, 32);
fprintf(' Baslangic  ->  Durdugu nokta   f\n');
for x0 = 0:31
    x = x0;
    while true
        komsular = [x-1, x+1];
        komsular = komsular(komsular >= 0 & komsular <= 31);  % sinir disi olmasin
        [f_komsu, k] = min(f(komsular));
        if f_komsu < f(x)
            x = komsular(k);        % daha iyi komsuya git
        else
            break;                  % daha iyi komsu yok: yerel minimum
        end
    end
    varis(x0+1) = x;
    fprintf('    %2d     ->      %2d        %6.2f\n', x0, x, f(x));
end

basari = sum(varis == 25);
fprintf('\nGlobal minimuma (x = 25) ulasan baslangic: %d / 32  (%%%.1f)\n', ...
    basari, 100 * basari / 32);
fprintf('Takildigi yerel minimumlar: %s\n', mat2str(unique(varis)));
