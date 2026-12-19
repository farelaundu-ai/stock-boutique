/// Validation d'un champ de formulaire contenant un nombre entier.
/// Renvoie un message d'erreur, ou null si la valeur est correcte.
String? validerEntier(String? valeur, {required int minimum}) {
  final texte = (valeur ?? '').trim();
  if (texte.isEmpty) return 'Champ obligatoire';
  final n = int.tryParse(texte);
  if (n == null) return 'Entrez un nombre entier';
  if (n < minimum) return 'La valeur doit être au moins $minimum';
  return null;
}
