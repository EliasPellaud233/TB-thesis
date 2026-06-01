function [U_grid, f_grid, P_grid, Q_grid] = read_measurements()
% Lit les mesures depuis le Speedgoat
    tg = slrt.Target;
    U_grid = tg.getsignal('MyModel/U_grid');
    f_grid = tg.getsignal('MyModel/f_grid');
    P_grid = tg.getsignal('MyModel/P_grid');
    Q_grid = tg.getsignal('MyModel/Q_grid');
end