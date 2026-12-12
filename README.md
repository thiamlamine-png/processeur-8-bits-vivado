# TP VHDL / Vivado — exercices 1 à 5

Le projet regroupe les cinq exercices demandés, avec leurs sources VHDL, bancs de test, résultats de simulation et captures Vivado. Les simulations ont été validées avec Vivado 2022.2 / XSim.

## Rapport à remettre

- `Rapport_technique.pdf` : rapport complet avec les cinq exercices et cinq captures Vivado.
- `Rapport_technique.md` : version texte du rapport.

## Organisation

- `exercices_1_5/exercice1_mux/` : multiplexeurs 4:1 et 8:1.
- `exercices_1_5/exercice2_adders/` : additionneur complet et additionneur 4 bits.
- `exercices_1_5/exercice3_counters/` : compteurs modulo 16 et modulo 10.
- `exercices_1_5/exercice4_ram/` : RAM 16×8 et extension 32×16.
- `exercices_1_5/exercice5_processeur/` : processeur 8 bits, projet Vivado, capture et résultats.
- `exercices_1_5/screenshots/` et `exercices_1_5/waves/` : captures et banques d’ondes des exercices 1 à 4.
- `exercices_1_5/vivado_project/tp_exercices_1_5.xpr` : projet Vivado des exercices 1 à 4.

## Relancer les simulations

Depuis la racine du dossier dans Vivado 2022.2 :

```powershell
vivado -mode batch -source .\exercices_1_5\run_exercices_1_5.tcl
vivado -mode batch -source .\exercices_1_5\exercice5_processeur\run_vivado_sim.tcl
```

Le premier script valide les exercices 1 à 4 et place les résultats dans `exercices_1_5/results/`. Le second valide le processeur et place le compte rendu dans `exercices_1_5/exercice5_processeur/results/`.

Le processeur termine le programme de test avec ACC = 0x07, RAM[8] = 0x07, PC = 7 et HALT actif. Le sujet demande une simulation comportementale et ne demande ni bitstream ni brochage.