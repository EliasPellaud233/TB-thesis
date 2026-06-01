TEST0

% Définis les paramètres du TEST0
Pn = 5000;          % Puissance active nominale (W)
Qmax = 3750;        % Puissance réactive maximale (var)
U_nom = 230;        % Tension nominale (V AC)
f_nom = 50;         % Fréquence nominale (Hz)
time_TEST0 = 0;     % Compteur de temps
% State Machine pour le TEST0
state = "TEST0a";   % Initialise à TEST0a
while true
    switch state
        case "TEST0a" % Q = 0
            % Envoie la consigne : P = 5000 W, Q = 0
            set_P(Pn);
            set_Q(0);
            time_TEST0 = time_TEST0 + 1;
            % Vérifie les conditions
            if (abs(U_grid - U_nom) < 1) && (abs(f_grid - f_nom) < 0.1) && (time_TEST0 > 600) % 10 min
                % Log les données
                log_data("TEST0a");
                state = "TEST0b";
                time_TEST0 = 0;
            elseif time_TEST0 > 900 % Timeout (15 min)
                state = "FAULT";
            end
        case "TEST0b" % Q = +Qmax (sur-excité)
            % Envoie la consigne : P = 5000 W, Q = +3750 var
            set_P(Pn);
            set_Q(Qmax);
            time_TEST0 = time_TEST0 + 1;
            % Vérifie les conditions
            if (abs(U_grid - U_nom) < 1) && ...
                    (abs(f_grid - f_nom) < 0.1) && ...
                    (Q_grid >= Qmax * 0.9) && ... % Q atteint 90% de Qmax
                    (time_TEST0 > 600) % 10 min
                log_data("TEST0b");
                state = "TEST0c";
                time_TEST0 = 0;
            elseif time_TEST0 > 900 % Timeout
                state = "FAULT";
            end
        case "TEST0c" % Q = -Qmax (sous-excité)
            % Envoie la consigne : P = 5000 W, Q = -3750 var
            set_P(Pn);
            set_Q(-Qmax);
            time_TEST0 = time_TEST0 + 1;
            % Vérifie les conditions
            if (abs(U_grid - U_nom) < 1) && ...
                    (abs(f_grid - f_nom) < 0.1) && ...
                    (Q_grid <= -Qmax * 0.9) && ... % Q atteint 90% de -Qmax
                    (time_TEST0 > 600) % 10 min
                log_data("TEST0c");
                state = "TEST1"; % Passe au TEST1
                time_TEST0 = 0;
            elseif time_TEST0 > 900 % Timeout
                state = "FAULT";
            end
        case "FAULT"
            % Arrête tout et affiche l'erreur
            stop_test();
            error("TEST0 failed: Trip detected or timeout.");
    end
end
