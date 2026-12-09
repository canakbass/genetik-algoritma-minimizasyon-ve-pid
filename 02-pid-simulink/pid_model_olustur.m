function pid_model_olustur(P)
% PID_MODEL_OLUSTUR  DC motor hiz kontrolu Simulink modelini bloklariyla kurar
% ve P.model adiyla (.slx) kaydeder.
%
%   Referans(1 rad/s) --> (+)--e--> PID --> Gerilim sinirlamasi --> DC Motor --+--> hiz
%                          (-)                                                 |
%                           ^--------------------------------------------------+
%   ITAE zinciri:  Saat --> [x] <-- |e|   -->  Integrator  -->  itae
%
% Tum katsayilar modelin kendi calisma alaninda (Model Workspace) tanimlidir;
% ga_pid.m bunlari her simulasyonda SimulationInput ile degistirir.

    mdl = P.model;
    if bdIsLoaded(mdl), close_system(mdl, 0); end
    if exist([mdl '.slx'], 'file'), delete([mdl '.slx']); end

    new_system(mdl);
    b = @(ad) [mdl '/' ad];

    % --- ana dongu ---
    add_block('simulink/Sources/Step', b('Referans'), ...
        'Time', '0', 'Before', '0', 'After', '1', 'Position', [30 95 60 125]);
    add_block('simulink/Math Operations/Sum', b('Hata'), ...
        'Inputs', '|+-', 'IconShape', 'round', 'ShowName', 'off', 'Position', [110 100 130 120]);
    add_block('simulink/Continuous/PID Controller', b('PID'), ...
        'P', 'Kp', 'I', 'Ki', 'D', 'Kd', 'N', 'Nf', 'Position', [180 90 250 130]);
    add_block('simulink/Discontinuities/Saturation', b('Gerilim sinirlamasi'), ...
        'UpperLimit', 'Vmax', 'LowerLimit', '-Vmax', 'Position', [300 95 340 125]);
    add_block('simulink/Continuous/Transfer Fcn', b('DC Motor'), ...
        'Numerator', 'Km', ...
        'Denominator', '[Jm*Lm, Jm*Rm + bm*Lm, bm*Rm + Km^2]', ...
        'Position', [390 85 520 135]);
    add_block('simulink/Sinks/To Workspace', b('hiz_kayit'), ...
        'VariableName', 'hiz', 'SaveFormat', 'Array', 'MaxDataPoints', 'inf', ...
        'Position', [600 100 660 120]);
    add_block('simulink/Sinks/To Workspace', b('gerilim_kayit'), ...
        'VariableName', 'gerilim', 'SaveFormat', 'Array', 'MaxDataPoints', 'inf', ...
        'Position', [380 170 440 190]);
    add_block('simulink/Sinks/Scope', b('Hiz grafigi'), 'Position', [600 30 630 60]);

    % --- ITAE = integral( t * |e| ) ---
    add_block('simulink/Math Operations/Abs', b('Mutlak'), 'Position', [180 230 210 260]);
    add_block('simulink/Sources/Clock', b('Saat'), 'Position', [180 290 200 310]);
    add_block('simulink/Math Operations/Product', b('Carpim'), 'Position', [260 245 290 295]);
    add_block('simulink/Continuous/Integrator', b('Integral'), ...
        'InitialCondition', '0', 'Position', [330 255 360 285]);
    add_block('simulink/Sinks/To Workspace', b('itae_kayit'), ...
        'VariableName', 'itae', 'SaveFormat', 'Array', 'MaxDataPoints', 'inf', ...
        'Position', [410 260 470 280]);

    % --- baglantilar ---
    hat = @(a, c) add_line(mdl, a, c, 'autorouting', 'on');
    hat('Referans/1', 'Hata/1');
    hat('Hata/1', 'PID/1');
    hat('PID/1', 'Gerilim sinirlamasi/1');
    hat('Gerilim sinirlamasi/1', 'DC Motor/1');
    hat('Gerilim sinirlamasi/1', 'gerilim_kayit/1');
    hat('DC Motor/1', 'hiz_kayit/1');
    hat('DC Motor/1', 'Hiz grafigi/1');
    hat('DC Motor/1', 'Hata/2');
    hat('Hata/1', 'Mutlak/1');
    hat('Saat/1', 'Carpim/1');
    hat('Mutlak/1', 'Carpim/2');
    hat('Carpim/1', 'Integral/1');
    hat('Integral/1', 'itae_kayit/1');

    % --- model calisma alani: varsayilan degerler ---
    ws = get_param(mdl, 'ModelWorkspace');
    ws.assignin('Jm', P.Jm);  ws.assignin('bm', P.bm);  ws.assignin('Km', P.Km);
    ws.assignin('Rm', P.Rm);  ws.assignin('Lm', P.Lm);
    ws.assignin('Vmax', P.Vmax);  ws.assignin('Nf', P.Nf);
    ws.assignin('Kp', 100);  ws.assignin('Ki', 200);  ws.assignin('Kd', 10);

    % --- cozucu: sabit adimli 4. derece Runge-Kutta ---
    set_param(mdl, 'Solver', 'ode4', 'FixedStep', num2str(P.dt), ...
        'StopTime', num2str(P.T), 'SaveTime', 'on', 'ReturnWorkspaceOutputs', 'on');

    save_system(mdl, [mdl '.slx']);
    fprintf('Simulink modeli olusturuldu: %s.slx\n', mdl);
end
