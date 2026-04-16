String formatWeight(int grams) {
  if (grams >= 1000) {
    double kg = grams / 1000.0;
    // Remove trailing .0 if it's a whole number
    if (kg == kg.toInt()) {
      return '${kg.toInt()}kg';
    }
    return '${kg.toStringAsFixed(2).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '')}kg';
  }
  return '${grams}g';
}

int parseWeightInput(String input) {
  final cleanInput = input.toLowerCase().trim();
  if (cleanInput.endsWith('kg')) {
    final val = double.tryParse(cleanInput.replaceAll('kg', '').trim());
    return ((val ?? 0) * 1000).toInt();
  } else if (cleanInput.endsWith('g')) {
    final val = double.tryParse(cleanInput.replaceAll('g', '').trim());
    return (val ?? 0).toInt();
  } else {
    // Default to grams if no suffix
    final val = double.tryParse(cleanInput);
    return (val ?? 0).toInt();
  }
}
