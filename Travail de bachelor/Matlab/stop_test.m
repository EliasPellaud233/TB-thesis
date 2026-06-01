stop_test.m
function stop_test()
% Arrête le test proprement : met P et Q à 0
    tg = slrt.Target;
    tg.setparam('MyModel/P_ref', 'Value', 0);
    tg.setparam('MyModel/Q_ref', 'Value', 0);
    disp('Test arrêté : P=0, Q=0');
end