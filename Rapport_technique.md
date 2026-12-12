# Rapport technique — TP VHDL et Vivado (exercices 1 à 5)

## Résumé des validations

| Exercice | Réalisation et contrôles | Résultat |
|---|---|---|
| 1 | Multiplexeur 4:1, extension 8:1; 64 combinaisons du 4:1 et huit sélections du 8:1 | Validé |
| 2 | Additionneur complet exhaustif et additionneur ripple 4 bits sur cinq couples | Validé |
| 3 | Compteurs modulo 16 et 10, reset synchrone, horloge 10 ns et 21 périodes contrôlées | Validé |
| 4 | RAM 16×8, maintien lorsque WE=0 et extension 32×16 testée à l’adresse 31 | Validé |
| 5 | Processeur 8 bits : LOAD, ADD, SUB, AND, OR, STORE et HALT | Validé |

## Exercice 1 — Multiplexeur 4:1 et extension 8:1

Le multiplexeur 4:1 transmet à la sortie Y l’entrée Ei sélectionnée par les bits S1S0.

| S1S0 | Sortie |
|---|---|
| 00 | Y = E0 |
| 01 | Y = E1 |
| 10 | Y = E2 |
| 11 | Y = E3 |

Expression booléenne : **Y = S1' S0' E0 + S1' S0 E1 + S1 S0' E2 + S1 S0 E3**.

Le VHDL utilise une affectation sélectionnée. Le banc parcourt les 16 mots de données possibles et les quatre codes de sélection, soit 64 cas. L’extension 8:1 utilise trois bits de sélection et vérifie les huit entrées possibles. Les deux tests réussissent.

![Chronogramme Vivado du multiplexeur 4:1 et de l’extension 8:1](exercices_1_5/screenshots/ex1_mux.jpg)

## Exercice 2 — Additionneurs

Table de vérité de l’additionneur complet :

| A | B | Cin | S | Cout |
|---|---|---|---|---|
| 0 | 0 | 0 | 0 | 0 |
| 0 | 0 | 1 | 1 | 0 |
| 0 | 1 | 0 | 1 | 0 |
| 0 | 1 | 1 | 0 | 1 |
| 1 | 0 | 0 | 1 | 0 |
| 1 | 0 | 1 | 0 | 1 |
| 1 | 1 | 0 | 0 | 1 |
| 1 | 1 | 1 | 1 | 1 |

Équations : **S = A XOR B XOR Cin** et **Cout = (A AND B) OR (Cin AND (A XOR B))**.

L’additionneur 4 bits est constitué de quatre additionneurs complets en cascade. La retenue de chaque rang alimente le rang suivant. Les cinq couples testés sont 7+1, 15+1, 10+5, 15+15 et 6+9+Cin(1); ils couvrent la propagation sur plusieurs bits et la retenue finale. Les huit cas de l’additionneur complet et les cinq cas du circuit 4 bits sont validés.

![Chronogramme Vivado des additionneurs](exercices_1_5/screenshots/ex2_adders.jpg)

## Exercice 3 — Compteurs

Le compteur modulo 16 est un compteur binaire de 4 bits incrémenté sur front montant. Il possède 2^4 = 16 états et parcourt la séquence complète **0000 → 0001 → ... → 1111 → 0000**. Son reset actif à 1 est synchrone. La variante modulo 10 revient à zéro après la valeur 9. L’horloge du banc a une période de 10 ns; le banc vérifie 21 périodes de comptage, le retour modulo 10, le reset et la reprise du comptage.

![Chronogramme Vivado des compteurs modulo 16 et modulo 10](exercices_1_5/screenshots/ex3_counters.jpg)

## Exercice 4 — RAM

Une RAM 16×8 contient 16 cases de 8 bits chacune : 128 bits, soit 16 octets. Quatre bits d’adresse sélectionnent une case. Lorsque WE=1, l’écriture a lieu sur un front montant; lorsque WE=0, la mémoire conserve son contenu. La lecture suit l’adresse sélectionnée.

Le banc écrit et relit les adresses 3, 7, 2 et 15, puis contrôle le maintien des données lorsque WE=0. L’extension 32×16 emploie cinq bits d’adresse et des données de 16 bits; sa capacité est de 512 bits, soit 64 octets. La valeur 0xBEEF est écrite et relue à l’adresse 31. Toutes les vérifications réussissent.

![Chronogramme Vivado des mémoires RAM 16×8 et 32×16](exercices_1_5/screenshots/ex4_ram.jpg)

## Exercice 5 — Processeur élémentaire 8 bits

