function [J, t, W, U] = pid_degerlendir(K, P)
% PID_DEGERLENDIR  Her bireyin (PID kazanc uclusunun) maliyetini hesaplar.
%
%   [J, t, W, U] = pid_degerlendir(K, P)
%
%   K : n x 3 [Kp Ki Kd]  veya  n x 4 [Kp Ki Kd N]
%   J : ITAE = integral( t * |e(t)| ) dt     (kucuk = iyi)
%
%   P.simulink = true  ise her birey icin Simulink modeli (P.model) bir kez
%                      calistirilir; kazanclar modele SimulationInput ile verilir.
%   P.simulink = false ise ayni sistem pid_kod_sim.m ile kodla simule edilir.

    if ~P.simulink
        [J, t, W, U] = pid_kod_sim(K, P);
        return;
    end

    n = size(K, 1);
    J = zeros(n, 1);
    W = [];  U = [];  t = [];
    for k = 1:n
        if size(K, 2) >= 4, Nk = K(k,4); else, Nk = P.Nf; end
        in = Simulink.SimulationInput(P.model);
        in = in.setVariable('Kp',   K(k,1), 'Workspace', P.model);
        in = in.setVariable('Ki',   K(k,2), 'Workspace', P.model);
        in = in.setVariable('Kd',   K(k,3), 'Workspace', P.model);
        in = in.setVariable('Nf',   Nk,     'Workspace', P.model);
        in = in.setVariable('Vmax', P.Vmax, 'Workspace', P.model);
        out = sim(in);

        itae = out.get('itae');
        J(k) = itae(end);                 % integralin son degeri = ITAE
        if nargout > 1
            hiz = out.get('hiz');
            ger = out.get('gerilim');
            if isempty(t), t = out.get('tout'); t = t(:); end
            W(:, k) = hiz(:);
            U(:, k) = ger(:);
        end
    end
end
