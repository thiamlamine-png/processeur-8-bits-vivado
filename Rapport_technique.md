# Rapport technique — TP VHDL et Vivado
## Exercices 1 à 5

---

## Introduction

Ce travail porte sur la description de circuits numériques en VHDL et leur vérification par simulation. Il comprend cinq parties : les multiplexeurs, les additionneurs, les compteurs, les mémoires RAM et un processeur élémentaire de 8 bits.

Les circuits sont organisés en entités VHDL séparées. Des bancs de test (*testbenches*) appliquent des valeurs aux entrées et vérifient les sorties attendues. Les scripts Tcl permettent de lancer les simulations sous Vivado.

## Exercice 1 — Multiplexeurs 4 vers 1 et 8 vers 1

### 1. Principe

Un multiplexeur transmet vers sa sortie une seule de ses entrées. Le choix est déterminé par les bits de sélection.

| Sel1 | Sel0 | Sortie |
|---:|---:|---|
| 0 | 0 | E0 |
| 0 | 1 | E1 |
| 1 | 0 | E2 |
| 1 | 1 | E3 |

L'expression logique du multiplexeur 4 vers 1 est :

S = (NOT Sel1 AND NOT Sel0 AND E0)
OR (NOT Sel1 AND Sel0 AND E1)
OR (Sel1 AND NOT Sel0 AND E2)
OR (Sel1 AND Sel0 AND E3)

### 2. Réalisation VHDL

Le fichier `mux4x1.vhd` décrit le multiplexeur avec une affectation sélectionnée. Le fichier `mux8x1.vhd` reprend le même principe avec trois bits de sélection et huit entrées.

Pour le multiplexeur 8 vers 1, les sélections `000` à `111` correspondent respectivement aux entrées E0 à E7.

### 3. Vérification

Le banc de test `tb_mux.vhd` vérifie :
- les 16 combinaisons possibles du vecteur de données du MUX 4:1 et les quatre sélections, soit 64 cas ;
- les 256 combinaisons du vecteur de données du MUX 8:1 et les huit sélections, soit 2 048 cas.

La sortie est comparée à l'entrée sélectionnée pour chaque cas. Le testbench écrit un message `PASS` si toutes les vérifications passent et arrête la simulation en cas d'erreur.

## Exercice 2 — Additionneur complet et additionneur 4 bits

### 1. Additionneur complet

L'additionneur complet additionne A, B et la retenue d'entrée Cin. Il fournit la somme S et la retenue de sortie Cout.

| A | B | Cin | S | Cout |
|---:|---:|---:|---:|---:|
| 0 | 0 | 0 | 0 | 0 |
| 0 | 0 | 1 | 1 | 0 |
| 0 | 1 | 0 | 1 | 0 |
| 0 | 1 | 1 | 0 | 1 |
| 1 | 0 | 0 | 1 | 0 |
| 1 | 0 | 1 | 0 | 1 |
| 1 | 1 | 0 | 0 | 1 |
| 1 | 1 | 1 | 1 | 1 |

Les expressions booléennes sont :

S = A XOR B XOR Cin

Cout = (A AND B) OR (Cin AND (A XOR B))

### 2. Additionneur à propagation de retenue

L'additionneur 4 bits est constitué de quatre additionneurs complets. La retenue de sortie d'un étage devient la retenue d'entrée de l'étage suivant. La retenue se propage donc du bit de poids faible vers le bit de poids fort.

### 3. Vérification

Le testbench contrôle les huit combinaisons de l'additionneur complet. Pour l'additionneur 4 bits, il parcourt les 16 valeurs de A, les 16 valeurs de B et les deux valeurs de Cin, soit 512 combinaisons. Des cas comme `0111 + 0001` et `1111 + 0001` illustrent la propagation de retenue.

## Exercice 3 — Compteurs modulo 16 et modulo 10

### 1. Compteur modulo 16