## 1. Spécification réalisée

Le processeur manipule des données de 8 bits. Son compteur ordinal adresse 16 instructions; chaque instruction comporte un opcode de 3 bits et un champ adresse/opérande de 4 bits. Le registre d’instruction mémorise les 7 bits. Une ROM de programme séparée de la RAM de données alimente le chemin de commande et le chemin de données.

| Bloc | Rôle dans cette réalisation |
|---|---|
| PC (4 bits) | Donne l’adresse de la prochaine instruction. Il s’incrémente pendant Fetch ou reçoit l’adresse cible d’un saut. |
| ROM (16 × 7 bits) | Fournit l’instruction sélectionnée par le PC. |
| IR (7 bits) | Garde l’instruction courante pendant Decode et Execute. |
| Unité de commande | Séquence Fetch, Decode et Execute, puis active les chargements et écritures appropriés. |
| UAL (8 bits) | Calcule ADD, SUB, AND et OR. Le chemin LOAD transmet l’octet lu en RAM. |
| ACC (8 bits) | Conserve l’opérande courant et le résultat des opérations. |
| RAM (16 × 8 bits) | Stocke les données; une lecture combinatoire fournit l’octet à l’UAL et une écriture est synchronisée sur l’horloge. |

```mermaid
flowchart LR
    PC[PC 4 bits] -->|adresse instruction| ROM[ROM 16 x 7]
    ROM -->|instruction| IR[IR 7 bits]
    IR --> UC[Unité de commande\nFetch / Decode / Execute]
    IR -->|adresse donnée| RAM[RAM 16 x 8]
    IR -->|opcode| ALU[UAL 8 bits\nADD SUB AND OR]
    RAM -->|donnée B| ALU
    ACC[ACC 8 bits] -->|donnée A| ALU
    ALU -->|résultat| ACC
    RAM -->|LOAD| ACC
    ACC -->|STORE| RAM
    UC -->|incrément / saut| PC
    UC -->|chargements / écriture| IR
    UC -->|chargement| ACC
    UC -->|écriture| RAM
```

## 2. Jeu d’instructions

| Opcode | Mnémonique | Effet |
|---|---|---|
| `000` | `LOAD adresse` | `ACC ← RAM[adresse]` |
| `001` | `ADD adresse` | `ACC ← ACC + RAM[adresse]` |
| `010` | `SUB adresse` | `ACC ← ACC − RAM[adresse]` |
| `011` | `AND adresse` | `ACC ← ACC AND RAM[adresse]` |
| `100` | `OR adresse` | `ACC ← ACC OR RAM[adresse]` |
| `101` | `STORE adresse` | `RAM[adresse] ← ACC` |
| `110` | `JMP adresse` | `PC ← adresse` |
| `111` | `HALT` | Arrête le séquenceur dans l’état Halted. |

Les opérations arithmétiques sont non signées et gardent les 8 bits de poids faible; la soustraction est donc modulo 256. Les adresses ROM et RAM couvrent 0 à 15.

## 3. Séquence de commande

Chaque instruction passe par trois fronts montants successifs :

1. **Fetch** : l’IR reçoit `ROM[PC]` et le PC s’incrémente.
2. **Decode** : l’opcode et le champ de 4 bits de l’IR sont interprétés.
3. **Execute** : l’UC active l’écriture de l’accumulateur, de la RAM ou du PC selon l’opcode.

Après Execute, le séquenceur revient à Fetch. Pour `HALT`, il reste dans l’état `Halted` et `halted` reste à 1. Un saut charge le PC pendant Execute; l’instruction suivante est lue à l’adresse de saut au Fetch suivant.

## 4. Programme et trace attendue

Valeurs de départ de la RAM : `RAM[3]=10`, `RAM[4]=5`, `RAM[5]=2`, `RAM[6]=7`, `RAM[7]=3`; toutes les autres cases valent zéro. La ROM contient :

| PC | Instruction | Résultat après Execute |
|---:|---|---|
| 0 | `LOAD 3` | `ACC = 10 = 0x0A` |
| 1 | `ADD 4` | `ACC = 10 + 5 = 15 = 0x0F` |
| 2 | `SUB 5` | `ACC = 15 − 2 = 13 = 0x0D` |
| 3 | `AND 6` | `ACC = 0x0D AND 0x07 = 0x05` |
| 4 | `OR 7` | `ACC = 0x05 OR 0x03 = 0x07` |
| 5 | `STORE 8` | `RAM[8] = 0x07`; `ACC` reste `0x07` |
| 6 | `HALT` | `halted = 1`; `PC = 7` |

