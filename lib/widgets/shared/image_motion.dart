/// Fondu des images réseau : le défaut de `CachedNetworkImage` (500 ms
/// d'apparition, 1 s de disparition du placeholder) donnait l'impression
/// que les couvertures « traînaient » à chaque défilement.
const Duration kImageFadeIn = Duration(milliseconds: 200);
const Duration kImageFadeOut = Duration(milliseconds: 100);
