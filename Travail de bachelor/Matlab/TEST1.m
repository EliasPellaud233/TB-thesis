%% Paramètres TEST1
Pn      = 5000;     % W
U_nom   = 230;      % V
f_nom   = 50;       % Hz
delta_f = 2;        % Hz (plage autorisée : 48-52 Hz)
I_max   = 25;       % A (limite courant)

P0_levels  = [-0.5 * Pn, -0.9 * Pn];   % Puissances initiales (réseau → batterie)
RoCoF_list = [2, 4, 10];                % Hz/s

time_TEST1 = 0;
state = "TEST1_INIT";

%% State Machine TEST1
for p = 1:length(P0_levels)
    for r = 1:length(RoCoF_list)

        P0    = P0_levels(p);
        RoCoF = RoCoF_list(r);
        subtest_name = sprintf("TEST1_P%.0f_RoCoF%.0f", abs(P0), RoCoF);

        fprintf('=== START %s ===\n', subtest_name);

        state = "INIT";
        time_TEST1 = 0;

        while true
            [U_grid, f_grid, P_grid, Q_grid, I_grid] = read_measurements();

            switch state

                case "INIT"
                    % Appliquer la puissance initiale P0
                    set_value('MyModel/P_ref', P0);
                    set_value('MyModel/Q_ref', 0);
                    time_TEST1 = time_TEST1 + 1;

                    % Attendre stabilisation 5 min
                    if (abs(P_grid - P0) < abs(P0) * 0.05) && (time_TEST1 > 300)
                        fprintf('P0 stable : %.1f W\n', P_grid);
                        state = "APPLY_ROCOF";
                        time_TEST1 = 0;
                    elseif time_TEST1 > 600
                        state = "FAULT";
                    end

                case "APPLY_ROCOF"
                    % Applique la rampe de fréquence via le simulateur réseau
                    % f(t) = f_nom + RoCoF * t  jusqu'à f_nom ± delta_f
                    f_target = f_nom + RoCoF * time_TEST1;

                    if f_target > f_nom + delta_f
                        f_target = f_nom + delta_f;
                    end

                    set_value('MyModel/f_ref', f_target);
                    time_TEST1 = time_TEST1 + 1;

                    % Vérif courant dans les limites
                    if I_grid > I_max
                        fprintf('ERREUR : courant dépasse I_max ! I = %.2f A\n', I_grid);
                        state = "FAULT";
                    end

                    % Vérif déconnexion (U chute ou f hors plage = trip)
                    if (U_grid < U_nom * 0.8) || ...
                       (f_grid < f_nom - delta_f) || (f_grid > f_nom + delta_f)
                        fprintf('ERREUR : déconnexion détectée !\n');
                        state = "FAULT";
                    end

                    % Fin de rampe atteinte
                    if f_target >= f_nom + delta_f
                        log_data(subtest_name);
                        fprintf('TEST OK : %s\n', subtest_name);
                        state = "DONE";
                    end

                case "DONE"
                    % Remettre fréquence nominale avant prochain sous-test
                    set_value('MyModel/f_ref', f_nom);
                    pause(30); % 30s de stabilisation
                    break;

                case "FAULT"
                    stop_test();
                    error("TEST1 FAILED : %s", subtest_name);
            end
        end
    end
end

fprintf('=== TEST1 COMPLET → passage TEST2 ===\n');
state = "TEST2";
