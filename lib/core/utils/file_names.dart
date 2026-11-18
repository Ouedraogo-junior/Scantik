/// Transforme un nom saisi par l'utilisateur en nom de fichier PDF valide.
String pdfFileName(String name) {
  var clean = name.replaceAll(RegExp(r'[/:]'), '-');
  clean = clean.replaceAll(RegExp(r'[\\*?"<>|\x00-\x1F]'), ' ');
  clean = clean.replaceAll(RegExp(r'\s+'), ' ').trim();
  clean = clean.replaceAll(RegExp(r'^\.+'), '').trim();
  if (clean.toLowerCase().endsWith('.pdf')) {
    clean = clean.substring(0, clean.length - 4).trim();
  }
  if (clean.length > 100) clean = clean.substring(0, 100).trim();
  if (clean.isEmpty) clean = 'Scantik';
  return '$clean.pdf';
}