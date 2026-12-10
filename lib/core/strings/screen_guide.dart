import 'package:tickora/core/strings/glossary_entry.dart';

/// What the header's ? button explains for one screen: what the screen is
/// for, what a beginner can do on it, and the words it uses.
class ScreenGuide {
  const ScreenGuide({
    required this.title,
    required this.summary,
    required this.actions,
    this.terms = const [],
  });

  final String title;
  final String summary;

  /// Plain sentences, one per thing the user can do here.
  final List<String> actions;

  /// Glossary entries for the words this screen shows.
  final List<GlossaryEntry> terms;
}
