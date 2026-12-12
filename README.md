# Processeur élémentaire 8 bits

Projet VHDL du sujet « Conception et simulation d’un processeur élémentaire 8 bits ». Le dossier comprend les composants, leur assemblage, un banc d’essai auto-vérifiant, le projet Vivado et le rapport technique.

## Lancer la simulation

Ouvrir une invite Vivado 2022.2, se placer dans ce dossier, puis lancer :

```powershell
vivado -mode batch -source .\run_vivado_sim.tcl
```

Le script ouvre le projet `vivado_project/processeur_8bits.xpr`, compile les sources VHDL 2008, lance XSim et vérifie le fichier résultat produit par le banc. Il renvoie une erreur si une étape échoue ou si un marqueur de validation manque. Le transcript final est écrit dans `validation_transcript.txt`.

## Résultat validé

La simulation a été exécutée sur Vivado 2022.2 / XSim. Les vérifications réussissent pour `LOAD`, `ADD`, `SUB`, `AND`, `OR`, `STORE` et `HALT`. Le processeur termine avec `ACC = 0x07`, `RAM[8] = 0x07` et `PC = 7`; l’arrêt du banc survient à 226 ns. Les messages `PASS` et le résultat final figurent dans `validation_transcript.txt`.

## Contenu

- `vivado_project/rtl/` : package, PC, ROM, IR, RAM, UAL, accumulateur, unité de commande et processeur assemblé.
- `vivado_project/sim/tb_cpu8.vhd` : horloge, reset, vérifications des résultats UAL pendant Execute, états des registres après Execute et état final.
- `run_vivado_sim.tcl` : création ou ouverture du projet, lancement de la simulation et contrôle du résultat.
- `Rapport_technique.md` : architecture, codage, déroulement et résultats.
- `validation_transcript.txt` : résumé des contrôles exécutés par XSim.

Les sorties `pc_debug`, `ir_debug`, `acc_debug`, `alu_debug`, `ram8_debug`, `state_debug` et `halted` sont exposées sur le top pour faciliter l’observation des chronogrammes. `state_debug` vaut `00` pour Fetch, `01` pour Decode, `10` pour Execute et `11` pour Halted.

Le projet Vivado utilise la pièce `xc7z010clg400-1` (Zynq-7000, comme l’exemple Arty Z7 du cours). La simulation ne dépend pas des broches de la carte; aucun fichier de contraintes ni bitstream n’est nécessaire pour le sujet.