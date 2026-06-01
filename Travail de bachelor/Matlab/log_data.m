function log_data(test_name)
% Enregistre les données mesurées dans un fichier CSV
    [U_grid, f_grid, P_grid, Q_grid] = read_measurements();

    % Calcul puissance apparente
    S = sqrt(P_grid^2 + Q_grid^2);

    % Timestamp
    timestamp = datetime('now', 'Format', 'yyyy-MM-dd_HH-mm-ss');

    % Nom du fichier
    filename = sprintf('LOG_%s_%s.csv', test_name, string(timestamp));

    % Créer la table
    T = table(timestamp, U_grid, f_grid, P_grid, Q_grid, S, ...
        'VariableNames', {'Timestamp','U_grid_V','f_grid_Hz','P_W','Q_var','S_VA'});

    % Sauvegarder
    writetable(T, filename);
    fprintf('Données sauvegardées : %s\n', filename);
end