# TP VHDL / Vivado — exercices 1 à 5

Le dossier rassemble les quatre exercices de circuits et mémoires ainsi que le processeur 8 bits de l’exercice 5. Chaque exercice dispose d’un code VHDL et d’un banc de test auto-vérifiant; les simulations ont été validées sous Vivado 2022.2 / XSim.

## Rapport à remettre

- Rapport_technique.pdf : rapport complet avec explications, résultats et cinq captures de chronogrammes.
- Rapport_technique.md : version texte correspondante.

## Relancer les simulations

Depuis la racine du dossier, dans Vivado 2022.2 :

    vivado -mode batch -source .\exercices_1_4\run_exercices_1_4.tcl
    vivado -mode batch -source .\run_vivado_sim.tcl

Le premier script compile et vérifie les exercices 1 à 4. Il écrit le résumé dans exercices_1_4/validation_exercices_1_4.txt et les résultats individuels dans exercices_1_4/results/. Le second ouvre ou crée le projet du processeur, lance XSim et consigne ses résultats dans validation_transcript.txt.

## Organisation

- exercices_1_4/exercice1_mux/ : multiplexeurs 4:1 et 8:1, banc de test.
- exercices_1_4/exercice2_adders/ : additionneur complet et additionneur 4 bits à retenue propagée.
- exercices_1_4/exercice3_counters/ : compteurs modulo 16 et modulo 10.
- exercices_1_4/exercice4_ram/ : RAM 16×8 et extension 32×16.
- exercices_1_4/screenshots/ et exercices_1_4/waves/ : captures Vivado et banques d’ondes.
- exercices_1_4/vivado_project/tp_exercices_1_4.xpr : projet Vivado des exercices 1 à 4.
- vivado_project/ : RTL, banc d’essai et projet du processeur 8 bits.
- chronogramme_vivado.jpg : capture Vivado de l’exécution du processeur.

Le processeur termine le programme de test avec ACC = 0x07, RAM[8] = 0x07, PC = 7 et HALT actif. Le sujet exige une simulation comportementale et ne demande pas de bitstream ni de brochage.