Le banc d’essai vérifie le code d’instruction, le résultat combinatoire de l’UAL pendant l’état Execute, puis la valeur de l’accumulateur après le front d’exécution. Il contrôle aussi l’écriture de `RAM[8]` et l’état final Halted. En cas d’échec il écrit `ECHEC` et termine immédiatement; en cas de succès il écrit les marqueurs `PASS` et `SUCCES`. Le résultat exigé est `RAM[8] = 7`.

## 5. PC et unité de commande

Le PC repère la prochaine instruction. Son incrément pendant Fetch fait avancer le programme; une instruction `JMP` remplace cette adresse par sa cible pendant Execute. L’IR isole l’instruction courante de la ROM, même pendant que le PC s’est déjà avancé.

L’UC est un automate synchrone à quatre états internes. Les trois états demandés sont Fetch, Decode et Execute; le quatrième, Halted, mémorise l’arrêt. L’UC pilote les enables du PC, de l’IR, de l’ACC et de la RAM selon l’état et l’opcode.

## 6. Harvard et Von Neumann

Dans une architecture **Von Neumann**, instructions et données partagent une mémoire et un bus communs. Dans une architecture **Harvard**, elles résident dans des mémoires et chemins distincts. Le projet suit l’organisation Harvard : une ROM dédiée au programme et une RAM dédiée aux données.

## 7. Améliorations possibles

- Ajouter des registres généraux pour réduire les accès à la RAM.
- Ajouter des indicateurs d’état (zéro, retenue, signe) et des sauts conditionnels.
- Ajouter une instruction de comparaison, des décalages ou un chargement immédiat.
- Étendre le PC et les mémoires pour accueillir plus de 16 mots.
- Ajouter une entrée de validation de mémoire si une RAM synchrone avec latence est souhaitée.

## 8. Choix VHDL et validation Vivado

Les sources utilisent `ieee.std_logic_1164`, `ieee.numeric_std`, des `entity` explicites et des processus synchrones à `rising_edge(clk)`. Le projet sélectionne VHDL 2008 pour `process(all)` et le banc de test utilise les appels `std.env.finish` et `std.env.stop`. Le reset est synchrone et actif à 1. L’horloge du banc d’essai a une période de 10 ns.

Le projet Vivado est créé ou ouvert par `run_vivado_sim.tcl`; il n’impose pas de contraintes de broches, car le sujet demande une validation comportementale et ne spécifie pas de carte cible. La simulation a été exécutée avec Vivado 2022.2 et XSim. Les neuf unités RTL et le banc de test VHDL 2008 ont été compilés, puis le snapshot `tb_cpu8_behav` a été élaboré.

Le banc a validé `LOAD 3`, `ADD 4`, `SUB 5`, `AND 6`, `OR 7`, `STORE 8` et `HALT`. Il a vérifié l’UAL pendant Execute, les valeurs successives de l’accumulateur (`0x0A`, `0x0F`, `0x0D`, `0x05`, `0x07`), ainsi que `RAM[8] = 0x07`. L’état final observé est `HALT`, `PC = 7`, `ACC = 0x07` et `RAM[8] = 0x07`; le banc s’arrête à 226 ns. Le résumé des marqueurs XSim est conservé dans `validation_transcript.txt`.

## 9. Supports de cours utilisés

- `VHDL_uam.pdf` : structure d’une description VHDL et architectures, pages 8–26; instructions/processus/signaux, pages 27–45; opérateurs et additionneur structurel, pages 46–63; banc d’essai, pages 65–76; exemples de projet Vivado et simulation, pages 101–116.
- `Archtitecture_Arm_cortex0_U (1).pdf` : étapes Fetch/Decode/Execute et pipeline, pages 4–5 et 12; instructions arithmétiques/logiques et contrôle de flot, pages 16–25.
- `architecture_systèmes_puce_2026_UAM (1).pdf` : blocs CPU, PC, IR, commande, accumulateur et UAL, pages 39–50; séparation mémoire programme/données et exercices mémoire, pages 54–56.
- `TP_vivado_xilinx.pdf` : spécification de l’exercice 5, pages 3–5.

## 10. Chronogramme de simulation

La capture Vivado ci-dessous couvre l’exécution complète du programme de test. Elle présente l’évolution du PC, de l’IR, de l’accumulateur, de la sortie de l’UAL et du signal HALT jusqu’à l’arrêt à 226 ns.

![Chronogramme de simulation Vivado](exercices_1_5/exercice5_processeur/screenshots/chronogramme_vivado.jpg)
