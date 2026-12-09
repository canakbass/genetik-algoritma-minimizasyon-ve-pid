function [x_en_iyi, f_en_iyi] = ga_calistir(f, tohum, N, L, Pc, Pm, G)
% GA_CALISTIR  ga_ornek.m ile AYNI genetik algoritmanin, ekrana bir sey
% yazmayan fonksiyon hali. basari_deneyi.m bunu yuzlerce kez cagirir.
%
%   [x_en_iyi, f_en_iyi] = ga_calistir(f, tohum, N, L, Pc, Pm, G)
%
% Adimlar ve rastgele sayi cekme sirasi ga_ornek.m ile birebir aynidir;
% ayni parametre ve tohumla ayni sonucu verir.

    agirlik = 2.^(L-1:-1:0);

    % Baslangic populasyonu
    pop = zeros(N, L);
    for i = 1:N
        for j = 1:L
            [r, tohum] = rasgele(tohum);
            pop(i, j) = (r < 0.5);
        end
    end

    for nesil = 0:G
        x  = pop * agirlik';
        fx = f(x);
        F  = 1 ./ (1 + fx);
        [f_min, i_en_iyi] = min(fx);
        en_iyi_birey = pop(i_en_iyi, :);
        if nesil == G
            break;
        end

        % Secim (rulet tekerlegi)
        kum = cumsum(F / sum(F));
        secilen = zeros(N, L);
        for k = 1:N
            [r, tohum] = rasgele(tohum);
            idx = find(r <= kum, 1, 'first');
            if isempty(idx), idx = N; end
            secilen(k, :) = pop(idx, :);
        end

        % Caprazlama (tek nokta)
        cocuk = secilen;
        for k = 1:2:N
            [r, tohum] = rasgele(tohum);
            if r < Pc
                [r2, tohum] = rasgele(tohum);
                nokta = 1 + floor(r2 * (L-1));
                a = secilen(k, :);
                b = secilen(k+1, :);
                cocuk(k,   :) = [a(1:nokta), b(nokta+1:L)];
                cocuk(k+1, :) = [b(1:nokta), a(nokta+1:L)];
            end
        end

        % Mutasyon (bit cevirme)
        for i = 1:N
            for j = 1:L
                [r, tohum] = rasgele(tohum);
                if r < Pm
                    cocuk(i, j) = 1 - cocuk(i, j);
                end
            end
        end

        % Elitizm
        f_cocuk = f(cocuk * agirlik');
        [~, i_en_kotu] = max(f_cocuk);
        cocuk(i_en_kotu, :) = en_iyi_birey;

        pop = cocuk;
    end

    x_en_iyi = x(i_en_iyi);
    f_en_iyi = f_min;
end
