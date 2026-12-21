# Le gagnant reste, head aca4cd9 (après master 78abf30), rendu n° 2

Simulateur Connect IQ, SDK 9.3.0. Patchs : wsh 6e9ecd73c7a9aa4e, wspsc cb6ccdbeb5de4a48, wsptc ebd56a6fb4012f37, wsptn 72bec7be6d8b9315, idx afe8ecf2f59fa7df (branche et master), owner c2c047ab6e3c26a4 (sha256 des fichiers patch).
Les dossiers `*-fr` utilisent une surcouche de chaînes françaises (simulateur uniquement).

## Compilation
- head 71/71 et master 78abf30 71/71 (`m78a-sdk930`), compilés en série ; avertissements identiques cible par cible.
- Taille .prg : instincte45mm 439 036 → 451 308 octets (+12 272) ; instincte40mm 438 876 → 451 148 ; instinct3solar45mm 439 052 → 451 308 ; instinct3amoled45mm 493 564 → 518 524 ; fenix7pro 483 532 → 508 476.

## Identités, mode désactivé, contre master
- id2 : fenix7pro EN 11/11, FR 11/11, fr965 11/11, instincte45mm 8/8, venusq2 4/4. Seules différences : l'horloge (1 s d'écart de capture) sur id-02 / id-10 (EN) et id-07 / id-10 (FR). id-08 identique : la 6e ligne est hors de l'écran à l'ouverture.
- id2x (idx, branche et master) : fenix7pro 4/4 et fr965 4/4 identiques au pixel.

## Menu Réglages à 6 lignes
- fenix7pro FR, fr965, fenix7s, venusq2 : set-01 à set-08 conformes (UP boucle sur « Le gagnant reste », icône podium, Non / 3 / Non / 4, retour sur la ligne, lettres A et B au match). set-09 : ▶ A 0, ▶ B 0, 1 C 0 ; D est sous la flèche (3 lignes visibles sur ces écrans).
- venusq2 : trois touchers sur la flèche atteignent la 6e ligne sans rien ouvrir ; + / − au toucher.

## ws-run2 (wsh, tout activé), FIT décodé
- Captures conformes (run2-01 à run2-10) ; activité enregistrée sans erreur.
- Champs de développeur présents : 0, 1, 4, 5 (séance) ; 2, 3, 6, 7, 8, 9 (tour). Aucun ne manque.
- Tours : 1) 0/0, fautes 1/0, équipes 1/2 ; 2) 0/0, 0/0, 1/2 ; 3) 2/0, 0/0, 1/2 ; 4) 2/0, 0/0, 1/2 ; 5) 0/2, 0/0, 1/3 ; 6) 0/2, 0/0, 1/3 ; 7) 0/0, 0/0, 2/3. Séance : scores 2/2, fautes 1/0. Voir ws-run2-fit-decode.txt.

## Lettres × pastilles × couleurs × dispositions (lx)
- Score en grand (wspsc) fenix7pro et fr965 : lettres présentes.
- Chrono en grand avec couleurs (wsptc) : lettres présentes sur fenix7pro, fr965 et venusq2, calées sur la ligne de base ; ABSENTES sur fenix7s.
- Chrono en grand sans couleurs (wsptn) : présentes sur fenix7pro, ABSENTES sur fenix7s.
- venusq2 : `w2-lx-ptc-vsq2` suit la traduction tactile de la demande (« key enter » après le maintien) et donne 3 exclusions au lieu de fautes ; `w2-lx-ptc-vsq2b` (maintien puis toucher du côté, comme #28) donne bien 2-1 fautes, exclusion et but.
- Écarts mesurés, fenix7pro sans couleurs (lx-03) : lettre A → chiffre 8 px, A → embout de jauge ≈ 14 px en diagonale, A → bord ≈ 30 px ; chiffre → B 8 px, B → jauge rouge ≈ 8 px en diagonale ; pastilles → tiret 15 px.
- fenix7pro avec couleurs (chrono en grand) : panneau → pastilles 2 px, pastilles → tiret 1 px, tiret → pastilles 2 px, pastilles → panneau 1 px. Mêmes valeurs au pixel sur master (idx-01) : hérité de #19 / #28.
- ws-10b (10-10, wsptn fenix7pro) : lettres présentes. A → chiffre 11 px, A → embout de jauge 9 px (vertical), A → bord ≈ 19 px ; chiffre → B 9 px, B → jauge rouge 15 px (vertical), B → bord ≥ 15 px ; chiffres → pastilles 8 et 12 px.
