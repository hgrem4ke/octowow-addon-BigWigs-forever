# BigWigs OctoWoW (client Forever) - version 0.3.1

93 modules de boss : Cœur du Magma, Onyxia, Repaire de l'Aile noire, Zul'Gurub, Ruines et
temple d'Ahn'Qiraj, Naxxramas, Karazhan (bas et haut), Sanctuaire d'Émeraude, Timbermaw Hold.

## Installation
Copier `BigWigs_OctoWoW` dans `Interface\AddOns`, à côté de `BigWigs` (version Forever, 433 ou plus).

## Comment ça marche
Pendant une rencontre, le jeu donne aux addons les évènements sans leur contenu. Le module :
- fait afficher par BigWigs le vrai nom du sort du boss et sa cible, et le texte de ses cris et emotes ;
- reconnaît les sorts incantés à leur durée et recale les barres dessus ;
- fait jouer un son par le jeu quand un effet dangereux précis arrive sur vous ;
- affiche les seuils de vie (« Enrager bientôt ») sans connaître la vie exacte.
Les sorts instantanés du boss ne sont pas signalés : leurs barres restent des estimations.

## Réglages
Dans `/bw`, chaque boss a deux options de plus : « Sorts du boss » et « Emotes et cris du boss ».

## Commandes
- `/bwocto` : état du module (boss, effets reconnus, sons posés).
- `/bwocto log` : arrête ou relance l'enregistrement des combats (actif par défaut en raid).

## Non repris
Monstres de passage, boss en extérieur, UBRS, Hache-Tripes, Black Morass, marquage des joueurs.
Dans `/bw`, les boss propres à OctoWoW sont rangés avec le Cœur du Magma.
