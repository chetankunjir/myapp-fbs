extension StringExtensions on String {
  String toCapitalized() {
    if (isEmpty) {
      return this;
    }
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }

  String toTitleCase() {
    if (isEmpty) {
      return this;
    }
    return replaceAll(
      RegExp(r'\s+'),
      ' ',
    ).split(' ').map((word) => word.toCapitalized()).join(' ');
  }
}
