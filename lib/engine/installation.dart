/// The technical preview runs the New Age rules. Use a new namespace when
/// changing rules or save formats, so an earlier build cannot lose campaigns.
final installation = Installation(const String.fromEnvironment('TV_PACK'));

class Installation {
  Installation(this.pack) {
    if (pack.isNotEmpty && !_validName.hasMatch(pack)) {
      throw const FormatException(
        'Use 1–48 lowercase letters, digits, underscores or hyphens for '
        'TV_PACK, starting with a letter.',
      );
    }
  }

  static final _validName = RegExp(r'^[a-z][a-z0-9_-]{0,47}$');
  static const _edition = 'lcs_terra_vitae_preview';
  final String pack;

  String get database => pack.isEmpty ? _edition : '${_edition}_pack_$pack';
  String get preferencePrefix => '$database.';
  String get exportPrefix =>
      pack.isEmpty ? 'lcstv_preview' : 'lcstv_pack_$pack';
  String get title => pack.isEmpty
      ? 'Terra Vitae • New Age engine preview'
      : 'Terra Vitae • New Age engine preview ($pack)';
}
