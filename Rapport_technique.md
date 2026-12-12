# Rapport technique — processeur élémentaire 8 bits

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
