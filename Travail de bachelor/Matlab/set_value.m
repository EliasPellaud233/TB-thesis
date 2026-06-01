unction set_value(block_name, value)
% Envoie une consigne à un bloc du modèle Simulink
    tg = slrt.Target;
    tg.setparam(block_name, 'Value', value);
end