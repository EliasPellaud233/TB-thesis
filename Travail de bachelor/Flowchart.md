---
title: "Procédure de Test Automatisée - BESS Résidentiel"
config:
  theme: base
  themeVariables:
    primaryColor: '#ffdfd3'
    edgeLabelBackground: '#fff'
---

stateDiagram-v2
    direction LR

    %% ===== ÉTATS PRINCIPAUX =====
    [*] --> IDLE

    state IDLE {
        state "IDLE\n(État initial)" as idle {
            [*] --> idle_state
            idle_state : enable_power = 0\nprecharge_cmd = 0\nrun_cmd = 0
        }
        idle --> PRECHARGE : [START=1 && CONDITION=1]
    }

    state PRECHARGE {
        state "PRECHARGE\n(500ms)" as precharge {
            [*] --> precharge_state
            precharge_state : enable_power = 1\nprecharge_cmd = 1\nrun_cmd = 0
            precharge_state --> READY : [VDC_OK=1]
            precharge_state --> FAULT : Timeout 500ms
        }
    }

    state READY {
        state "READY\n(Prêt à démarrer)" as ready {
            [*] --> ready_state
            ready_state : enable_power = 1\nprecharge_cmd = 0\nrun_cmd = 0
            ready_state --> RUN : [ENABLE_CMD=1]
            ready_state --> IDLE : [STOP=1]
        }
    }

    state RUN {
        state "RUN\n(Exécution du test)" as run {
            [*] --> run_state
            run_state : enable_power = 1\nprecharge_cmd = 0\nrun_cmd = 1
            run_state --> CRITERES : Test en cours\n(enregistrement données)
            run_state --> IDLE : [STOP=1]
            run_state --> FAULT : [FAULT_LATCH=1]
            run_state --> NEXT : [test_fini=1 && current_test < 9]
        }
    }

    state NEXT {
        state "NEXT\n(Transition)" as next {
            [*] --> next_state
            next_state : current_test += 1
            next_state --> PRECHARGE : [current_test != 9]
            next_state --> IDLE : [current_test == 9]
        }
    }

    state FAULT {
        state "FAULT\n(Erreur)" as fault {
            [*] --> fault_state
            fault_state : enable_power = 0\nprecharge_cmd = 0\nrun_cmd = 0
            fault_state : "Cause : Déconnexion/Timeout/Tension instable"
            fault_state --> IDLE : Reset manuel requis
        }
    }

    %% ===== SÉLECTION DES TESTS =====
    IDLE --> Test0 : [current_test=0]\n(Test 0: Plage nominale)
    IDLE --> Test1 : [current_test=1]\n(Test 1: Courant max batterie)
    IDLE --> Test2 : [current_test=2]\n(Test 2: Courant max PV)
    IDLE --> Test3 : [current_test=3]\n(Test 3: Plage DC)
    IDLE --> Test4 : [current_test=4]\n(Test 4: UVRT (EN 50549-1))
    IDLE --> Test5 : [current_test=5]\n(Test 5: OVRT (EN 50549-1))
    IDLE --> Test6 : [current_test=6]\n(Test 6: Anti-ilotage (EN 62116))
    IDLE --> Test7 : [current_test=7]\n(Test 7: Black start)
    IDLE --> Test8 : [current_test=8]\n(Test 8: Îlotage plaque cuisson)
    IDLE --> Test9 : [current_test=9]\n(Test 9: Q(U)/cosphi(P))

    %% ===== TESTS DÉTAILLÉS =====
    state Test0 {
        state "Test 0: Plage nominale" as t0 {
            [*] --> t0_run
            t0_run : Vérifie U/f dans ±10%/±0.5Hz\nTHDu < 8%\nPas de déconnexion
        }
    }

    state Test4 {
        state "Test 4: UVRT (EN 50549-1)" as t4 {
            [*] --> t4_run
            t4_run : Simule creux 0.7Un pendant 150ms\nVérifie maintien du DuT
        }
    }

    state Test6 {
        state "Test 6: Anti-ilotage (EN 62116)" as t6 {
            [*] --> t6_run
            t6_run : Ouvre contacteur réseau brutalement\nVérifie déconnexion < 2s
        }
    }

    state Test8 {
        state "Test 8: Îlotage plaque cuisson" as t8 {
            [*] --> t8_run
            t8_run : Charge 3.0kW\nOuvre contacteur à t=0\nMesure U/f transitoire
        }
    }

    state Test9 {
        state "Test 9: Q(U)/cosphi(P)" as t9 {
            [*] --> t9_run
            t9_run : Balaye U/P pour vérifier courbes\nQ(U): U=0.84-1.10Un\ncosphi(P): P=0-5kW
        }
    }

    %% ===== TRANSITIONS DES TESTS =====
    RUN --> Test0 : [current_test=0]
    RUN --> Test1 : [current_test=1]
    RUN --> Test2 : [current_test=2]
    RUN --> Test3 : [current_test=3]
    RUN --> Test4 : [current_test=4]
    RUN --> Test5 : [current_test=5]
    RUN --> Test6 : [current_test=6]
    RUN --> Test7 : [current_test=7]
    RUN --> Test8 : [current_test=8]
    RUN --> Test9 : [current_test=9]

    %% ===== CRITÈRES DE RÉUSSITE =====
    state CRITERES {
        [*] --> criteres_state
        criteres_state : "Vérifications automatiques :\n✅ Pas de déconnexion\n✅ U/f dans tolérance\n✅ THDu < 8%\n✅ Temps de stabilisation < 1s"
        criteres_state --> NEXT : [tous OK]
        criteres_state --> FAULT : [échec]
    }