Le compteur utilise quatre bits. Il possède donc \(2^4 = 16\) états. Sa séquence est :

`0000, 0001, 0010, ..., 1110, 1111`, puis retour à `0000`.

Le compteur évolue sur le front montant de l'horloge. La remise à zéro est synchrone et active à 1 : le compteur revient à zéro au prochain front montant lorsque `reset = 1`.

### 2. Compteur modulo 10

Le compteur modulo 10 parcourt les valeurs décimales de 0 à 9. Après 9, il revient à 0.

### 3. Vérification

Le banc de test utilise une horloge de période 10 ns. Il vérifie les deux compteurs pendant au moins 20 périodes, contrôle le retour à zéro du modulo 10, puis vérifie la remise à zéro synchrone et la reprise du comptage.

## Exercice 4 — Mémoire RAM 16 mots de 8 bits

### 1. Capacité

Une adresse de quatre bits permet de sélectionner \(2^4 = 16\) emplacements.

La capacité de la RAM est :

\[
16 \times 8 = 128\ \text{bits} = 16\ \text{octets}
\]

### 2. Fonctionnement

Lorsque `WE = 1`, la donnée `DATA_IN` est écrite à l'adresse indiquée au front montant de l'horloge. Lorsque `WE = 0`, aucune écriture n'est effectuée et la donnée stockée est conservée. Dans cette réalisation, la lecture est asynchrone : la sortie suit l'adresse sélectionnée.

### 3. Extension 32 mots de 16 bits

Pour sélectionner 32 mots, il faut cinq bits d'adresse car \(2^5 = 32\). Chaque mot contient 16 bits. La capacité devient :

\[
32 \times 16 = 512\ \text{bits} = 64\ \text{octets}
\]

Les changements principaux sont donc une adresse de 5 bits, des données d'entrée et de sortie de 16 bits et un tableau de 32 mots.

### 4. Vérification

Le testbench écrit puis relit plusieurs adresses de la RAM 16×8, notamment les adresses 3 et 7 demandées. Il vérifie aussi que la mémoire conserve ses données lorsque `WE = 0`. L'extension 32×16 est testée à plusieurs adresses, dont l'adresse maximale 31.

## Exercice 5 — Processeur élémentaire 8 bits

### 1. Architecture

Le processeur manipule des données de 8 bits. Le compteur ordinal PC est sur 4 bits. La mémoire de programme contient 16 instructions de 7 bits. Le registre d'instruction IR est sur 7 bits et la mémoire de données contient 16 mots de 8 bits.

| Bloc | Rôle |
|---|---|
| PC | Contient l'adresse de l'instruction à lire. |
| ROM | Contient les instructions du programme. |
| IR | Mémorise l'instruction en cours. |
| Unité de commande | Organise les phases Fetch, Decode et Execute. |
| UAL | Réalise les opérations arithmétiques et logiques. |
| ACC | Conserve la donnée ou le résultat courant. |
| RAM | Stocke les données manipulées par le programme. |

Les instructions sont codées sur 7 bits : les trois bits de poids fort forment l'opcode et les quatre bits restants représentent une adresse ou un opérande.

### 2. Jeu d'instructions

| Opcode | Instruction | Fonction |
|---|---|---|
| 000 | LOAD adresse | ACC reçoit RAM[adresse]. |
| 001 | ADD adresse | ACC reçoit ACC + RAM[adresse]. |
| 010 | SUB adresse | ACC reçoit ACC − RAM[adresse]. |
| 011 | AND adresse | ACC reçoit ACC AND RAM[adresse]. |
| 100 | OR adresse | ACC reçoit ACC OR RAM[adresse]. |
| 101 | STORE adresse | RAM[adresse] reçoit ACC. |
| 110 | JMP adresse | Le PC reçoit l'adresse indiquée. |
| 111 | HALT | Arrête l'exécution. |

### 3. Phases de fonctionnement

