import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/vocab_khmer_glossary.dart';
import '../models/vocab_models.dart';

/// Returns the displayed denominator for the active difficulty mode:
/// Medium Mode shows full 100% max (e.g. 10), Easy Mode shows the 75% cap max (e.g. 7).
int computeDifficultyCapMax({
  required int maxScore,
  required bool isEasyMode,
}) {
  if (maxScore <= 0) return 0;
  if (!isEasyMode) return maxScore;
  return (maxScore * 0.75).floor().clamp(1, maxScore);
}

/// Applies the Easy Mode (75% max) vs Medium Mode (100% full score) cap.
int computeDifficultyAdjustedScore({
  required int rawScore,
  required int maxScore,
  required bool isEasyMode,
}) {
  if (rawScore <= 0 || maxScore <= 0) return 0;
  final clamped = rawScore.clamp(0, maxScore);
  if (!isEasyMode) return clamped;
  final maxEasyCap = computeDifficultyCapMax(maxScore: maxScore, isEasyMode: true);
  return (clamped * 0.75).round().clamp(0, maxEasyCap);
}

/// Post-onboarding popup prompting the student to select Easy vs Medium Exercise Mode
/// right after they finish setting up their student profile on the first screen.
Future<bool> showPostOnboardingExerciseModeDialog(
  BuildContext context, {
  required String studentName,
  required bool initialIsEasyMode,
}) async {
  bool selectedEasy = initialIsEasyMode;
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF2FF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.school_rounded,
                        color: Color(0xFF4F46E5),
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome, ${studentName.trim().isEmpty ? 'Student' : studentName}!',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 17,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const Text(
                            'Choose Your Exercise Mode',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _ExerciseModeOptionCard(
                  selected: selectedEasy,
                  accent: const Color(0xFF10B981),
                  badge: '🇰🇭 KHMER HELP',
                  title: 'Easy Mode (Max 75% Score)',
                  subtitle:
                      'Shows Khmer translations inside games to help you learn comfortably. Full score shows as 7/7.',
                  onTap: () => setDialogState(() => selectedEasy = true),
                ),
                const SizedBox(height: 10),
                _ExerciseModeOptionCard(
                  selected: !selectedEasy,
                  accent: const Color(0xFFF59E0B),
                  badge: '⚡ 100% SCORE',
                  title: 'Medium Mode (Pure English)',
                  subtitle:
                      'No translations inside games — earn full 10/10 (100%) mastery scores!',
                  onTap: () => setDialogState(() => selectedEasy = false),
                ),
                const SizedBox(height: 10),
                const Text(
                  'You can switch anytime in Settings → Exercise Mode.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF4F46E5),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.of(ctx).pop(selectedEasy),
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 19),
                  label: Text(
                    selectedEasy
                        ? 'Start in Easy Mode (7/7 Max)'
                        : 'Start in Medium Mode (10/10 Max)',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  return result ?? initialIsEasyMode;
}

class _ExerciseModeOptionCard extends StatelessWidget {
  final bool selected;
  final Color accent;
  final String badge;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ExerciseModeOptionCard({
    required this.selected,
    required this.accent,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.12) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? accent : const Color(0xFFCBD5E1),
            width: selected ? 2.0 : 1.1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? accent : Colors.blueGrey,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 13.5,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          badge,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 9.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF475569),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Praise-first Study Guideline & Form popup triggered when a student scores below 50%
/// on the SAME game 3 times in a row. Never gives direct answers or quiz solutions —
/// celebrates effort and shows grammar forms/formulas, game strategy guidelines, and Easy Mode help.
Future<void> showSupportiveGameCheatSheetDialog(
  BuildContext context, {
  required String studentName,
  required String gameTitle,
  required String unitId,
  required String unitAimSummary,
  required List<VocabWord> unitWords,
  required bool isCurrentlyEasyMode,
  required VoidCallback onSwitchToEasyMode,
}) async {
  final grammarForms = <String>[];
  final seenGrammar = <String>{};

  for (final w in unitWords) {
    final key = w.word.trim().toLowerCase();
    if (key.isEmpty) continue;
    final entry = kAllVocabFlashcardGlossary[key];
    if (entry == null) continue;
    final gt = entry.grammarTarget.trim();
    if (gt.isNotEmpty &&
        seenGrammar.add(gt.toLowerCase()) &&
        grammarForms.length < 4) {
      grammarForms.add(gt);
    }
  }

  final lowerTitle = gameTitle.toLowerCase();
  final List<String> gameGuidelines;
  if (lowerTitle.contains('rearrange') ||
      lowerTitle.contains('order') ||
      lowerTitle.contains('sentence')) {
    gameGuidelines = const [
      '1. Look for the Subject + Auxiliary Verb first (e.g., Wh-word + do/does/did + Subject + V1).',
      '2. Check punctuation clues (? means question order; capital letter starts the first word).',
      '3. Read the finished line quietly in your head to check if the order sounds natural.',
    ];
  } else if (lowerTitle.contains('sort') ||
      lowerTitle.contains('column') ||
      lowerTitle.contains('sound')) {
    gameGuidelines = const [
      '1. Group words by ending pattern or part of speech before tapping quickly.',
      '2. Say the final sound aloud (/s/, /z/, /ɪz/ or /t/, /d/, /ɪd/) — feel whether your throat vibrates.',
      '3. Check root word meaning first, then match the category rule.',
    ];
  } else if (lowerTitle.contains('detective') ||
      lowerTitle.contains('quiz') ||
      lowerTitle.contains('tic')) {
    gameGuidelines = const [
      '1. Eliminate the choices that break the time marker or subject-verb agreement rule.',
      '2. Match singular/plural clues (he/she/it vs. they/we) before locking your answer.',
      '3. Slow down — accuracy beats speed until you build confidence!',
    ];
  } else {
    gameGuidelines = const [
      '1. Identify the sentence form (Subject + Verb + Object) and tense time-words first.',
      '2. Rule out options that mismatch singular/plural subjects or tense markers.',
      '3. Review the unit\'s 2-minute Flashcards first, then come back fresh!',
    ];
  }

  await showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text('🌟', style: TextStyle(fontSize: 24)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Great Effort, ${studentName.trim().isEmpty ? 'Champion' : studentName}!',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 17,
                            color: Color(0xFF065F46),
                          ),
                        ),
                        Text(
                          'Grammar Form & Strategy Guide • $gameTitle',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF86EFAC)),
                ),
                child: const Text(
                  '💪 Keep going! Practicing tough games is how you master English. Use these forms & steps (no answers spoiled!) to solve it yourself!',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF14532D),
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ),
              if (unitAimSummary.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  '🎯 Unit $unitId Focus: $unitAimSummary',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
              if (grammarForms.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  '📐 Grammar Forms to Remember',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    color: Color(0xFF312E81),
                  ),
                ),
                const SizedBox(height: 6),
                for (final form in grammarForms)
                  Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '• $form',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                        color: Color(0xFF1E1B4B),
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 10),
              const Text(
                '🧭 Game Strategy Guidelines',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  color: Color(0xFF0F766E),
                ),
              ),
              const SizedBox(height: 6),
              for (final step in gameGuidelines)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    step,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF334155),
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              const SizedBox(height: 14),
              if (!isCurrentlyEasyMode) ...[
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF047857),
                    side: const BorderSide(color: Color(0xFF10B981), width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    onSwitchToEasyMode();
                    Navigator.of(ctx).pop();
                  },
                  icon: const Icon(Icons.translate_rounded, size: 18),
                  label: const Text(
                    'Switch to Easy Mode (Khmer Translations)',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF4F46E5),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text(
                  'Got It! Let\'s Try Again 💪',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

const List<({String word, String khmer, String emoji})> _kFoundationalWords = [
  (word: 'I', khmer: 'ខ្ញុំ (ប្រធាន)', emoji: '🙋'),
  (word: 'you', khmer: 'អ្នក / ប្អូន', emoji: '👉'),
  (word: 'he', khmer: 'គាត់ (ប្រុស)', emoji: '🧑'),
  (word: 'she', khmer: 'នាង / គាត់ (ស្រី)', emoji: '👩'),
  (word: 'we', khmer: 'ពួកយើង', emoji: '👫'),
  (word: 'they', khmer: 'ពួកគេ', emoji: '👥'),
  (word: 'is / am / are', khmer: 'គឺជា / នៅ (កិរិយាសព្ទ to be)', emoji: '✨'),
  (word: 'have / has', khmer: 'មាន', emoji: '🤲'),
  (word: 'study', khmer: 'រៀន / សិក្សា', emoji: '📖'),
  (word: 'read', khmer: 'អាន', emoji: '📚'),
  (word: 'write', khmer: 'សរសេរ', emoji: '✍️'),
  (word: 'speak', khmer: 'និយាយ', emoji: '🗣️'),
  (word: 'listen', khmer: 'ស្តាប់', emoji: '👂'),
  (word: 'understand', khmer: 'យល់', emoji: '💡'),
  (word: 'friend', khmer: 'មិត្តភក្តិ', emoji: '🤝'),
  (word: 'teacher', khmer: 'គ្រូបង្រៀន', emoji: '👨‍🏫'),
  (word: 'school', khmer: 'សាលារៀន', emoji: '🏫'),
  (word: 'homework', khmer: 'កិច្ចការផ្ទះ', emoji: '📝'),
  (word: 'happy', khmer: 'សប្បាយចិត្ត', emoji: '😊'),
  (word: 'try', khmer: 'ព្យាយាម', emoji: '💪'),
  (word: 'history', khmer: 'ប្រវត្តិសាស្ត្រ', emoji: '🏛️'),
  (word: 'science', khmer: 'វិទ្យាសាស្ត្រ', emoji: '🔬'),
  (word: 'math', khmer: 'គណិតវិទ្យា', emoji: '📐'),
  (word: 'english', khmer: 'ភាសាអង់គ្លេស', emoji: '🇬🇧'),
  (word: 'culture', khmer: 'វប្បធម៌', emoji: '🏺'),
  (word: 'environment', khmer: 'បរិស្ថាន', emoji: '🌿'),
  (word: 'health', khmer: 'សុខភាព', emoji: '❤️'),
  (word: 'travel', khmer: 'ការធ្វើដំណើរ', emoji: '✈️'),
  (word: 'technology', khmer: 'បច្ចេកវិទ្យា', emoji: '💻'),
  (word: 'future', khmer: 'អនាគត', emoji: '🚀'),
];

/// Standalone searchable English–Khmer + Audio Dictionary dialog accessible
/// directly from the Student Home bar anytime.
Future<void> showGrade11DictionaryDialog(
  BuildContext context, {
  ValueChanged<String>? onSpeakWord,
}) async {
  final allEntries = <({String word, String khmer, String emoji, bool isBasic})>[
    for (final f in _kFoundationalWords)
      (word: f.word, khmer: f.khmer, emoji: f.emoji, isBasic: true),
    for (final e in kAllVocabFlashcardGlossary.entries)
      if (e.value.khmer.trim().isNotEmpty)
        (
          word: e.key,
          khmer: e.value.khmer.trim(),
          emoji: '📘',
          isBasic: false,
        ),
  ];

  final searchCtrl = TextEditingController();
  bool basicOnly = false;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) {
        final q = searchCtrl.text.trim().toLowerCase();
        final filtered = allEntries.where((it) {
          if (basicOnly && !it.isBasic) return false;
          if (q.isEmpty) return true;
          return it.word.toLowerCase().contains(q) ||
              it.khmer.toLowerCase().contains(q);
        }).toList();

        return Dialog(
          backgroundColor: const Color(0xFF0F172A),
          insetPadding: const EdgeInsets.all(14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0xFF34D399), width: 1.6),
          ),
          child: SizedBox(
            width: 480,
            height: 540,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 10, 8),
                  child: Row(
                    children: [
                      const Text('📖 ', style: TextStyle(fontSize: 22)),
                      Expanded(
                        child: Text(
                          'Dictionary (${filtered.length} words)',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 17,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.white70),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      ChoiceChip(
                        selected: !basicOnly,
                        onSelected: (_) => setDialogState(() => basicOnly = false),
                        selectedColor: const Color(0xFF10B981),
                        backgroundColor: Colors.white10,
                        label: const Text(
                          'All Grade 11',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      ChoiceChip(
                        selected: basicOnly,
                        onSelected: (_) => setDialogState(() => basicOnly = true),
                        selectedColor: const Color(0xFF38BDF8),
                        backgroundColor: Colors.white10,
                        label: const Text(
                          'Basic Words',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SizedBox(
                          height: 36,
                          child: TextField(
                            controller: searchCtrl,
                            onChanged: (_) => setDialogState(() {}),
                            style: const TextStyle(color: Colors.white, fontSize: 12.5),
                            decoration: InputDecoration(
                              hintText: 'Search English / Khmer...',
                              hintStyle: const TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 0,
                              ),
                              filled: true,
                              fillColor: Colors.white10,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: filtered.isEmpty
                      ? const Center(
                          child: Text(
                            'No matching words found.',
                            style: TextStyle(color: Colors.white54),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 6),
                          itemBuilder: (_, i) {
                            final it = filtered[i];
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Text(it.emoji, style: const TextStyle(fontSize: 18)),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          it.word,
                                          style: const TextStyle(
                                            color: Color(0xFF6EE7B7),
                                            fontWeight: FontWeight.w900,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                        Text(
                                          it.khmer,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Pronounce',
                                    icon: const Icon(
                                      Icons.volume_up_rounded,
                                      color: Color(0xFF6EE7B7),
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      HapticFeedback.selectionClick();
                                      onSpeakWord?.call(
                                        it.word.split('/').first.trim(),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
  searchCtrl.dispose();
}

/// Global live notifier synced with Settings -> Exercise Mode (Easy vs Medium).
/// Controls Khmer exercise instruction translations & 75% gentle hints.
final ValueNotifier<bool> kIsEasyExerciseModeNotifier =
    ValueNotifier<bool>(false);

/// Translates any Grade 11 exercise instruction into clear, natural Khmer
/// so students always see the Khmer translation directly below the English one.
String translateExerciseInstructionToKhmer(
  String englishInstruction, {
  String? title,
  String? gameId,
}) {
  final raw = '$englishInstruction ${title ?? ''} ${gameId ?? ''}'.toLowerCase();

  String actionKh;
  if (raw.contains('sort') ||
      raw.contains('column') ||
      raw.contains('bucket') ||
      raw.contains('categor') ||
      raw.contains('group') ||
      (gameId ?? '').toLowerCase().endsWith('_1')) {
    actionKh = 'ចុចជ្រើសរើស ឬដាក់ពាក្យនីមួយៗចូលក្នុងក្រុមដែលត្រឹមត្រូវ។';
  } else if (raw.contains('rearrange') ||
      raw.contains('order') ||
      raw.contains('build') ||
      raw.contains('sentence') ||
      (gameId ?? '').toLowerCase().endsWith('_3')) {
    actionKh = 'រៀបពាក្យតាមលំដាប់ឱ្យក្លាយជាប្រយោគអង់គ្លេសដែលត្រឹមត្រូវ។';
  } else if (raw.contains('scramble') ||
      raw.contains('anagram') ||
      raw.contains('spell') ||
      raw.contains('letter') ||
      raw.contains('vowel') ||
      (gameId ?? '').toLowerCase().endsWith('_4')) {
    actionKh = 'រៀបអក្សរឡើងវិញឱ្យក្លាយជាពាក្យអង់គ្លេសដែលត្រឹមត្រូវ។';
  } else if (raw.contains('pronounc') ||
      raw.contains('sound') ||
      raw.contains('ending') ||
      raw.contains('read-along') ||
      raw.contains('read along')) {
    actionKh = 'ស្តាប់ការបញ្ចេញសំឡេង រួចជ្រើសរើស ឬអានតាមឱ្យបានត្រឹមត្រូវ។';
  } else if (raw.contains('tic-tac-toe') || raw.contains('tic tac toe')) {
    actionKh = 'ឆ្លើយសំណួរឱ្យត្រូវដើម្បីដាក់សញ្ញា X ឬ O ឈ្នះ ៣ ជាប់គ្នា។';
  } else {
    actionKh = 'អានសំណួរឱ្យច្បាស់ រួចជ្រើសរើសចម្លើយដែលត្រឹមត្រូវបំផុត។';
  }

  String? grammarKh;
  if (raw.contains('past continuous')) {
    grammarKh = 'វេយ្យាករណ៍៖ អតីតកាលកំពុងបន្ត (was/were + V-ing)';
  } else if (raw.contains('past simple')) {
    grammarKh = 'វេយ្យាករណ៍៖ អតីតកាលធម្មតា (Past Simple / V2)';
  } else if (raw.contains('present perfect')) {
    grammarKh = 'វេយ្យាករណ៍៖ បច្ចុប្បន្នកាលបរិបូរណ៍ (have/has + V3)';
  } else if (raw.contains('present simple')) {
    grammarKh = 'វេយ្យាករណ៍៖ បច្ចុប្បន្នកាលធម្មតា (V1 / V-s,es)';
  } else if (raw.contains('passive')) {
    grammarKh = 'វេយ្យាករណ៍៖ ប្រយោគកម្មវាចក (be + V3)';
  } else if (raw.contains('reported speech')) {
    grammarKh = 'វេយ្យាករណ៍៖ សម្តីរាយការណ៍ (Reported Speech)';
  } else if (raw.contains('comparative') || raw.contains('superlative')) {
    grammarKh = 'វេយ្យាករណ៍៖ ការប្រៀបធៀប (-er / more / -est / most)';
  } else if (raw.contains('should')) {
    grammarKh = 'វេយ្យាករណ៍៖ ការផ្តល់ដំបូន្មាន (should / shouldn\'t)';
  } else if (raw.contains('must') || raw.contains('have to')) {
    grammarKh = 'វេយ្យាករណ៍៖ កាតព្វកិច្ច និងការហាមឃាត់ (must / have to)';
  } else if (raw.contains('can/can\'t') || raw.contains('can / can\'t')) {
    grammarKh = 'វេយ្យាករណ៍៖ សមត្ថភាព និងការអនុញ្ញាត (can / can\'t)';
  } else if (raw.contains('will') && raw.contains('won\'t')) {
    grammarKh = 'វេយ្យាករណ៍៖ អនាគតកាល (will / won\'t)';
  } else if (raw.contains('-ed') && raw.contains('-ing')) {
    grammarKh = 'វេយ្យាករណ៍៖ គុណនាម -ed (អារម្មណ៍) និង -ing (លក្ខណៈ)';
  }

  return grammarKh != null ? '$actionKh ($grammarKh)' : actionKh;
}

/// Wraps any Unit Game screen ONLY when Easy Mode is enabled to provide an
/// interactive Visual + Audio Dictionary (Khmer translations, pictures, search,
/// basic survival words, and tap-to-hear pronunciation) while Medium Mode stays
/// pure English without assistance.
class EasyModeKhmerTranslationWrapper extends StatefulWidget {
  final String unitId;
  final List<VocabWord> unitWords;
  final String? englishInstruction;
  final String? gameTitle;
  final ValueChanged<String>? onSpeakWord;
  final Widget child;

  const EasyModeKhmerTranslationWrapper({
    super.key,
    required this.unitId,
    required this.unitWords,
    this.englishInstruction,
    this.gameTitle,
    this.onSpeakWord,
    required this.child,
  });

  @override
  State<EasyModeKhmerTranslationWrapper> createState() =>
      _EasyModeKhmerTranslationWrapperState();
}

class _EasyModeKhmerTranslationWrapperState
    extends State<EasyModeKhmerTranslationWrapper> {
  bool _expanded = false;
  bool _showBasicTab = false;
  bool _slowAudio = true;
  String _query = '';
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<({String word, String khmer, String imagePath, String emoji})>
      _buildTranslations() {
    final q = _query.trim().toLowerCase();
    if (_showBasicTab) {
      return _kFoundationalWords
          .where((f) =>
              q.isEmpty ||
              f.word.toLowerCase().contains(q) ||
              f.khmer.toLowerCase().contains(q))
          .map((f) => (word: f.word, khmer: f.khmer, imagePath: '', emoji: f.emoji))
          .toList();
    }
    final seen = <String>{};
    final out =
        <({String word, String khmer, String imagePath, String emoji})>[];
    for (final w in widget.unitWords) {
      final key = w.word.trim().toLowerCase();
      if (key.isEmpty || !seen.add(key)) continue;
      final entry = kAllVocabFlashcardGlossary[key];
      final kh = entry?.khmer.trim() ?? '';
      if (kh.isEmpty) continue;
      if (q.isNotEmpty &&
          !key.contains(q) &&
          !kh.toLowerCase().contains(q)) {
        continue;
      }
      out.add((
        word: w.word.trim(),
        khmer: kh,
        imagePath: w.primaryImage.trim(),
        emoji: '📘',
      ));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final items = _buildTranslations();
    return Stack(
      children: [
        widget.child,
        Positioned(
          left: 12,
          right: 12,
          bottom: MediaQuery.paddingOf(context).bottom + 10,
          child: Material(
            color: Colors.transparent,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A).withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFF34D399),
                  width: 1.6,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.45),
                    blurRadius: 18,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _expanded = !_expanded);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'EASY • ⏱️ EXTRA TIME',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '🇰🇭 Visual & Audio Dictionary (Unit ${widget.unitId})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                          Icon(
                            _expanded
                                ? Icons.keyboard_arrow_down_rounded
                                : Icons.menu_book_rounded,
                            color: const Color(0xFF6EE7B7),
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_expanded)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if ((widget.englishInstruction ?? '').trim().isNotEmpty)
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981)
                                    .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFF34D399)
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.englishInstruction!.trim(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '🇰🇭 ${translateExerciseInstructionToKhmer(widget.englishInstruction!, title: widget.gameTitle)}',
                                    style: const TextStyle(
                                      color: Color(0xFF6EE7B7),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          Row(
                            children: [
                              ChoiceChip(
                                selected: !_showBasicTab,
                                onSelected: (_) =>
                                    setState(() => _showBasicTab = false),
                                selectedColor: const Color(0xFF10B981),
                                backgroundColor: Colors.white10,
                                label: Text(
                                  'Unit ${widget.unitId}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              ChoiceChip(
                                selected: _showBasicTab,
                                onSelected: (_) =>
                                    setState(() => _showBasicTab = true),
                                selectedColor: const Color(0xFF38BDF8),
                                backgroundColor: Colors.white10,
                                label: const Text(
                                  'Basic',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              FilterChip(
                                selected: _slowAudio,
                                onSelected: (v) =>
                                    setState(() => _slowAudio = v),
                                selectedColor: const Color(0xFFF59E0B),
                                backgroundColor: Colors.white10,
                                showCheckmark: false,
                                label: Text(
                                  _slowAudio ? '🐢 Slow' : '🔊 1x',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: SizedBox(
                                  height: 34,
                                  child: TextField(
                                    controller: _searchCtrl,
                                    onChanged: (v) =>
                                        setState(() => _query = v),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: 'Search word...',
                                      hintStyle: const TextStyle(
                                        color: Colors.white54,
                                        fontSize: 11.5,
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 0,
                                      ),
                                      filled: true,
                                      fillColor: Colors.white10,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            constraints: const BoxConstraints(maxHeight: 195),
                            child: items.isEmpty
                                ? const Padding(
                                    padding: EdgeInsets.all(10),
                                    child: Text(
                                      'No matching words found — try the Basic Simple Words tab.',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    shrinkWrap: true,
                                    itemCount: items.length,
                                    separatorBuilder: (_, __) => Divider(
                                      height: 1,
                                      color: Colors.white.withValues(alpha: 0.12),
                                    ),
                                    itemBuilder: (ctx, idx) {
                                      final it = items[idx];
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 6,
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 34,
                                              height: 34,
                                              decoration: BoxDecoration(
                                                color: Colors.white10,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              clipBehavior: Clip.antiAlias,
                                              child: it.imagePath.isNotEmpty
                                                  ? Image.asset(
                                                      it.imagePath,
                                                      fit: BoxFit.cover,
                                                      errorBuilder: (_, __, ___) =>
                                                          Center(
                                                        child: Text(
                                                          it.emoji,
                                                          style: const TextStyle(
                                                            fontSize: 18,
                                                          ),
                                                        ),
                                                      ),
                                                    )
                                                  : Center(
                                                      child: Text(
                                                        it.emoji,
                                                        style: const TextStyle(
                                                          fontSize: 18,
                                                        ),
                                                      ),
                                                    ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    it.word,
                                                    style: const TextStyle(
                                                      color: Color(0xFFFDE68A),
                                                      fontWeight: FontWeight.w800,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                  Text(
                                                    it.khmer,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight: FontWeight.w600,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: 'Listen to pronunciation',
                                              icon: const Icon(
                                                Icons.volume_up_rounded,
                                                color: Color(0xFF6EE7B7),
                                                size: 20,
                                              ),
                                              onPressed: () {
                                                HapticFeedback.selectionClick();
                                                widget.onSpeakWord?.call(
                                                  it.word.split('/').first.trim(),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// One day inside the self-paced Day 1 -> Day 100 English Grade 11 Study Plan.
class StudyPlanDayItem {
  final int day;
  final int phaseIndex; // 1..10
  final String phaseTitle;
  final String targetUnitId;
  final String focusTitle;
  final String dailyMission;
  final bool isCheckpoint;

  const StudyPlanDayItem({
    required this.day,
    required this.phaseIndex,
    required this.phaseTitle,
    required this.targetUnitId,
    required this.focusTitle,
    required this.dailyMission,
    this.isCheckpoint = false,
  });
}

/// Builds the complete 100-day self-paced curriculum across all 35 Grade 11 units.
List<StudyPlanDayItem> build100DayGrade11Curriculum() {
  const phaseNames = [
    'Phase 1: Foundations (Units 1–3)',
    'Phase 2: Campus & Daily Life (Units 4–7)',
    'Phase 3: Nature & Environment (Units 8–10)',
    'Phase 4: Safety & World Today (Units 11–14)',
    'Phase 5: Travel & Midterm (Units 15–17)',
    'Phase 6: Culture & Communication (Units 18–21)',
    'Phase 7: Media & Society (Units 22–24)',
    'Phase 8: Health & Fitness (Units 25–28)',
    'Phase 9: Inventions & Future (Units 29–32)',
    'Phase 10: Final Units & Exam Mastery (Units 33–35)',
  ];

  // Map 90 study days across Units 1..35 (A/B lessons) + 10 milestone review/exam checkpoints (every 10th day)
  final days = <StudyPlanDayItem>[];
  int unitCursor = 1;
  bool lessonB = false;

  for (int d = 1; d <= 100; d++) {
    final phaseIdx = ((d - 1) ~/ 10) + 1;
    final phaseTitle = phaseNames[phaseIdx - 1];

    if (d % 10 == 0) {
      final isMidterm = d == 50;
      final isFinal = d == 100;
      final reviewUnit = '${unitCursor.clamp(1, 35)}A';
      days.add(
        StudyPlanDayItem(
          day: d,
          phaseIndex: phaseIdx,
          phaseTitle: phaseTitle,
          targetUnitId: reviewUnit,
          focusTitle: isFinal
              ? 'Final Grade 11 Exam Mastery & Graduation'
              : (isMidterm
                  ? 'Day 50 Midterm Exam Checkpoint'
                  : 'Day $d Review & Exam Checkpoint'),
          dailyMission: isFinal
              ? 'Complete Final Review in Medium Mode (100%) + 1v1 Speed Duel'
              : 'Replay weakest lessons in Medium Mode (100%) + take Unit Test',
          isCheckpoint: true,
        ),
      );
      continue;
    }

    if (d >= 96) {
      // Days 96..99: Exam Mastery Sprint across key units
      final sprintUnit = [10, 20, 28, 35][(d - 96).clamp(0, 3)];
      days.add(
        StudyPlanDayItem(
          day: d,
          phaseIndex: phaseIdx,
          phaseTitle: phaseTitle,
          targetUnitId: '${sprintUnit}A',
          focusTitle: 'Grade 11 Exam Sprint • Unit $sprintUnit Mastery',
          dailyMission:
              '1. Flashcards Review • 2. Read-Along • 3. Medium Mode (100%)',
        ),
      );
      continue;
    }

    final uNum = unitCursor.clamp(1, 35);
    final isReviewUnit = uNum % 6 == 0; // Units 6, 12, 18, 24, 30
    final targetId = isReviewUnit ? '$uNum' : '$uNum${lessonB ? 'B' : 'A'}';
    final focus = isReviewUnit
        ? 'Unit $uNum Review & Exam Practice'
        : 'Unit $targetId — Core Lesson & Practice';
    final mission = lessonB
        ? '1. Read-Along Voice • 2. Unit $targetId Game (Easy 75% → Medium 100%) • 3. Unit Test'
        : '1. Vocabulary Flashcards • 2. Read-Along Voice • 3. Unit $targetId Game';

    days.add(
      StudyPlanDayItem(
        day: d,
        phaseIndex: phaseIdx,
        phaseTitle: phaseTitle,
        targetUnitId: targetId,
        focusTitle: focus,
        dailyMission: mission,
      ),
    );

    if (isReviewUnit) {
      unitCursor = (unitCursor + 1).clamp(1, 35);
      lessonB = false;
    } else if (lessonB) {
      unitCursor = (unitCursor + 1).clamp(1, 35);
      lessonB = false;
    } else {
      lessonB = true;
    }
  }
  return days;
}

/// Self-paced Day 1 -> Day 100 Study Plan screen.
/// If a student misses a day, they never lose progress — they resume right from their current Day.
class StudyPlan100DaysScreen extends StatefulWidget {
  final String studentName;
  final Set<int> initialCompletedDays;
  final Set<String> verifiedCompletedUnitIds;
  final bool isEasyMode;
  final ValueChanged<bool> onDifficultyChanged;
  final ValueChanged<Set<int>> onCompletedDaysChanged;
  final ValueChanged<String> onOpenUnit;

  const StudyPlan100DaysScreen({
    super.key,
    required this.studentName,
    required this.initialCompletedDays,
    this.verifiedCompletedUnitIds = const {},
    required this.isEasyMode,
    required this.onDifficultyChanged,
    required this.onCompletedDaysChanged,
    required this.onOpenUnit,
  });

  @override
  State<StudyPlan100DaysScreen> createState() => _StudyPlan100DaysScreenState();
}

class _StudyPlan100DaysScreenState extends State<StudyPlan100DaysScreen> {
  late final List<StudyPlanDayItem> _curriculum;
  late Set<int> _completedDays;
  late bool _isEasyMode;
  int _selectedPhase = 0; // 0 = All 100 Days, 1..10 = Phase 1..10

  @override
  void initState() {
    super.initState();
    _curriculum = build100DayGrade11Curriculum();
    final verifiedUpper = widget.verifiedCompletedUnitIds
        .map((u) => u.trim().toUpperCase())
        .toSet();
    // Auto-verify completed days strictly from real finished lessons/games.
    _completedDays = {
      for (final item in _curriculum)
        if (verifiedUpper.contains(item.targetUnitId.trim().toUpperCase()))
          item.day,
    };
    _isEasyMode = widget.isEasyMode;
  }

  int get _currentDayNumber {
    for (int d = 1; d <= 100; d++) {
      if (!_completedDays.contains(d)) return d;
    }
    return 100;
  }

  static const List<Color> _phaseColors = [
    Color(0xFF38BDF8), // Phase 1: Sky
    Color(0xFF34D399), // Phase 2: Emerald
    Color(0xFF4ADE80), // Phase 3: Nature
    Color(0xFFF59E0B), // Phase 4: Amber
    Color(0xFFF43F5E), // Phase 5: Midterm Rose
    Color(0xFFA78BFA), // Phase 6: Violet
    Color(0xFFEC4899), // Phase 7: Pink
    Color(0xFF2DD4BF), // Phase 8: Teal
    Color(0xFF818CF8), // Phase 9: Indigo
    Color(0xFFFACC15), // Phase 10: Gold Graduation
  ];

  Color _phaseColorFor(int phaseIndex) =>
      _phaseColors[(phaseIndex - 1).clamp(0, _phaseColors.length - 1)];

  ({int stars, int diamonds, String title, String emoji}) _rewardForDay(
      int day) {
    if (day == 100) {
      return (
        stars: 250,
        diamonds: 50,
        title: 'Grade 11 Graduation Crown',
        emoji: '👑',
      );
    }
    if (day == 50) {
      return (
        stars: 120,
        diamonds: 20,
        title: 'Midterm Champion Chest',
        emoji: '🏆',
      );
    }
    if (day % 10 == 0) {
      return (
        stars: 50,
        diamonds: 5,
        title: 'Day $day Treasure Chest',
        emoji: '🎁',
      );
    }
    return (stars: 10, diamonds: 1, title: 'Daily Study Bonus', emoji: '⭐');
  }

  int get _totalEarnedStars {
    int sum = 0;
    for (final d in _completedDays) {
      sum += _rewardForDay(d).stars;
    }
    return sum;
  }

  int get _totalEarnedDiamonds {
    int sum = 0;
    for (final d in _completedDays) {
      sum += _rewardForDay(d).diamonds;
    }
    return sum;
  }

  String _motivationalKhmerLine(int completedCount) {
    if (completedCount >= 100) {
      return 'អបអរសាទរ! អ្នកបានបញ្ចប់ផែនការសិក្សា ១០០ ថ្ងៃដោយជោគជ័យ! 👑';
    }
    if (completedCount >= 50) {
      return 'អស្ចារ្យណាស់! អ្នកដើរបានពាក់កណ្តាលផ្លូវហើយ — បន្តដំណើរឆ្ពោះទៅកាន់ជ័យជម្នះ! 🔥';
    }
    if (completedCount >= 10) {
      return 'ពូកែណាស់! បន្តសិក្សារៀងរាល់ថ្ងៃដើម្បីបើកប្រអប់រង្វាន់បន្ទាប់! 🎁';
    }
    return 'តស៊ូឡើង! បំពេញបេសកកម្មថ្ងៃនេះដើម្បីទទួលបានផ្កាយ និងពេជ្រ! ✨';
  }

  void _showMilestoneChestDialog(int milestoneDay) {
    final reward = _rewardForDay(milestoneDay);
    final unlocked = _completedDays.contains(milestoneDay);
    final daysDoneInSegment = _completedDays
        .where((d) => d > milestoneDay - 10 && d <= milestoneDay)
        .length;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0F172A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: unlocked
                ? const Color(0xFF34D399)
                : const Color(0xFFFFD54F),
            width: 1.8,
          ),
        ),
        title: Row(
          children: [
            Text(reward.emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                reward.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              unlocked
                  ? 'Unlocked! You completed Day $milestoneDay!'
                  : 'Complete Day $milestoneDay to unlock this milestone reward ($daysDoneInSegment/10 days in this phase done).',
              style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFFFFD54F).withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text(
                    '+${reward.stars} ⭐ Stars',
                    style: const TextStyle(
                      color: Color(0xFFFDE68A),
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '+${reward.diamonds} 💎 Diamonds',
                    style: const TextStyle(
                      color: Color(0xFF7DD3FC),
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFFD54F),
              foregroundColor: const Color(0xFF07122A),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() => _selectedPhase = ((milestoneDay - 1) ~/ 10) + 1);
            },
            child: Text(
              'Jump to Days ${milestoneDay - 9}–$milestoneDay',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }

  void _toggleDayCompleted(int day) {
    HapticFeedback.selectionClick();
    final item = _curriculum[(day - 1).clamp(0, _curriculum.length - 1)];
    if (_completedDays.contains(day)) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF059669),
          content: Text(
            '✅ Day $day verified complete (Unit ${item.targetUnitId})!',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      );
      return;
    }
    // Anti-cheat: students cannot manually tick days for fake points.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1E293B),
        content: Text(
          '🔒 Complete an exercise or Read-Along in Unit ${item.targetUnitId} to finish Day $day automatically!',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        action: SnackBarAction(
          label: 'Start Unit ${item.targetUnitId}',
          textColor: const Color(0xFFFFD54F),
          onPressed: () {
            Navigator.of(context).pop();
            widget.onOpenUnit(item.targetUnitId);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentDay = _currentDayNumber;
    final currentItem = _curriculum[currentDay - 1];
    final pct = (_completedDays.length / 100.0).clamp(0.0, 1.0);
    final visibleDays = _selectedPhase == 0
        ? _curriculum
        : _curriculum.where((d) => d.phaseIndex == _selectedPhase).toList();
    final nextMilestoneDay = (((currentDay - 1) ~/ 10) + 1) * 10;
    final nextMilestoneReward = _rewardForDay(nextMilestoneDay);
    final daysUntilChest = (nextMilestoneDay - currentDay).clamp(0, 10);
    final chestsUnlocked =
        List.generate(10, (i) => (i + 1) * 10).where(_completedDays.contains).length;

    return Scaffold(
      backgroundColor: const Color(0xFF07122A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '100-Day Study Quest',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
            ),
            Text(
              'Unlock Treasure Chests every 10 Days • Self-Paced & Fun!',
              style: TextStyle(fontSize: 11, color: Color(0xFF93C5FD)),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Top Resume Hero Card + Rewards & Difficulty Switch
          Container(
            margin: const EdgeInsets.fromLTRB(14, 10, 14, 6),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1E3A8A), Color(0xFF4338CA), Color(0xFF312E81)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFFFD54F).withValues(alpha: 0.75),
                width: 1.6,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD54F),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '🔥 DAY $currentDay / 100',
                        style: const TextStyle(
                          color: Color(0xFF07122A),
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '⭐ $_totalEarnedStars  💎 $_totalEarnedDiamonds  🎁 $chestsUnlocked/10',
                        style: const TextStyle(
                          color: Color(0xFFFDE68A),
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${_completedDays.length}%',
                      style: const TextStyle(
                        color: Color(0xFF6EE7B7),
                        fontWeight: FontWeight.w900,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: pct,
                    minHeight: 8,
                    backgroundColor: Colors.white24,
                    color: const Color(0xFF34D399),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _motivationalKhmerLine(_completedDays.length),
                  style: const TextStyle(
                    color: Color(0xFFFEF08A),
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Day $currentDay: ${currentItem.focusTitle}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 14.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${currentItem.dailyMission} • Next Chest: ${nextMilestoneReward.emoji} Day $nextMilestoneDay ($daysUntilChest d left: +${nextMilestoneReward.stars}⭐)',
                  style: const TextStyle(
                    color: Color(0xFFDBEAFE),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 10),
                // Active Exercise Mode indicator (change in Settings -> Exercise Mode)
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: (_isEasyMode
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFF59E0B))
                              .withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _isEasyMode
                                ? const Color(0xFF34D399)
                                : const Color(0xFFFBBF24),
                          ),
                        ),
                        child: Text(
                          _isEasyMode
                              ? '🇰🇭 Easy Mode Active (75% Max • Change in Settings)'
                              : '⚡ Medium Mode Active (100% Max • Change in Settings)',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFFD54F),
                        foregroundColor: const Color(0xFF07122A),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.onOpenUnit(currentItem.targetUnitId);
                      },
                      icon: const Icon(Icons.play_arrow_rounded, size: 18),
                      label: Text(
                        'Start Day $currentDay',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Milestone Treasure Chest Strip (Day 10 .. Day 100)
          SizedBox(
            height: 54,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              scrollDirection: Axis.horizontal,
              itemCount: 10,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (ctx, i) {
                final mDay = (i + 1) * 10;
                final reward = _rewardForDay(mDay);
                final unlocked = _completedDays.contains(mDay);
                final isGrand = mDay == 50 || mDay == 100;
                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _showMilestoneChestDialog(mDay),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: unlocked
                            ? const [Color(0xFF059669), Color(0xFF10B981)]
                            : (isGrand
                                ? const [Color(0xFF92400E), Color(0xFFD97706)]
                                : const [Color(0xFF1E293B), Color(0xFF0F172A)]),
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: unlocked
                            ? const Color(0xFF6EE7B7)
                            : (isGrand
                                ? const Color(0xFFFACC15)
                                : Colors.white24),
                        width: isGrand ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          unlocked ? '✅' : reward.emoji,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(width: 6),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mDay == 100
                                  ? 'Day 100 👑'
                                  : (mDay == 50 ? 'Day 50 Midterm' : 'Day $mDay'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 11,
                              ),
                            ),
                            Text(
                              '+${reward.stars}⭐ +${reward.diamonds}💎',
                              style: const TextStyle(
                                color: Color(0xFFFDE68A),
                                fontWeight: FontWeight.w800,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),

          // Phase Filter Bar
          SizedBox(
            height: 42,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              scrollDirection: Axis.horizontal,
              itemCount: 11,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (ctx, i) {
                final selected = _selectedPhase == i;
                return ChoiceChip(
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedPhase = i),
                  selectedColor: const Color(0xFFFFD54F),
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  label: Text(
                    i == 0 ? 'All 100 Days' : 'Days ${(i - 1) * 10 + 1}–${i * 10}',
                    style: TextStyle(
                      color: selected ? const Color(0xFF07122A) : Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 11.5,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),

          // Day 1 -> Day 100 List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
              itemCount: visibleDays.length,
              itemBuilder: (ctx, idx) {
                final item = visibleDays[idx];
                final done = _completedDays.contains(item.day);
                final isCurrent = item.day == currentDay;
                final phaseColor = _phaseColorFor(item.phaseIndex);
                final reward = _rewardForDay(item.day);
                final isGrandMilestone = item.day == 50 || item.day == 100;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: isGrandMilestone
                        ? LinearGradient(
                            colors: item.day == 100
                                ? const [Color(0xFF422006), Color(0xFF713F12)]
                                : const [Color(0xFF3B0764), Color(0xFF581C87)],
                          )
                        : null,
                    color: isGrandMilestone
                        ? null
                        : (isCurrent
                            ? const Color(0xFF1E293B)
                            : const Color(0xFF0F172A)),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: done
                          ? const Color(0xFF10B981)
                          : (isCurrent
                              ? const Color(0xFFFFD54F)
                              : (item.isCheckpoint
                                  ? phaseColor.withValues(alpha: 0.85)
                                  : phaseColor.withValues(alpha: 0.25))),
                      width: isCurrent || done || isGrandMilestone ? 1.8 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => _toggleDayCompleted(item.day),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: done
                                ? const Color(0xFF10B981)
                                : (isCurrent
                                    ? const Color(0xFFFFD54F)
                                    : phaseColor.withValues(alpha: 0.18)),
                            border: Border.all(
                              color: done
                                  ? const Color(0xFF6EE7B7)
                                  : phaseColor.withValues(alpha: 0.65),
                            ),
                          ),
                          child: Center(
                            child: done
                                ? const Icon(Icons.check_rounded,
                                    color: Colors.white, size: 22)
                                : Text(
                                    'D${item.day}',
                                    style: TextStyle(
                                      color: isCurrent
                                          ? const Color(0xFF07122A)
                                          : Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 12,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  margin: const EdgeInsets.only(right: 6),
                                  decoration: BoxDecoration(
                                    color: phaseColor.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '${reward.emoji} +${reward.stars}⭐',
                                    style: TextStyle(
                                      color: phaseColor,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    item.focusTitle,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.dailyMission,
                              style: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFFFD54F),
                          side: const BorderSide(color: Color(0xFFFFD54F)),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          widget.onOpenUnit(item.targetUnitId);
                        },
                        child: Text(
                          'Unit ${item.targetUnitId}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
