# Compteur de fautes (PR #28), head 8380438, après master e813c19

Simulateur Connect IQ, SDK 9.3.0. Variantes : patch `fouls-excl` (4b37a7ce7f91b01b) et recettes timer (4615db10ab271af1), timer-colors (490494a122c0f07e), timer-lowpower (068036ca7337d8cb), stop (7ae42c3f0d5645b4), p1 (3d6d2342b991c36a). Références master `m81-*` : e813c19 avec chrono en grand et 12-9, sans fautes.

## Compilation
- head 71/71, master e813c19 71/71, avertissements identiques cible par cible.

## Identités, fonction désactivée (contre master e813c19)
- fenix7pro 6/6 et instincte45mm 6/6 identiques (`f4-id-*`).

## Menu Réglages à 5 lignes
- fenix7pro FR (`f4-reglages-f7fr-b`), fr965, fenix7s : 3 lignes visibles + flèche ; UP depuis la 1re ligne va sur « Fautes » (sifflet, « Non ») ; Oui / Non ; seuil 5 → 7 ; retour sur la ligne « Seuil : 7 » ; Non → plus de pastilles.
- venusq2 : deux touchers sur la flèche font défiler jusqu'à Fautes sans rien ouvrir ; toucher sur la ligne ouvre Oui / Non.
- Première passe `f4-reglages-f7fr` : r07 et r10 pris pendant l'animation de reprise (capture trop tôt) ; rejoué avec 2,5 s d'attente dans `f4-reglages-f7fr-b`.

## Pastilles en chrono en grand (écarts horizontaux en px, bande des chiffres)
| Appareil | score G → pastilles | pastilles → ballon/tiret | ballon/tiret → pastilles | pastilles → score D |
|---|---|---|---|---|
| fenix7pro | 6 | 5 | 10 | 12 |
| fenix7s (tiret) | 10 | 9 | 14 | 15 |
| fr965 | 6 | 3 | 16 | 20 |
| venusq2 (tiret) | 26 | 25 | 30 | 33 |
| fenix7pro couleurs (panneau) | 3 | 2 | 3 | 2 |
| fr965 couleurs (panneau) | 7 | 7 | 7 | 7 |
| venusq2 couleurs (panneau) | 2 | 2 | 2 | 2 |
- Rien ne se touche. t02 : « 6 » rouge à droite.
- Instinct E 45 : colonne droite sous le sous-écran, environ 6 px sous l'anneau, 16 px au-dessus de « Game ». Le « 9 » n'est visible ni ici ni sur master (`m81-cg-inst`) : comportement de #19, pas de #28.
- Always-on fr965 : pastilles à l'extérieur des scores (10 et 9 px), gauche gris (172,170,172), droite rouge. Pixels allumés 12,42 % (master 11,49 %), luminance moyenne 7,44 % (master 7,06 %).

## Arrêt du temps × pastilles
- fenix7pro (score en grand et chrono en grand) : bandeau sous la bande des chiffres, ne touche aucune pastille ; faute pendant l'arrêt = 4e pastille gauche ; relance OK.
- Instinct : le bandeau ne croise aucune pastille. Il recouvre la ligne du gardien comme sur master (`st8-arret-instinct`, #24).

## FIT × tours (`f4-fit-tours`, p1 : 2 × 1 min, pause 1 min)
- Tour P1 fautes 2-1, tour pause 1-0, tour P2 0-1 ; session 3-2. Traces FOUL conformes (match / lap / activity).