- **Fetch :** l'instruction située à l'adresse du PC est copiée dans le registre IR. Le PC est ensuite incrémenté.
- **Decode :** l'unité de commande interprète l'opcode et l'adresse de l'instruction.
- **Execute :** le processeur effectue l'opération demandée : calcul, lecture, écriture, saut ou arrêt.

L'automate contient également un état `STOPPED` qui maintient le processeur à l'arrêt après l'instruction HALT.

### 4. Programme demandé

Les valeurs initiales de la RAM sont :

| Adresse | Valeur décimale | Valeur hexadécimale |
|---:|---:|---:|
| 3 | 10 | 0A |
| 4 | 5 | 05 |
| 5 | 2 | 02 |
| 6 | 7 | 07 |
| 7 | 3 | 03 |

Le programme ROM est :

| Adresse ROM | Instruction | Résultat attendu |
|---:|---|---|
| 0 | LOAD 3 | ACC = 10 (0A) |
| 1 | ADD 4 | ACC = 15 (0F) |
| 2 | SUB 5 | ACC = 13 (0D) |
| 3 | AND 6 | ACC = 5 (05) |
| 4 | OR 7 | ACC = 7 (07) |
| 5 | STORE 8 | RAM[8] = 7 (07) |
| 6 | HALT | Arrêt, ACC = 7 |

Le calcul donne successivement :
- `LOAD 3` : ACC = 10 ;
- `ADD 4` : ACC = 10 + 5 = 15 ;
- `SUB 5` : ACC = 15 − 2 = 13 ;
- `AND 6` : `00001101 AND 00000111 = 00000101`, soit 5 ;
- `OR 7` : `00000101 OR 00000011 = 00000111`, soit 7 ;
- `STORE 8` : la valeur 7 est écrite à l'adresse RAM[8].

Le résultat final demandé est donc **RAM[8] = 7**.

### 5. Vérification de l'instruction JMP

Un second programme de test est utilisé uniquement pour vérifier le saut :
- adresse 0 : `JMP 2` ;
- adresse 1 : `HALT` (cette instruction doit être ignorée) ;
- adresse 2 : `LOAD 3` ;
- adresse 3 : `HALT`.

Le test vérifie que le PC saute bien à l'adresse 2, que l'instruction située à l'adresse 1 n'est pas exécutée, que l'accumulateur reçoit 10 et que le processeur atteint ensuite HALT.

### 6. Architecture Harvard ou Von Neumann

Dans une architecture Von Neumann, les instructions et les données partagent la même mémoire. Dans une architecture Harvard, elles sont stockées dans des mémoires séparées. Le processeur réalisé se rapproche d'une architecture Harvard, car il utilise une ROM pour les instructions et une RAM distincte pour les données.

### 7. Améliorations possibles

Une amélioration possible serait d'ajouter des registres généraux afin de conserver plusieurs valeurs sans accéder à chaque fois à la RAM. On pourrait également ajouter des indicateurs d'état et des sauts conditionnels.

## Lancement des simulations dans Vivado

Depuis le dossier racine du projet, ouvrir un terminal dans l'environnement où Vivado est installé et exécuter :

```tcl
vivado -mode batch -source ./exercices_1_5/run_exercices_1_5.tcl
vivado -mode batch -source ./exercices_1_5/exercice5_processeur/run_vivado_sim.tcl
```

Le premier script lance les bancs de test des exercices 1 à 4. Le second lance le test du processeur et le programme complémentaire de vérification de l'instruction JMP. Les scripts exécutent les simulations et vérifient les fichiers de résultats.

## Conclusion

Le projet couvre les cinq thèmes du TP : multiplexage, addition, comptage, mémorisation et traitement élémentaire par processeur. Les bancs de test contrôlent les combinaisons prévues pour les circuits combinatoires et séquentiels. Un programme complémentaire permet également de vérifier l'instruction JMP. La dernière étape avant remise est l'exécution des simulations sous Vivado et la mise à jour des captures d'écran avec les chronogrammes de cette version.
