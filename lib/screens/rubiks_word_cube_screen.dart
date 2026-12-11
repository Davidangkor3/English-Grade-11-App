import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// All 5 Luxury PRO 3D Rubik's Word Cube Styles (Angkor 24K removed per user spec).
enum RubiksCubeStyle {
  diamond18k,
  ganGold,
  ganUv,
  cyberHolo,
  ivoryGlass,
}

enum RubiksGameMode {
  twistGrammar,
  vocabHunt360,
}

class _CubeStyleSpec {
  final RubiksCubeStyle id;
  final String shortLabel;
  final String badgeTitle;
  final List<Color> shellGradient;
  final Color borderColor;
  final Color canvasGlowColor;
  final Color canvasDeepColor;
  final Color cardBg;
  final Color textColor;
  final Color subTextColor;
  final Color buttonBg;
  final Color buttonBorder;
  final List<Color> ctaGradient;
  final Color ctaTextColor;
  final Color badgeBg;
  final Color badgeText;
  final Color coreColor;
  final Color coreEdgeColor;
  final List<Color> faceColors;
  final List<Color> gemBrightColors;
  final List<Color> gemDarkColors;
  final List<bool> darkTextFaces;
  final double gloss;
  final bool drawCyberGrid;
  final Color highlightRim;
  final bool isDiamondMasterpiece;
  final bool isGanGoldBody;
  final double inset;
  final double bodyRadius;
  final double stickerRadius;

  const _CubeStyleSpec({
    required this.id,
    required this.shortLabel,
    required this.badgeTitle,
    required this.shellGradient,
    required this.borderColor,
    required this.canvasGlowColor,
    required this.canvasDeepColor,
    required this.cardBg,
    required this.textColor,
    required this.subTextColor,
    required this.buttonBg,
    required this.buttonBorder,
    required this.ctaGradient,
    required this.ctaTextColor,
    required this.badgeBg,
    required this.badgeText,
    required this.coreColor,
    required this.coreEdgeColor,
    required this.faceColors,
    this.gemBrightColors = const [],
    this.gemDarkColors = const [],
    required this.darkTextFaces,
    required this.gloss,
    this.drawCyberGrid = false,
    required this.highlightRim,
    this.isDiamondMasterpiece = false,
    this.isGanGoldBody = false,
    this.inset = 0.855,
    this.bodyRadius = 0.14,
    this.stickerRadius = 0.22,
  });
}

const Map<RubiksCubeStyle, _CubeStyleSpec> _kCubeStyles = {
  RubiksCubeStyle.diamond18k: _CubeStyleSpec(
    id: RubiksCubeStyle.diamond18k,
    shortLabel: '💍 Diamond 18K',
    badgeTitle: '💍 PRO • MASTERPIECE 18K DIAMOND',
    shellGradient: [Color(0xFF13110C), Color(0xFF1F190E), Color(0xFF0D0B08)],
    borderColor: Color(0x9EF5D061),
    canvasGlowColor: Color(0x47FFE89E),
    canvasDeepColor: Color(0xF5120E09),
    cardBg: Color(0xD11E180E),
    textColor: Color(0xFFFFFDF5),
    subTextColor: Color(0xFFFDE047),
    buttonBg: Color(0xE0302614),
    buttonBorder: Color(0x7AF5D061),
    ctaGradient: [Color(0xFFFEF08A), Color(0xFFD4AF37), Color(0xFFF59E0B)],
    ctaTextColor: Color(0xFF1A1204),
    badgeBg: Color(0x33F5D061),
    badgeText: Color(0xFFFEF08A),
    coreColor: Color(0xFFD4AF37),
    coreEdgeColor: Color(0xFFFFF3B0),
    faceColors: [
      Color(0xFFF3F6FA), // Top: White Diamonds
      Color(0xFFF5C542), // Bottom: Golden Citrines
      Color(0xFF0D6E43), // Front-Left: Deep Emeralds
      Color(0xFF152C70), // Back: Dark Sapphires
      Color(0xFFA8102A), // Front-Right: Crimson Rubies
      Color(0xFF6D28D9), // Left: Royal Amethysts
    ],
    gemBrightColors: [
      Color(0xFFFFFFFF),
      Color(0xFFFFF4B8),
      Color(0xFF34D399),
      Color(0xFF60A5FA),
      Color(0xFFFB7185),
      Color(0xFFC084FC),
    ],
    gemDarkColors: [
      Color(0xFF94A3B8),
      Color(0xFF9A6700),
      Color(0xFF022C22),
      Color(0xFF091538),
      Color(0xFF4C0519),
      Color(0xFF2E1065),
    ],
    darkTextFaces: [true, true, false, false, false, false],
    gloss: 0.72,
    highlightRim: Color(0xFFFEF08A),
    isDiamondMasterpiece: true,
    inset: 0.76,
    bodyRadius: 0.05,
    stickerRadius: 0.05,
  ),
  RubiksCubeStyle.ganGold: _CubeStyleSpec(
    id: RubiksCubeStyle.ganGold,
    shortLabel: '🏆 GAN Gold',
    badgeTitle: '🏆 PRO • GAN LIMITED GOLD BODY',
    shellGradient: [Color(0xFF1B170D), Color(0xFF261F10), Color(0xFF12100A)],
    borderColor: Color(0x94DAB854),
    canvasGlowColor: Color(0x42DAB854),
    canvasDeepColor: Color(0xF5100E09),
    cardBg: Color(0xD6261F10),
    textColor: Color(0xFFFEFCE8),
    subTextColor: Color(0xFF22C55E),
    buttonBg: Color(0xE6362C15),
    buttonBorder: Color(0x73DAB854),
    ctaGradient: [Color(0xFF18E836), Color(0xFF16A34A)],
    ctaTextColor: Color(0xFF052E16),
    badgeBg: Color(0x38DAB854),
    badgeText: Color(0xFFFDE68A),
    coreColor: Color(0xFFB89535),
    coreEdgeColor: Color(0xFFE8CC70),
    // Exact GAN Limited Gold face layout: Top White, Bottom Yellow, Front-Left Vivid Orange, Front-Right Neon Green
    faceColors: [
      Color(0xFFF8FAFC),
      Color(0xFFFFE600),
      Color(0xFFFF6D00),
      Color(0xFFF21D2F),
      Color(0xFF0AE62A),
      Color(0xFF006CFF),
    ],
    darkTextFaces: [true, true, false, false, true, false],
    gloss: 0.56,
    highlightRim: Color(0xFFFEF08A),
    isGanGoldBody: true,
    inset: 0.79,
    bodyRadius: 0.21,
    stickerRadius: 0.29,
  ),
  RubiksCubeStyle.ganUv: _CubeStyleSpec(
    id: RubiksCubeStyle.ganUv,
    shortLabel: '💎 GAN UV',
    badgeTitle: '💎 PRO • GAN \$100 UV STUDIO',
    shellGradient: [Color(0xFF070C1B), Color(0xFF0F172A)],
    borderColor: Color(0x6138BDF8),
    canvasGlowColor: Color(0x3838BDF8),
    canvasDeepColor: Color(0xF5050914),
    cardBg: Color(0xD90F172A),
    textColor: Color(0xFFF8FAFC),
    subTextColor: Color(0xFF38BDF8),
    buttonBg: Color(0xE61E293B),
    buttonBorder: Color(0x5938BDF8),
    ctaGradient: [Color(0xFF38BDF8), Color(0xFF2563EB)],
    ctaTextColor: Color(0xFFFFFFFF),
    badgeBg: Color(0x2E38BDF8),
    badgeText: Color(0xFF7DD3FC),
    coreColor: Color(0xFF090D16),
    coreEdgeColor: Color(0xFF38BDF8),
    faceColors: [
      Color(0xFFF8FAFC),
      Color(0xFFFACC15),
      Color(0xFF10B981),
      Color(0xFF2563EB),
      Color(0xFFEF4444),
      Color(0xFFF97316),
    ],
    darkTextFaces: [true, true, false, false, false, false],
    gloss: 0.48,
    highlightRim: Color(0xFF38BDF8),
  ),
  RubiksCubeStyle.cyberHolo: _CubeStyleSpec(
    id: RubiksCubeStyle.cyberHolo,
    shortLabel: '⚡ Cyber Holo',
    badgeTitle: '⚡ PRO • CYBER NEON HOLO',
    shellGradient: [Color(0xFF090418), Color(0xFF14082E)],
    borderColor: Color(0x8CE879F9),
    canvasGlowColor: Color(0x3DE879F9),
    canvasDeepColor: Color(0xF7080414),
    cardBg: Color(0xD1180A36),
    textColor: Color(0xFFF5F3FF),
    subTextColor: Color(0xFFE879F9),
    buttonBg: Color(0xC72E1065),
    buttonBorder: Color(0x7AE879F9),
    ctaGradient: [Color(0xFFE879F9), Color(0xFF06B6D4)],
    ctaTextColor: Color(0xFF090418),
    badgeBg: Color(0x38E879F9),
    badgeText: Color(0xFFF0ABFC),
    coreColor: Color(0xFF090418),
    coreEdgeColor: Color(0xFFE879F9),
    faceColors: [
      Color(0xFFE0F2FE),
      Color(0xFFBEF264),
      Color(0xFF2DD4BF),
      Color(0xFF38BDF8),
      Color(0xFFF43F5E),
      Color(0xFFC084FC),
    ],
    darkTextFaces: [true, true, true, false, false, true],
    gloss: 0.58,
    drawCyberGrid: true,
    highlightRim: Color(0xFFE879F9),
  ),
  RubiksCubeStyle.ivoryGlass: _CubeStyleSpec(
    id: RubiksCubeStyle.ivoryGlass,
    shortLabel: '🤍 Ivory Glass',
    badgeTitle: '🤍 PRO • IVORY LIQUID GLASS',
    shellGradient: [Color(0xFFF8FAFC), Color(0xFFE2E8F0)],
    borderColor: Color(0xA694A3B8),
    canvasGlowColor: Color(0xF2FFFFFF),
    canvasDeepColor: Color(0xE0CBD5E1),
    cardBg: Color(0xD1FFFFFF),
    textColor: Color(0xFF0F172A),
    subTextColor: Color(0xFF2563EB),
    buttonBg: Color(0xEBFFFFFF),
    buttonBorder: Color(0x8C94A3B8),
    ctaGradient: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
    ctaTextColor: Color(0xFFFFFFFF),
    badgeBg: Color(0x1F2563EB),
    badgeText: Color(0xFF1D4ED8),
    coreColor: Color(0xFFCBD5E1),
    coreEdgeColor: Color(0xFF64748B),
    faceColors: [
      Color(0xFFFFFFFF),
      Color(0xFFFBBF24),
      Color(0xFF10B981),
      Color(0xFF3B82F6),
      Color(0xFFF43F5E),
      Color(0xFFFB923C),
    ],
    darkTextFaces: [true, true, false, false, false, false],
    gloss: 0.52,
    highlightRim: Color(0xFF1D4ED8),
  ),
};

class _TwistRound {
  final String unit;
  final String clue;
  final List<List<String>> rings;
  final List<String> target;

  const _TwistRound({
    required this.unit,
    required this.clue,
    required this.rings,
    required this.target,
  });
}

class _HuntRound {
  final String unit;
  final String clue;
  final String answer;

  const _HuntRound({
    required this.unit,
    required this.clue,
    required this.answer,
  });
}

const List<_TwistRound> _kTwistRounds = [
  _TwistRound(
    unit: 'UNIT 20 • PRESENT PERFECT',
    clue: '🇰🇭 នាងបានទៅលេងអង្គរវត្តរួចហើយ ("She has visited")',
    rings: [
      ['HE', 'SHE', 'THEY', 'WE'],
      ['HAVE', 'WAS', 'HAS', 'ARE'],
      ['VISIT', 'VISITING', 'GO', 'VISITED'],
    ],
    target: ['SHE', 'HAS', 'VISITED'],
  ),
  _TwistRound(
    unit: 'UNIT 22 • PASSIVE VOICE',
    clue: '🇰🇭 រូបសំណាកត្រូវបានសាងសង់ ("Statue was built")',
    rings: [
      ['BRIDGE', 'STATUE', 'CITY', 'ROAD'],
      ['WERE', 'ARE', 'IS', 'WAS'],
      ['BUILD', 'BUILT', 'BUILDING', 'MADE'],
    ],
    target: ['STATUE', 'WAS', 'BUILT'],
  ),
  _TwistRound(
    unit: 'UNIT 4 • SCHOOL RULES',
    clue: '🇰🇭 អ្នកមិនត្រូវបំពានច្បាប់ទេ ("You mustn\'t cheat")',
    rings: [
      ['THEY', 'I', 'YOU', 'HE'],
      ['CAN', 'MUSTN\'T', 'DOES', 'WILL'],
      ['CHEATED', 'CHEATING', 'CHEAT', 'CHEATS'],
    ],
    target: ['YOU', 'MUSTN\'T', 'CHEAT'],
  ),
  _TwistRound(
    unit: 'UNIT 15 • CONDITIONALS',
    clue: '🇰🇭 ប្រសិនបើនាងខំរៀន ("If she studies")',
    rings: [
      ['UNLESS', 'IF', 'WHEN', 'THOUGH'],
      ['THEY', 'WE', 'SHE', 'YOU'],
      ['STUDY', 'STUDIED', 'STUDYING', 'STUDIES'],
    ],
    target: ['IF', 'SHE', 'STUDIES'],
  ),
  _TwistRound(
    unit: 'UNIT 9 • ENVIRONMENT',
    clue: '🇰🇭 ដើមឈើជួយសម្អាតខ្យល់ ("Trees clean air")',
    rings: [
      ['SMOKE', 'TREES', 'PLASTIC', 'WATER'],
      ['POLLUTE', 'CLEAN', 'BURN', 'WASTE'],
      ['SOIL', 'NOISE', 'AIR', 'TRASH'],
    ],
    target: ['TREES', 'CLEAN', 'AIR'],
  ),
];

const List<_HuntRound> _kHuntRounds = [
  _HuntRound(
    unit: 'UNIT 9 • ENVIRONMENT',
    clue: 'Find English for គ្រោះរាំងស្ងួត (no rain):',
    answer: 'DROUGHT',
  ),
  _HuntRound(
    unit: 'UNIT 23 • WONDERS',
    clue: 'Find the synonym for "Very giant / huge":',
    answer: 'ENORMOUS',
  ),
  _HuntRound(
    unit: 'UNIT 28 • HEALTH',
    clue: 'Find English for សារធាតុចិញ្ចឹម (food energy):',
    answer: 'NUTRIENT',
  ),
  _HuntRound(
    unit: 'UNIT 24 • ANGKOR',
    clue: 'Find the word for "Ancient stone building":',
    answer: 'MONUMENT',
  ),
  _HuntRound(
    unit: 'UNIT 11 • CULTURE',
    clue: 'Find the word for "Traditional cultural practice":',
    answer: 'CUSTOM',
  ),
];

const List<String> _kHuntFaces = [
  'DROUGHT',
  'ENORMOUS',
  'NUTRIENT',
  'MONUMENT',
  'POLLUTE',
  'CUSTOM',
];

class _HitTile {
  final List<Offset> pts;
  final String label;
  final int layerY;
  const _HitTile(this.pts, this.label, this.layerY);
}

class _RippleEffect {
  final Offset pos;
  final double startSec;
  const _RippleEffect(this.pos, this.startSec);
}

/// PRO-Exclusive 5-Style 3D English Word Rubik's Cube with Built-in Cinema Playthrough Tutorials
/// and a strict 10-Star Prize Cap (5 rounds × 2 ★ = 10 ★ Max Prize).
class RubiksWordCubeScreen extends StatefulWidget {
  static const int kMaxPrizeStars = 10;
  static const int kTotalChallengeRounds = 5;

  final String studentName;
  final bool alreadyClaimedPrize;
  final bool showTutorialOnStart;
  final bool isPreviewMode;
  final Future<bool> Function()? onUpgradeToPro;
  final Future<void> Function(String text)? onSpeakText;
  final void Function(String effect)? onPlaySfx;
  final void Function(
    int starsEarned,
    int solvedRounds,
    int totalRounds,
    String styleLabel,
    VoidCallback onResetForAllFiveStyles,
  )? onChallengeCompleted;

  const RubiksWordCubeScreen({
    super.key,
    required this.studentName,
    this.alreadyClaimedPrize = false,
    this.showTutorialOnStart = true,
    this.isPreviewMode = false,
    this.onUpgradeToPro,
    this.onSpeakText,
    this.onPlaySfx,
    this.onChallengeCompleted,
  });

  @override
  State<RubiksWordCubeScreen> createState() => _RubiksWordCubeScreenState();
}

class _RubiksWordCubeScreenState extends State<RubiksWordCubeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ticker;
  late bool _isPreviewLocked = widget.isPreviewMode;
  bool _isUpgradingToPro = false;

  RubiksCubeStyle _activeStyle = RubiksCubeStyle.diamond18k;
  RubiksGameMode _mode = RubiksGameMode.twistGrammar;

  int _starsEarned = 0;
  int _roundIdx = 0;
  bool _challengeCompleted = false;
  final List<int> _ringIdx = [0, 0, 0];

  // 3D camera orientation & direct hand-swipe layer twisting
  double _yaw = -0.62;
  double _pitch = 0.44;
  Offset? _lastPanPos;
  Offset? _panStartPos;
  int? _panStartLayerY;
  bool _swipeTwisted = false;
  bool _panMoved = false;
  bool _isFullscreen = false;

  // Active layer twist animation
  int? _animLayerY;
  int _animLayerDir = 1;
  double _animLayerStartSec = 0;
  double _animLayerProgress = 0;

  // Shared mutable list updated by CustomPainter for tile hit-testing + tutorial targeting
  final List<_HitTile> _hitTiles = [];

  // Cinema Playthrough Tutorial Video state
  bool _tutActive = true;
  RubiksGameMode _tutClip = RubiksGameMode.twistGrammar;
  bool _tutPlaying = true;
  double _tutTime = 0.0;
  double _lastTickSec = 0.0;
  final Set<String> _tutFired = {};
  Offset _ghostPos = const Offset(180, 140);
  String _ghostBadge = 'READ';
  String _tutSubEn =
      'Step 1: Read the Khmer clue → Build "She has visited" on the Front column.';
  String _tutSubKm = '🇰🇭 ជំហានទី ១៖ អានពាក្យគន្លឹះ ហើយតម្រឹមជួរឈរខាងមុខ';
  String? _flashingBtnId;
  final List<_RippleEffect> _ripples = [];

  // Floating toast
  String? _toastMsg;
  bool _toastIsError = false;
  Timer? _toastTimer;

  // GlobalKeys for pixel-exact animated tutorial ghost hand targeting
  final GlobalKey _stageKey = GlobalKey();
  final GlobalKey _canvasKey = GlobalKey();
  final GlobalKey _promptKey = GlobalKey();
  final GlobalKey _btnTopLKey = GlobalKey();
  final GlobalKey _btnMidLKey = GlobalKey();
  final GlobalKey _btnBotRKey = GlobalKey();
  final GlobalKey _btnVerifyKey = GlobalKey();

  static const double _kTwistDemoDur = 12.4;
  static const double _kHuntDemoDur = 11.0;

  double get _currentClipDuration => _tutClip == RubiksGameMode.twistGrammar
      ? _kTwistDemoDur
      : _kHuntDemoDur;

  double get _nowSec => _ticker.lastElapsedDuration != null
      ? _ticker.lastElapsedDuration!.inMicroseconds / 1e6
      : 0.0;

  @override
  void initState() {
    super.initState();
    final startTutorial = widget.showTutorialOnStart || _isPreviewLocked;
    _tutActive = startTutorial;
    _tutPlaying = startTutorial;
    if (_tutActive) {
      _yaw = -0.58;
      _pitch = 0.36;
    }
    _ticker = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..addListener(_onFrameTick);
    _ticker.repeat();
  }

  @override
  void didUpdateWidget(covariant RubiksWordCubeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isPreviewMode != widget.isPreviewMode &&
        !widget.isPreviewMode &&
        _isPreviewLocked) {
      setState(() => _isPreviewLocked = false);
    }
  }

  Future<void> _triggerUpgradeToPro() async {
    if (_isUpgradingToPro) return;
    HapticFeedback.mediumImpact();
    widget.onPlaySfx?.call('tap');
    setState(() => _isUpgradingToPro = true);
    try {
      final ok = await widget.onUpgradeToPro?.call() ?? false;
      if (ok && mounted) {
        widget.onPlaySfx?.call('correct');
        setState(() {
          _isPreviewLocked = false;
          if (_tutActive) {
            _tutActive = false;
            _tutPlaying = false;
            _animLayerY = null;
            _roundIdx = 0;
            _ringIdx[0] = 0;
            _ringIdx[1] = 0;
            _ringIdx[2] = 0;
            _yaw = -0.62;
            _pitch = 0.44;
          }
          _starsEarned = 0;
          _challengeCompleted = false;
        });
        _showToast('👑 PRO Unlocked! Play now & win 10 ★!');
      } else if (widget.onUpgradeToPro == null && mounted) {
        _showToast('👑 Upgrade to PRO to play & win 10 ★!');
      }
    } finally {
      if (mounted) {
        setState(() => _isUpgradingToPro = false);
      }
    }
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _ticker.dispose();
    super.dispose();
  }

  void _onFrameTick() {
    final now = _nowSec;
    final dt = (_lastTickSec == 0.0)
        ? 0.016
        : (now - _lastTickSec).clamp(0.0, 0.05);
    _lastTickSec = now;

    bool needsRebuild = false;

    // Step active magnetic layer twist
    if (_animLayerY != null) {
      _animLayerProgress = ((now - _animLayerStartSec) / 0.185).clamp(0.0, 1.0);
      needsRebuild = true;
      if (_animLayerProgress >= 1.0) {
        final rm = _animLayerY == 1 ? 0 : (_animLayerY == 0 ? 1 : 2);
        _ringIdx[rm] = ((_ringIdx[rm] - _animLayerDir) % 4 + 4) % 4;
        _animLayerY = null;
        _animLayerProgress = 0.0;
      }
    }

    // Expire finished ripples
    if (_ripples.isNotEmpty) {
      _ripples.removeWhere((r) => now - r.startSec > 0.60);
      needsRebuild = true;
    }

    // Step tutorial video timeline
    if (_tutActive && _tutPlaying) {
      _stepTutorial(dt, now);
      needsRebuild = true;
    } else if (_activeStyle == RubiksCubeStyle.diamond18k) {
      // Gentle diamond shimmer animation on Masterpiece 18K style
      needsRebuild = true;
    }

    if (needsRebuild && mounted) {
      setState(() {});
    }
  }

  Offset? _centerRelativeToStage(GlobalKey key) {
    final stageBox =
        _stageKey.currentContext?.findRenderObject() as RenderBox?;
    final itemBox = key.currentContext?.findRenderObject() as RenderBox?;
    if (stageBox == null || itemBox == null || !itemBox.hasSize) return null;
    final globalCenter =
        itemBox.localToGlobal(itemBox.size.center(Offset.zero));
    return stageBox.globalToLocal(globalCenter);
  }

  Offset? _tileCenterInStage(String label) {
    final stageBox =
        _stageKey.currentContext?.findRenderObject() as RenderBox?;
    final canvasBox =
        _canvasKey.currentContext?.findRenderObject() as RenderBox?;
    if (stageBox == null || canvasBox == null) return null;
    for (final h in _hitTiles) {
      if (h.label == label && h.pts.length == 4) {
        final mx =
            (h.pts[0].dx + h.pts[1].dx + h.pts[2].dx + h.pts[3].dx) / 4.0;
        final my =
            (h.pts[0].dy + h.pts[1].dy + h.pts[2].dy + h.pts[3].dy) / 4.0;
        final globalPt = canvasBox.localToGlobal(Offset(mx, my));
        return stageBox.globalToLocal(globalPt);
      }
    }
    return _centerRelativeToStage(_canvasKey);
  }

  void _moveGhostTowards(Offset? target, double speed, String badge) {
    _ghostBadge = badge;
    if (target == null) return;
    _ghostPos = Offset(
      _ghostPos.dx + (target.dx - _ghostPos.dx) * speed,
      _ghostPos.dy + (target.dy - _ghostPos.dy) * speed,
    );
  }

  void _spawnRipple(Offset? pos, double nowSec) {
    if (pos == null) return;
    _ripples.add(_RippleEffect(pos, nowSec));
  }

  void _flashButton(String id) {
    _flashingBtnId = id;
    Future.delayed(const Duration(milliseconds: 340), () {
      if (mounted && _flashingBtnId == id) {
        setState(() => _flashingBtnId = null);
      }
    });
  }

  void _resetTutorialClip(RubiksGameMode clip) {
    _tutClip = clip;
    _tutTime = 0.0;
    _tutFired.clear();
    _tutPlaying = true;
    _animLayerY = null;
    _mode = clip;
    _roundIdx = 0;
    if (clip == RubiksGameMode.twistGrammar) {
      _ringIdx[0] = 0;
      _ringIdx[1] = 0;
      _ringIdx[2] = 0;
      _yaw = -0.58;
      _pitch = 0.36;
    } else {
      _yaw = 0.65;
      _pitch = -0.25;
    }
    setState(() {});
  }

  void _setTutorialActive(bool active, {RubiksGameMode? clip}) {
    _tutActive = active;
    if (active) {
      _isFullscreen = false;
      _resetTutorialClip(clip ?? _mode);
    } else {
      _tutPlaying = false;
      _animLayerY = null;
      _roundIdx = 0;
      _ringIdx[0] = 0;
      _ringIdx[1] = 0;
      _ringIdx[2] = 0;
      _yaw = -0.62;
      _pitch = 0.44;
      setState(() {});
    }
  }

  void _stepTutorial(double dt, double nowSec) {
    final dur = _currentClipDuration;
    _tutTime += dt;
    if (_tutTime >= dur) {
      _resetTutorialClip(_tutClip);
      return;
    }

    if (_tutClip == RubiksGameMode.twistGrammar) {
      // Video 1: Twist Grammar Playthrough
      if (_tutTime < 2.0) {
        _tutSubEn =
            'Step 1: Read the clue → Build "She has visited" on the Front column.';
        _tutSubKm = '🇰🇭 ជំហានទី ១៖ អានពាក្យគន្លឹះ ហើយតម្រឹមជួរឈរខាងមុខ';
        _yaw = -0.58 + math.sin(_tutTime * 1.4) * 0.16;
        _moveGhostTowards(_centerRelativeToStage(_promptKey), 0.15, 'READ');
      } else if (_tutTime < 4.2) {
        _tutSubEn =
            'Step 2: Tap "◀ Top" to twist row 1 until "SHE" turns green!';
        _tutSubKm = '🇰🇭 ជំហានទី ២៖ ចុច "◀ Top" ដើម្បីបង្វិលជួរលើដល់ពាក្យ SHE';
        final pt = _centerRelativeToStage(_btnTopLKey);
        _moveGhostTowards(pt, 0.22, 'TAP');
        if (_tutTime >= 2.75 && !_tutFired.contains('top1')) {
          _tutFired.add('top1');
          _spawnRipple(pt, nowSec);
          _flashButton('topL');
          _turnLayer(1, -1, silentHaptic: true);
        }
      } else if (_tutTime < 6.8) {
        _tutSubEn =
            'Step 3: Tap "◀ Mid" twice to align the middle layer to "HAS"!';
        _tutSubKm = '🇰🇭 ជំហានទី ៣៖ ចុច "◀ Mid" ពីរដងដល់ពាក្យ HAS';
        final pt = _centerRelativeToStage(_btnMidLKey);
        _moveGhostTowards(pt, 0.22, 'TAP ×2');
        if (_tutTime >= 4.85 && !_tutFired.contains('mid1')) {
          _tutFired.add('mid1');
          _spawnRipple(pt, nowSec);
          _flashButton('midL');
          _turnLayer(0, -1, silentHaptic: true);
        }
        if (_tutTime >= 5.75 && !_tutFired.contains('mid2')) {
          _tutFired.add('mid2');
          _spawnRipple(pt, nowSec);
          _flashButton('midL');
          _turnLayer(0, -1, silentHaptic: true);
        }
      } else if (_tutTime < 8.9) {
        _tutSubEn =
            'Step 4: Tap "Bot ▶" to snap the bottom layer to "VISITED"!';
        _tutSubKm =
            '🇰🇭 ជំហានទី ៤៖ ចុច "Bot ▶" ដើម្បីបង្វិលជួរក្រោមដល់ពាក្យ VISITED';
        final pt = _centerRelativeToStage(_btnBotRKey);
        _moveGhostTowards(pt, 0.22, 'TAP');
        if (_tutTime >= 7.50 && !_tutFired.contains('bot1')) {
          _tutFired.add('bot1');
          _spawnRipple(pt, nowSec);
          _flashButton('botR');
          _turnLayer(-1, 1, silentHaptic: true);
        }
      } else {
        _tutSubEn =
            'Step 5: Tap "Lock & Verify" (+2 ★/round) — finish 5 rounds for the 10 ★ Prize!';
        _tutSubKm =
            '🇰🇭 ជំហានទី ៥៖ ចុចផ្ទៀងផ្ទាត់ ឈ្នះ +2 ★ (បញ្ចប់ ៥ ជុំឈ្នះរង្វាន់ 10 ★ លើផ្ទាំងអបអរសាទរ)!';
        final pt = _centerRelativeToStage(_btnVerifyKey);
        _moveGhostTowards(pt, 0.22, 'VERIFY');
        if (_tutTime >= 9.55 && !_tutFired.contains('verify')) {
          _tutFired.add('verify');
          _spawnRipple(pt, nowSec);
          _flashButton('verify');
          widget.onPlaySfx?.call('correct');
          _showToast('🏆 Demo Solved: "SHE HAS VISITED" (+2 ★ • 10 ★ Prize!)');
        }
        if (_tutTime > 9.85) _yaw += dt * 0.78;
      }
    } else {
      // Video 2: 360° Vocab Hunt Playthrough
      if (_tutTime < 2.2) {
        _tutSubEn =
            'Step 1: Read the Vocab Hunt clue ("គ្រោះរាំងស្ងួត" = DROUGHT).';
        _tutSubKm = '🇰🇭 ជំហានទី ១៖ អានសំណួរវាក្យស័ព្ទ (គ្រោះរាំងស្ងួត)';
        _moveGhostTowards(_centerRelativeToStage(_promptKey), 0.16, 'READ');
      } else if (_tutTime < 6.4) {
        _tutSubEn =
            'Step 2: Drag anywhere on the 3D cube to inspect all 6 faces!';
        _tutSubKm = '🇰🇭 ជំហានទី ២៖ អូសលើគូប 3D ដើម្បីបង្វិលមើលគ្រប់ជ្រុងទាំង ៦';
        final p = (_tutTime - 2.2) / 4.2;
        _yaw = 0.65 - p * 1.45;
        _pitch = -0.25 + p * 1.12;
        final canvasBox =
            _canvasKey.currentContext?.findRenderObject() as RenderBox?;
        final stageBox =
            _stageKey.currentContext?.findRenderObject() as RenderBox?;
        if (canvasBox != null && stageBox != null) {
          final localPt = Offset(
            canvasBox.size.width * (0.34 + 0.32 * math.sin(p * math.pi)),
            canvasBox.size.height * (0.48 + 0.14 * p),
          );
          final stagePt =
              stageBox.globalToLocal(canvasBox.localToGlobal(localPt));
          _moveGhostTowards(stagePt, 0.25, 'DRAG 360°');
        }
      } else if (_tutTime < 8.8) {
        _tutSubEn =
            'Step 3: Found "DROUGHT" on top! Tap directly on the tile!';
        _tutSubKm = '🇰🇭 ជំហានទី ៣៖ ឃើញពាក្យ DROUGHT ហើយ! ចុចផ្ទាល់លើផ្ទៃគូប!';
        final tilePt = _tileCenterInStage('DROUGHT');
        _moveGhostTowards(tilePt, 0.24, 'TAP TILE');
        if (_tutTime >= 7.55 && !_tutFired.contains('tapTile')) {
          _tutFired.add('tapTile');
          _spawnRipple(tilePt, nowSec);
          widget.onPlaySfx?.call('correct');
          _showToast('✓ Magnetic Match: DROUGHT! (+2 ★ • 10 ★ Prize!)');
          _turnLayer(0, 1, silentHaptic: true);
        }
      } else {
        _tutSubEn =
            'Step 4: Solve 5 words to unlock your 10 ★ Prize Congratulations Screen!';
        _tutSubKm =
            '🇰🇭 ជំហានទី ៤៖ រកត្រូវ ៥ ពាក្យ ដើម្បីឈ្នះរង្វាន់ 10 ★ លើផ្ទាំងអបអរសាទរ!';
        _yaw += dt * 0.9;
      }
    }
  }

  void _showToast(String msg, {bool isError = false}) {
    _toastTimer?.cancel();
    setState(() {
      _toastMsg = msg;
      _toastIsError = isError;
    });
    _toastTimer = Timer(const Duration(milliseconds: 1850), () {
      if (mounted) {
        setState(() => _toastMsg = null);
      }
    });
  }

  void _turnLayer(int layerY, int dir, {bool silentHaptic = false}) {
    if (_animLayerY != null) return;
    if (!silentHaptic) {
      HapticFeedback.selectionClick();
    }
    widget.onPlaySfx?.call('tap');
    setState(() {
      _animLayerY = layerY;
      _animLayerDir = dir;
      _animLayerStartSec = _nowSec;
      _animLayerProgress = 0.0;
    });
  }

  void _awardSolvedRound(String spokenPhrase) {
    if (_isPreviewLocked) {
      unawaited(_triggerUpgradeToPro());
      return;
    }
    if (_challengeCompleted) return;
    final nextStars =
        (_starsEarned + 2).clamp(0, RubiksWordCubeScreen.kMaxPrizeStars);
    final nextRound = _roundIdx + 1;
    final finishedAll =
        nextRound >= RubiksWordCubeScreen.kTotalChallengeRounds ||
            nextStars >= RubiksWordCubeScreen.kMaxPrizeStars;

    HapticFeedback.mediumImpact();
    widget.onPlaySfx?.call('correct');
    if (spokenPhrase.isNotEmpty) {
      unawaited(widget.onSpeakText?.call(spokenPhrase));
    }

    setState(() {
      _starsEarned = nextStars;
      if (finishedAll) {
        _challengeCompleted = true;
      } else {
        _roundIdx = nextRound;
        _ringIdx[0] = 0;
        _ringIdx[1] = 0;
        _ringIdx[2] = 0;
      }
    });

    if (finishedAll) {
      _showToast('🏆 Challenge Complete! +10 ★ Prize Unlocked!');
      final styleSpec = _kCubeStyles[_activeStyle]!;
      Future.delayed(const Duration(milliseconds: 450), () {
        if (!mounted) return;
        widget.onChallengeCompleted?.call(
          RubiksWordCubeScreen.kMaxPrizeStars,
          RubiksWordCubeScreen.kTotalChallengeRounds,
          RubiksWordCubeScreen.kTotalChallengeRounds,
          styleSpec.shortLabel,
          () {
            if (!mounted) return;
            setState(() {
              _challengeCompleted = false;
              _tutActive = false;
              _tutPlaying = false;
              _roundIdx = 0;
              _ringIdx[0] = 0;
              _ringIdx[1] = 0;
              _ringIdx[2] = 0;
            });
          },
        );
      });
    } else {
      _showToast(
        '✓ "$spokenPhrase" • +2 ★ ($_starsEarned/${RubiksWordCubeScreen.kMaxPrizeStars})',
      );
    }
  }

  void _verifyTwistFrontFace() {
    if (_isPreviewLocked) {
      unawaited(_triggerUpgradeToPro());
      return;
    }
    if (_tutActive) _setTutorialActive(false);
    if (_challengeCompleted) return;
    final r = _kTwistRounds[_roundIdx % _kTwistRounds.length];
    final cur = [
      r.rings[0][((_ringIdx[0] % 4) + 4) % 4],
      r.rings[1][((_ringIdx[1] % 4) + 4) % 4],
      r.rings[2][((_ringIdx[2] % 4) + 4) % 4],
    ];
    if (cur[0] == r.target[0] &&
        cur[1] == r.target[1] &&
        cur[2] == r.target[2]) {
      _awardSolvedRound(cur.join(' '));
    } else {
      HapticFeedback.lightImpact();
      widget.onPlaySfx?.call('wrong');
      _showToast(
        'Twist Top, Mid & Bot layers to align the exact 3 words!',
        isError: true,
      );
    }
  }

  int? _hitLayerAt(Offset localPos) {
    for (int i = _hitTiles.length - 1; i >= 0; i--) {
      if (_pointInQuad(localPos, _hitTiles[i].pts)) {
        return _hitTiles[i].layerY;
      }
    }
    return null;
  }

  void _handleCanvasTap(Offset localPos) {
    if (_tutActive || _challengeCompleted) return;
    if (_mode != RubiksGameMode.vocabHunt360) return;
    for (int i = _hitTiles.length - 1; i >= 0; i--) {
      if (_hitTiles[i].label.isNotEmpty &&
          _pointInQuad(localPos, _hitTiles[i].pts)) {
        if (_isPreviewLocked) {
          _turnLayer(0, 1);
          _showToast('👑 Preview Mode — Unlock PRO to play & win 10 ★!');
          unawaited(_triggerUpgradeToPro());
          return;
        }
        final targetAns = _kHuntRounds[_roundIdx % _kHuntRounds.length].answer;
        if (_hitTiles[i].label == targetAns) {
          _turnLayer(0, 1);
          _awardSolvedRound(targetAns);
        } else {
          HapticFeedback.lightImpact();
          widget.onPlaySfx?.call('wrong');
          _showToast(
            'Not ${_hitTiles[i].label} — keep spinning 360°!',
            isError: true,
          );
        }
        return;
      }
    }
  }

  bool _pointInQuad(Offset p, List<Offset> pts) {
    bool inside = false;
    for (int i = 0, j = pts.length - 1; i < pts.length; j = i++) {
      final xi = pts[i].dx, yi = pts[i].dy;
      final xj = pts[j].dx, yj = pts[j].dy;
      final intersect = ((yi > p.dy) != (yj > p.dy)) &&
          (p.dx < (xj - xi) * (p.dy - yi) / (yj - yi + 1e-6) + xi);
      if (intersect) inside = !inside;
    }
    return inside;
  }

  void _scrubTutorialTo(double fraction) {
    final targetT = fraction.clamp(0.0, 1.0) * _currentClipDuration;
    _resetTutorialClip(_tutClip);
    if (_tutClip == RubiksGameMode.twistGrammar) {
      if (targetT >= 2.75) {
        _tutFired.add('top1');
        _ringIdx[0] = 1;
      }
      if (targetT >= 4.85) {
        _tutFired.add('mid1');
        _ringIdx[1] = 1;
      }
      if (targetT >= 5.75) {
        _tutFired.add('mid2');
        _ringIdx[1] = 2;
      }
      if (targetT >= 7.50) {
        _tutFired.add('bot1');
        _ringIdx[2] = 3;
      }
      if (targetT >= 9.55) {
        _tutFired.add('verify');
      }
    } else {
      if (targetT >= 7.55) {
        _tutFired.add('tapTile');
      }
    }
    setState(() => _tutTime = targetT);
  }

  String _formatClock(double sec) {
    final s = sec.floor().clamp(0, 59);
    return '0:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final s = _kCubeStyles[_activeStyle]!;
    final isIvory = _activeStyle == RubiksCubeStyle.ivoryGlass;
    final isWide = MediaQuery.sizeOf(context).width >= 740;
    final roundTwist = _kTwistRounds[_roundIdx % _kTwistRounds.length];
    final roundHunt = _kHuntRounds[_roundIdx % _kHuntRounds.length];

    return Scaffold(
      backgroundColor: s.shellGradient.first,
      appBar: AppBar(
        backgroundColor: isIvory ? const Color(0xFFF1F5F9) : const Color(0xFF0A0E1A),
        foregroundColor: s.textColor,
        elevation: 0,
        titleSpacing: 8,
        title: Row(
          children: [
            const Text('👑 ', style: TextStyle(fontSize: 18)),
            Expanded(
              child: Text(
                '3D Rubik\'s Word Cube',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16.5,
                  color: s.textColor,
                ),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: TextButton.icon(
              onPressed: () => _setTutorialActive(!_tutActive, clip: _mode),
              style: TextButton.styleFrom(
                backgroundColor: _tutActive ? s.ctaGradient.first : s.buttonBg,
                foregroundColor: _tutActive ? s.ctaTextColor : s.textColor,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: s.borderColor),
                ),
              ),
              icon: Icon(
                _tutActive
                    ? Icons.ondemand_video_rounded
                    : Icons.play_circle_fill_rounded,
                size: 16,
              ),
              label: Text(
                _tutActive ? 'Watching Demo' : 'Tutorial',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _isPreviewLocked
                ? InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: _triggerUpgradeToPro,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFEF08A), Color(0xFFF59E0B)],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFFFFFBEB),
                          width: 1.1,
                        ),
                      ),
                      child: const Text(
                        '👑 Unlock',
                        style: TextStyle(
                          color: Color(0xFF1A1204),
                          fontWeight: FontWeight.w900,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: s.cardBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: s.borderColor),
                    ),
                    child: Text(
                      '🏆 ★ $_starsEarned / ${RubiksWordCubeScreen.kMaxPrizeStars}',
                      style: TextStyle(
                        color: s.subTextColor,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: _isPreviewLocked
          ? _buildBottomUnlockProBar(s, isIvory)
          : null,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: s.shellGradient,
          ),
        ),
        child: SafeArea(
          top: false,
          bottom: !_isPreviewLocked,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_isPreviewLocked && !_isFullscreen) ...[
                      _buildPreviewShowcaseBanner(s, isIvory),
                      const SizedBox(height: 8),
                    ],
                    // 5 Luxury PRO Style Switcher Bar
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: RubiksCubeStyle.values.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 7),
                        itemBuilder: (_, idx) {
                          final styleEnum = RubiksCubeStyle.values[idx];
                          final spec = _kCubeStyles[styleEnum]!;
                          final selected = styleEnum == _activeStyle;
                          return InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              widget.onPlaySfx?.call('tap');
                              setState(() => _activeStyle = styleEnum);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                gradient: selected
                                    ? LinearGradient(colors: spec.ctaGradient)
                                    : null,
                                color: selected ? null : s.cardBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: selected
                                      ? spec.highlightRim
                                      : s.borderColor.withValues(alpha: 0.55),
                                  width: selected ? 1.5 : 1.0,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  spec.shortLabel,
                                  style: TextStyle(
                                    color: selected
                                        ? spec.ctaTextColor
                                        : s.textColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Main Interactive Stage (Wrapped in Stack for Animated Tutorial Hand & Ripples!)
                    Container(
                      key: _stageKey,
                      decoration: BoxDecoration(
                        color: s.cardBg.withValues(alpha: isIvory ? 0.55 : 0.45),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: s.borderColor, width: 1.3),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Top Mode & Prize Status Strip
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: s.badgeBg,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      s.badgeTitle,
                                      style: TextStyle(
                                        color: s.badgeText,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: s.borderColor),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _buildModeTab(
                                          s,
                                          isIvory,
                                          label: 'Twist Grammar',
                                          selected: _mode ==
                                              RubiksGameMode.twistGrammar,
                                          onTap: () {
                                            if (_tutActive) {
                                              _resetTutorialClip(
                                                RubiksGameMode.twistGrammar,
                                              );
                                            } else {
                                              setState(() {
                                                _mode =
                                                    RubiksGameMode.twistGrammar;
                                                _yaw = -0.62;
                                                _pitch = 0.44;
                                              });
                                            }
                                          },
                                        ),
                                        _buildModeTab(
                                          s,
                                          isIvory,
                                          label: '360° Vocab',
                                          selected: _mode ==
                                              RubiksGameMode.vocabHunt360,
                                          onTap: () {
                                            if (_tutActive) {
                                              _resetTutorialClip(
                                                RubiksGameMode.vocabHunt360,
                                              );
                                            } else {
                                              setState(() {
                                                _mode =
                                                    RubiksGameMode.vocabHunt360;
                                              });
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // Split, Stacked, or Fullscreen 3D Cube Viewport + Controls
                              if (_isFullscreen) ...[
                                _build3DCubeViewport(
                                  s,
                                  math.max(
                                    _isPreviewLocked ? 380.0 : 440.0,
                                    MediaQuery.sizeOf(context).height -
                                        (_isPreviewLocked ? 310 : 230),
                                  ),
                                  roundTwist: roundTwist,
                                  roundHunt: roundHunt,
                                  isIvory: isIvory,
                                ),
                              ] else if (isWide)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 7,
                                      child: _build3DCubeViewport(
                                        s,
                                        360,
                                        roundTwist: roundTwist,
                                        roundHunt: roundHunt,
                                        isIvory: isIvory,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      flex: 5,
                                      child: _buildControlsColumn(
                                        s,
                                        isIvory,
                                        roundTwist,
                                        roundHunt,
                                      ),
                                    ),
                                  ],
                                )
                              else ...[
                                _build3DCubeViewport(
                                  s,
                                  315,
                                  roundTwist: roundTwist,
                                  roundHunt: roundHunt,
                                  isIvory: isIvory,
                                ),
                                const SizedBox(height: 10),
                                _buildControlsColumn(
                                  s,
                                  isIvory,
                                  roundTwist,
                                  roundHunt,
                                ),
                              ],
                            ],
                          ),

                          // Expanding Tap Ripples during Playthrough Tutorial
                          if (_tutActive)
                            ..._ripples.map((r) {
                              final t = ((_nowSec - r.startSec) / 0.58)
                                  .clamp(0.0, 1.0);
                              final size = 24.0 + t * 52.0;
                              return Positioned(
                                left: r.pos.dx - size / 2,
                                top: r.pos.dy - size / 2,
                                child: IgnorePointer(
                                  child: Container(
                                    width: size,
                                    height: size,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: const Color(0xFFFDE047)
                                          .withValues(alpha: (1 - t) * 0.35),
                                      border: Border.all(
                                        color: const Color(0xFFFEF08A)
                                            .withValues(alpha: 1 - t),
                                        width: 2.2,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),

                          // Live Animated Glowing Tutorial Hand Cursor
                          if (_tutActive)
                            Positioned(
                              left: _ghostPos.dx - 16,
                              top: _ghostPos.dy - 14,
                              child: IgnorePointer(
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: const Color(0xFFFDE047)
                                            .withValues(alpha: 0.32),
                                        border: Border.all(
                                          color: const Color(0xFFFEF08A),
                                          width: 2,
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0xCCFDE047),
                                            blurRadius: 14,
                                          ),
                                        ],
                                      ),
                                      child: const Center(
                                        child: Text(
                                          '👆',
                                          style: TextStyle(fontSize: 18),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: -16,
                                      left: 24,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFDE047),
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        child: Text(
                                          _ghostBadge,
                                          style: const TextStyle(
                                            color: Color(0xFF0F172A),
                                            fontSize: 9,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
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
        ),
      ),
    );
  }

  Widget _buildModeTab(
    _CubeStyleSpec s,
    bool isIvory, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        color: selected ? s.subTextColor : Colors.transparent,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w900,
            color: selected
                ? (isIvory ? Colors.white : const Color(0xFF090D16))
                : s.textColor,
          ),
        ),
      ),
    );
  }

  Widget _build3DCubeViewport(
    _CubeStyleSpec s,
    double height, {
    required _TwistRound roundTwist,
    required _HuntRound roundHunt,
    required bool isIvory,
  }) {
    final pct = (_tutTime / _currentClipDuration).clamp(0.0, 1.0);
    return Container(
      key: _canvasKey,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: s.borderColor),
        gradient: RadialGradient(
          center: const Alignment(0, -0.1),
          radius: 0.85,
          colors: [s.canvasGlowColor, s.canvasDeepColor],
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (details) {
                if (_tutActive) return;
                _panStartPos = details.localPosition;
                _lastPanPos = details.localPosition;
                _panStartLayerY = _hitLayerAt(details.localPosition);
                _swipeTwisted = false;
                _panMoved = false;
              },
              onPanUpdate: (details) {
                if (_tutActive || _lastPanPos == null) return;
                final delta = details.localPosition - _lastPanPos!;
                if (delta.distance > 3) _panMoved = true;

                // Direct hand-swipe layer twist when swiping horizontally on any cube row!
                if (_mode == RubiksGameMode.twistGrammar &&
                    _panStartLayerY != null &&
                    !_swipeTwisted &&
                    _panStartPos != null) {
                  final total = details.localPosition - _panStartPos!;
                  if (total.dx.abs() >= 24 &&
                      total.dx.abs() > total.dy.abs() * 1.15) {
                    _swipeTwisted = true;
                    _turnLayer(_panStartLayerY!, total.dx > 0 ? 1 : -1);
                    _lastPanPos = details.localPosition;
                    return;
                  }
                  if (total.dy.abs() < 16 && total.dx.abs() < 24) {
                    _lastPanPos = details.localPosition;
                    return;
                  }
                }

                if (!_swipeTwisted) {
                  setState(() {
                    _yaw += delta.dx * 0.011;
                    _pitch = (_pitch - delta.dy * 0.011).clamp(-1.25, 1.25);
                  });
                }
                _lastPanPos = details.localPosition;
              },
              onPanEnd: (_) {
                _panStartPos = null;
                _panStartLayerY = null;
                _swipeTwisted = false;
              },
              onTapUp: (details) {
                if (!_panMoved) {
                  _handleCanvasTap(details.localPosition);
                }
              },
              child: CustomPaint(
                painter: _RubiksCubePainter(
                  style: s,
                  mode: _mode,
                  roundIdx: _roundIdx,
                  ringIdx: List<int>.from(_ringIdx),
                  yaw: _yaw,
                  pitch: _pitch,
                  animLayerY: _animLayerY,
                  animLayerDir: _animLayerDir,
                  animLayerProgress: _animLayerProgress,
                  shimmerTime: _nowSec,
                  compactForTutorial: _tutActive,
                  hitTilesOut: _hitTiles,
                ),
              ),
            ),
          ),

          // Normal Play Hint Pill + Fullscreen Toggle
          if (!_tutActive)
            Positioned(
              top: 8,
              left: 8,
              right: 8,
              child: Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: s.cardBg.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: s.borderColor),
                    ),
                    child: Text(
                      _mode == RubiksGameMode.twistGrammar
                          ? '👆 Swipe rows to twist • Drag outside to spin'
                          : '👆 Drag 360° • Tap matching word',
                      style: TextStyle(
                        color: s.textColor,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    borderRadius: BorderRadius.circular(9),
                    onTap: () => setState(() => _isFullscreen = !_isFullscreen),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: s.cardBg.withValues(alpha: 0.90),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: s.borderColor),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _isFullscreen
                                ? Icons.fullscreen_exit_rounded
                                : Icons.fullscreen_rounded,
                            size: 15,
                            color: s.subTextColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _isFullscreen ? 'Exit' : 'Full',
                            style: TextStyle(
                              color: s.textColor,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Floating Prompt + Verify Pill in Fullscreen Hand-Swipe Mode!
          if (!_tutActive && _isFullscreen)
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: s.cardBg.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: s.borderColor),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _mode == RubiksGameMode.twistGrammar
                          ? '${roundTwist.unit}  •  ${roundTwist.clue}'
                          : '${roundHunt.unit}  •  ${roundHunt.clue}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: s.subTextColor,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (_mode == RubiksGameMode.twistGrammar) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          for (int i = 0; i < 3; i++)
                            Expanded(
                              child: Container(
                                margin: const EdgeInsets.only(right: 5),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 5, horizontal: 4),
                                decoration: BoxDecoration(
                                  color: roundTwist.rings[i]
                                              [((_ringIdx[i] % 4) + 4) % 4] ==
                                          roundTwist.target[i]
                                      ? const Color(0xFF10B981)
                                          .withValues(alpha: 0.28)
                                      : s.buttonBg,
                                  borderRadius: BorderRadius.circular(7),
                                  border: Border.all(
                                    color: roundTwist.rings[i]
                                                [((_ringIdx[i] % 4) + 4) % 4] ==
                                            roundTwist.target[i]
                                        ? const Color(0xFF10B981)
                                        : s.buttonBorder,
                                  ),
                                ),
                                child: Text(
                                  roundTwist.rings[i]
                                      [((_ringIdx[i] % 4) + 4) % 4],
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: s.textColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          FilledButton(
                            onPressed: _verifyTwistFrontFace,
                            style: FilledButton.styleFrom(
                              backgroundColor: _isPreviewLocked
                                  ? const Color(0xFFFBBF24)
                                  : s.ctaGradient.first,
                              foregroundColor: _isPreviewLocked
                                  ? const Color(0xFF1A1204)
                                  : s.ctaTextColor,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9),
                              ),
                            ),
                            child: Text(
                              _isPreviewLocked ? '👑 Unlock PRO' : '✓ Verify',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),

          // Top Cinema Playthrough Video Bar
          if (_tutActive)
            Positioned(
              top: 8,
              left: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: const Color(0xFFFDE047).withValues(alpha: 0.50),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEF4444),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    _buildClipChip(
                      label: '▶ 1. Twist',
                      active: _tutClip == RubiksGameMode.twistGrammar,
                      onTap: () =>
                          _resetTutorialClip(RubiksGameMode.twistGrammar),
                    ),
                    const SizedBox(width: 5),
                    _buildClipChip(
                      label: '▶ 2. 360°',
                      active: _tutClip == RubiksGameMode.vocabHunt360,
                      onTap: () =>
                          _resetTutorialClip(RubiksGameMode.vocabHunt360),
                    ),
                    const Spacer(),
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => _setTutorialActive(false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF34D399),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _isPreviewLocked ? '🖐️ Try 3D' : '🎮 Play Now',
                          style: const TextStyle(
                            color: Color(0xFF022C22),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Bottom Cinema Video Subtitles + Scrub Bar
          if (_tutActive)
            Positioned(
              left: 8,
              right: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.82),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.18),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _tutSubEn,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFFEF08A),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _tutSubKm,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        InkWell(
                          onTap: () =>
                              setState(() => _tutPlaying = !_tutPlaying),
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Icon(
                              _tutPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: () => _resetTutorialClip(_tutClip),
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(
                              Icons.replay_rounded,
                              size: 15,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (_, bc) => GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTapDown: (d) => _scrubTutorialTo(
                                d.localPosition.dx /
                                    math.max(1.0, bc.maxWidth),
                              ),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 6),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: Container(
                                    height: 6,
                                    color:
                                        Colors.white.withValues(alpha: 0.22),
                                    child: FractionallySizedBox(
                                      alignment: Alignment.centerLeft,
                                      widthFactor: pct,
                                      child: Container(
                                        decoration: const BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Color(0xFFFDE047),
                                              Color(0xFF34D399),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${_formatClock(_tutTime)} / ${_formatClock(_currentClipDuration)}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

          // Live Feedback Toast Pill
          if (_toastMsg != null)
            Positioned(
              top: _tutActive ? 48 : 12,
              left: 14,
              right: 14,
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _toastIsError
                        ? const Color(0xFFF43F5E)
                        : const Color(0xFF10B981),
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: const [
                      BoxShadow(color: Color(0x66000000), blurRadius: 10),
                    ],
                  ),
                  child: Text(
                    _toastMsg!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color:
                          _toastIsError ? Colors.white : const Color(0xFF022C22),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildClipChip({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(7),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
        decoration: BoxDecoration(
          color: active
              ? const Color(0xFFFBBF24)
              : Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? const Color(0xFF0F172A) : Colors.white,
            fontSize: 10.5,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  Widget _buildControlsColumn(
    _CubeStyleSpec s,
    bool isIvory,
    _TwistRound roundTwist,
    _HuntRound roundHunt,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Prize Cap Banner (or PRO Preview Banner when locked)
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _isPreviewLocked ? _triggerUpgradeToPro : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: _isPreviewLocked
                  ? (isIvory
                      ? const Color(0xFFFFFBEB)
                      : const Color(0x47F59E0B))
                  : s.badgeBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _isPreviewLocked
                    ? const Color(0xFFF59E0B)
                    : s.borderColor,
              ),
            ),
            child: Row(
              children: [
                Text(
                  _isPreviewLocked ? '👑' : '🏆',
                  style: const TextStyle(fontSize: 15),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    _isPreviewLocked
                        ? 'PRO Preview • Try all 5 styles & swipe layers freely! Unlock PRO to score & win 10 ★!'
                        : (widget.alreadyClaimedPrize
                            ? '10 ★ PRO Prize already claimed — Practice Mode active!'
                            : 'Complete 5 rounds (+2 ★ each) to claim the 10 ★ Prize!'),
                    style: TextStyle(
                      color: _isPreviewLocked
                          ? (isIvory
                              ? const Color(0xFF92400E)
                              : const Color(0xFFFEF08A))
                          : s.badgeText,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Challenge Prompt Card
        Container(
          key: _promptKey,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: s.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: s.borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _mode == RubiksGameMode.twistGrammar
                          ? roundTwist.unit
                          : roundHunt.unit,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: s.textColor.withValues(alpha: 0.72),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  Text(
                    '${(_roundIdx % RubiksWordCubeScreen.kTotalChallengeRounds) + 1} / ${RubiksWordCubeScreen.kTotalChallengeRounds}',
                    style: TextStyle(
                      color: s.subTextColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                _mode == RubiksGameMode.twistGrammar
                    ? 'Twist the 3 magnetic layers to align the Front column:'
                    : roundHunt.clue,
                style: TextStyle(
                  color: s.textColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _mode == RubiksGameMode.twistGrammar
                    ? roundTwist.clue
                    : 'Drag the 3D cube 360° & tap directly on the matching English word tile!',
                style: TextStyle(
                  color: s.subTextColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (_mode == RubiksGameMode.twistGrammar) ...[
                const SizedBox(height: 8),
                Row(
                  children: List.generate(3, (i) {
                    final word =
                        roundTwist.rings[i][((_ringIdx[i] % 4) + 4) % 4];
                    final ok = word == roundTwist.target[i];
                    return Expanded(
                      child: Container(
                        margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: ok
                              ? const Color(0xFF10B981).withValues(alpha: 0.28)
                              : s.buttonBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: ok
                                ? const Color(0xFF10B981)
                                : s.buttonBorder,
                            width: 1.4,
                          ),
                        ),
                        child: Text(
                          word,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: ok
                                ? (isIvory
                                    ? const Color(0xFF065F46)
                                    : const Color(0xFF6EE7B7))
                                : s.textColor,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Mode Controls
        if (_mode == RubiksGameMode.twistGrammar) ...[
          Row(
            children: [
              Expanded(
                child: _buildLayerBtn(
                  s,
                  key: _btnTopLKey,
                  label: '◀ Top',
                  flashing: _flashingBtnId == 'topL',
                  onTap: () {
                    if (_tutActive) _setTutorialActive(false);
                    _turnLayer(1, -1);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildLayerBtn(
                  s,
                  label: 'Top ▶',
                  onTap: () {
                    if (_tutActive) _setTutorialActive(false);
                    _turnLayer(1, 1);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: _buildLayerBtn(
                  s,
                  key: _btnMidLKey,
                  label: '◀ Mid',
                  flashing: _flashingBtnId == 'midL',
                  onTap: () {
                    if (_tutActive) _setTutorialActive(false);
                    _turnLayer(0, -1);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildLayerBtn(
                  s,
                  label: 'Mid ▶',
                  onTap: () {
                    if (_tutActive) _setTutorialActive(false);
                    _turnLayer(0, 1);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: _buildLayerBtn(
                  s,
                  label: '◀ Bot',
                  onTap: () {
                    if (_tutActive) _setTutorialActive(false);
                    _turnLayer(-1, -1);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildLayerBtn(
                  s,
                  key: _btnBotRKey,
                  label: 'Bot ▶',
                  flashing: _flashingBtnId == 'botR',
                  onTap: () {
                    if (_tutActive) _setTutorialActive(false);
                    _turnLayer(-1, 1);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          InkWell(
            key: _btnVerifyKey,
            borderRadius: BorderRadius.circular(13),
            onTap: _verifyTwistFrontFace,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _isPreviewLocked
                      ? const [
                          Color(0xFFFEF08A),
                          Color(0xFFFBBF24),
                          Color(0xFFF59E0B),
                        ]
                      : s.ctaGradient,
                ),
                borderRadius: BorderRadius.circular(13),
                boxShadow: _flashingBtnId == 'verify'
                    ? const [
                        BoxShadow(
                          color: Color(0xCCFEF08A),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: Text(
                _isPreviewLocked
                    ? '👑 Unlock PRO • Verify & Win 10 ★'
                    : '✓ Lock & Verify Front Face',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _isPreviewLocked
                      ? const Color(0xFF1A1204)
                      : s.ctaTextColor,
                  fontWeight: FontWeight.w900,
                  fontSize: 13.5,
                ),
              ),
            ),
          ),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: s.cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: s.borderColor),
            ),
            child: Text(
              _isPreviewLocked
                  ? 'Drag the 3D cube 360° to inspect all 6 faces freely! Unlock PRO to submit answers & win the 10 ★ Prize!'
                  : 'Drag the 3D cube 360° to inspect all 6 faces, then tap directly on the matching English word tile to win +2 ★!',
              style: TextStyle(
                color: s.textColor,
                fontSize: 12,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildLayerBtn(
            s,
            label: '↻ Auto-Spin Cube Angle',
            onTap: () {
              if (_tutActive) _setTutorialActive(false);
              setState(() => _yaw += 0.95);
              _turnLayer(1, 1);
            },
          ),
          if (_isPreviewLocked) ...[
            const SizedBox(height: 10),
            InkWell(
              borderRadius: BorderRadius.circular(13),
              onTap: _triggerUpgradeToPro,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 10,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFFEF08A),
                      Color(0xFFFBBF24),
                      Color(0xFFF59E0B),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Text(
                  '👑 Unlock PRO to Play Challenge',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF1A1204),
                    fontWeight: FontWeight.w900,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildLayerBtn(
    _CubeStyleSpec s, {
    Key? key,
    required String label,
    bool flashing = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: s.buttonBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: flashing ? const Color(0xFFFEF08A) : s.buttonBorder,
            width: flashing ? 2.2 : 1.1,
          ),
          boxShadow: flashing
              ? const [
                  BoxShadow(color: Color(0xAAFEF08A), blurRadius: 12),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: s.textColor,
            fontSize: 12.5,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewShowcaseBanner(_CubeStyleSpec s, bool isIvory) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: isIvory ? const Color(0xFFFFFBEB) : const Color(0xEB221807),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isIvory ? const Color(0xFFF59E0B) : const Color(0xCCFACC15),
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withValues(alpha: isIvory ? 0.14 : 0.20),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFEF08A), Color(0xFFF59E0B)],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              '✨ PREVIEW',
              style: TextStyle(
                color: Color(0xFF1A1204),
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.4,
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Watch both tutorial videos, switch all 5 3D styles & swipe the cube!',
                  style: TextStyle(
                    color: isIvory
                        ? const Color(0xFF0F172A)
                        : const Color(0xFFFFFDF5),
                    fontSize: 11.8,
                    fontWeight: FontWeight.w900,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '🇰🇭 សាកល្បងមើលវីដេអូបង្រៀន គ្រប់ម៉ូដ 3D ទាំង ៥ និងបង្វិលគូបដោយសេរី!',
                  style: TextStyle(
                    color: isIvory
                        ? const Color(0xFF92400E)
                        : const Color(0xFFFEF08A),
                    fontSize: 10.8,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomUnlockProBar(_CubeStyleSpec s, bool isIvory) {
    return Container(
      decoration: BoxDecoration(
        color: isIvory
            ? Colors.white.withValues(alpha: 0.96)
            : const Color(0xF7110D06),
        border: Border(
          top: BorderSide(
            color: isIvory ? const Color(0xFFF59E0B) : const Color(0xB8F5D061),
            width: 1.4,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isIvory ? 0.10 : 0.45),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
          child: Center(
            heightFactor: 1.0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _isUpgradingToPro ? null : _triggerUpgradeToPro,
                  child: Ink(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFFEF08A),
                          Color(0xFFFBBF24),
                          Color(0xFFF59E0B),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xFFFFFBEB),
                        width: 1.2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x66F59E0B),
                          blurRadius: 14,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (_isUpgradingToPro) ...[
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Color(0xFF1A1204),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        const Flexible(
                          child: Text(
                            '👑 Unlock PRO to Play & Win 10 ★ • ដំឡើងទៅ PRO ដើម្បីលេង',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF1A1204),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w900,
                              height: 1.25,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Vec3 {
  final double x, y, z;
  const _Vec3(this.x, this.y, this.z);
}

class _FaceDef {
  final int idx;
  final _Vec3 n, u, v;
  const _FaceDef(this.idx, this.n, this.u, this.v);
}

class _ProjectedQuad {
  final List<Offset> pts;
  final List<Offset>? circlePts;
  final double depth;
  final bool sticker;
  final Color fill;
  final Color stroke;
  final int fIdx;
  final int x, y, z;
  final double light;
  final double spec;
  final String label;
  final bool centerTile;
  final bool darkText;
  final bool hl;

  const _ProjectedQuad({
    required this.pts,
    this.circlePts,
    required this.depth,
    required this.sticker,
    required this.fill,
    required this.stroke,
    required this.fIdx,
    required this.x,
    required this.y,
    required this.z,
    required this.light,
    required this.spec,
    required this.label,
    required this.centerTile,
    required this.darkText,
    required this.hl,
  });
}

class _SparklePt {
  final Offset pos;
  final double size;
  final double alpha;
  const _SparklePt(this.pos, this.size, this.alpha);
}

class _RubiksCubePainter extends CustomPainter {
  final _CubeStyleSpec style;
  final RubiksGameMode mode;
  final int roundIdx;
  final List<int> ringIdx;
  final double yaw;
  final double pitch;
  final int? animLayerY;
  final int animLayerDir;
  final double animLayerProgress;
  final double shimmerTime;
  final bool compactForTutorial;
  final List<_HitTile> hitTilesOut;

  _RubiksCubePainter({
    required this.style,
    required this.mode,
    required this.roundIdx,
    required this.ringIdx,
    required this.yaw,
    required this.pitch,
    required this.animLayerY,
    required this.animLayerDir,
    required this.animLayerProgress,
    required this.shimmerTime,
    required this.compactForTutorial,
    required this.hitTilesOut,
  });

  static const List<_FaceDef> _kFaces = [
    _FaceDef(0, _Vec3(0, 1, 0), _Vec3(1, 0, 0), _Vec3(0, 0, -1)),
    _FaceDef(1, _Vec3(0, -1, 0), _Vec3(1, 0, 0), _Vec3(0, 0, 1)),
    _FaceDef(2, _Vec3(0, 0, 1), _Vec3(1, 0, 0), _Vec3(0, 1, 0)),
    _FaceDef(3, _Vec3(0, 0, -1), _Vec3(-1, 0, 0), _Vec3(0, 1, 0)),
    _FaceDef(4, _Vec3(1, 0, 0), _Vec3(0, 0, -1), _Vec3(0, 1, 0)),
    _FaceDef(5, _Vec3(-1, 0, 0), _Vec3(0, 0, 1), _Vec3(0, 1, 0)),
  ];

  _Vec3 _rotY(_Vec3 p, double a) {
    final c = math.cos(a), s = math.sin(a);
    return _Vec3(p.x * c + p.z * s, p.y, -p.x * s + p.z * c);
  }

  _Vec3 _toCam(_Vec3 p) {
    final cy = math.cos(yaw), sy = math.sin(yaw);
    final x1 = p.x * cy + p.z * sy;
    final z1 = -p.x * sy + p.z * cy;
    final cp = math.cos(pitch), sp = math.sin(pitch);
    return _Vec3(x1, p.y * cp - z1 * sp, p.y * sp + z1 * cp);
  }

  Offset _bilerp(List<Offset> pts, double u, double v) {
    final topX = pts[0].dx + (pts[1].dx - pts[0].dx) * u;
    final topY = pts[0].dy + (pts[1].dy - pts[0].dy) * u;
    final botX = pts[3].dx + (pts[2].dx - pts[3].dx) * u;
    final botY = pts[3].dy + (pts[2].dy - pts[3].dy) * u;
    return Offset(topX + (botX - topX) * v, topY + (botY - topY) * v);
  }

  Path _roundedQuadPath(List<Offset> pts, double r) {
    final path = Path();
    for (int i = 0; i < 4; i++) {
      final prev = pts[(i + 3) % 4];
      final cur = pts[i];
      final nxt = pts[(i + 1) % 4];
      final p1 = Offset(cur.dx + (prev.dx - cur.dx) * r,
          cur.dy + (prev.dy - cur.dy) * r);
      final p2 = Offset(cur.dx + (nxt.dx - cur.dx) * r,
          cur.dy + (nxt.dy - cur.dy) * r);
      if (i == 0) {
        path.moveTo(p1.dx, p1.dy);
      } else {
        path.lineTo(p1.dx, p1.dy);
      }
      path.quadraticBezierTo(cur.dx, cur.dy, p2.dx, p2.dy);
    }
    path.close();
    return path;
  }

  Path _polyPath(List<Offset> pts) {
    final path = Path()..moveTo(pts[0].dx, pts[0].dy);
    for (int i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }
    path.close();
    return path;
  }

  Color _shade(Color c, double f) {
    final r = ((c.r * 255.0) * f).round().clamp(0, 255);
    final g = ((c.g * 255.0) * f).round().clamp(0, 255);
    final b = ((c.b * 255.0) * f).round().clamp(0, 255);
    return Color.fromARGB(255, r, g, b);
  }

  bool _isFaceCenter(int cx, int cy, int cz, int fIdx) {
    if (fIdx == 0 || fIdx == 1) return cx == 0 && cz == 0;
    if (fIdx == 2 || fIdx == 3) return cx == 0 && cy == 0;
    return cy == 0 && cz == 0;
  }

  String _getLabel(int cx, int cy, int cz, int fIdx) {
    if (mode == RubiksGameMode.twistGrammar) {
      final r = _kTwistRounds[roundIdx % _kTwistRounds.length];
      final rowMap = cy == 1 ? 0 : (cy == 0 ? 1 : 2);
      const sideMap = {2: 0, 4: 1, 3: 2, 5: 3};
      final side = sideMap[fIdx];
      if (side != null) {
        final midCol = (fIdx == 2 || fIdx == 3) ? cx == 0 : cz == 0;
        if (midCol) {
          return r.rings[rowMap][((ringIdx[rowMap] + side) % 4 + 4) % 4];
        }
      }
      if (fIdx == 0 && cx == 0 && cz == 0) return 'G11';
      return '';
    } else {
      return _isFaceCenter(cx, cy, cz, fIdx) ? _kHuntFaces[fIdx] : '';
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Cyber Holo synthwave perspective floor grid
    if (style.drawCyberGrid) {
      final gridPaint = Paint()
        ..color = const Color(0xFFE879F9).withValues(alpha: 0.16)
        ..strokeWidth = 1.0;
      for (double gy = h * 0.58; gy <= h; gy += 18) {
        canvas.drawLine(Offset(0, gy), Offset(w, gy), gridPaint);
      }
      for (double gx = -w; gx <= w * 2; gx += 48) {
        canvas.drawLine(Offset(w / 2, h * 0.52), Offset(gx, h), gridPaint);
      }
    }

    final cx0 = w / 2;
    final cy0 = compactForTutorial ? (h / 2 - 14) : (h / 2 + 4);
    final scale = math.min(w, h) * (compactForTutorial ? 0.138 : 0.165);
    const camDist = 9.2;

    // Soft studio shadow under cube
    final shadowRect = Rect.fromCenter(
      center: Offset(cx0, cy0 + scale * 2.42),
      width: scale * 3.9,
      height: scale * 0.82,
    );
    final shadowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          style.id == RubiksCubeStyle.ivoryGlass
              ? const Color(0x380F172A)
              : const Color(0x88000000),
          Colors.transparent,
        ],
      ).createShader(shadowRect);
    canvas.drawOval(shadowRect, shadowPaint);

    Offset proj(_Vec3 p) {
      final f = camDist / (camDist - p.z);
      return Offset(cx0 + p.x * scale * f, cy0 - p.y * scale * f);
    }

    final quads = <_ProjectedQuad>[];
    final spacing = style.isDiamondMasterpiece ? 1.03 : 1.045;
    const half = 0.495;
    final inset = style.inset;
    final eased = 1.0 - math.pow(1.0 - animLayerProgress, 3).toDouble();
    final animAngle =
        animLayerY != null ? animLayerDir * (math.pi / 2) * eased : 0.0;

    for (int x = -1; x <= 1; x++) {
      for (int y = -1; y <= 1; y++) {
        for (int z = -1; z <= 1; z++) {
          if (x == 0 && y == 0 && z == 0) continue;
          final inAnim = animLayerY != null && y == animLayerY;
          final bx = x * spacing;
          final by = y * spacing;
          final bz = z * spacing;

          for (final f in _kFaces) {
            final outer = (f.idx == 0 && y == 1) ||
                (f.idx == 1 && y == -1) ||
                (f.idx == 2 && z == 1) ||
                (f.idx == 3 && z == -1) ||
                (f.idx == 4 && x == 1) ||
                (f.idx == 5 && x == -1);
            final nc = _toCam(inAnim ? _rotY(f.n, animAngle) : f.n);
            if (nc.z <= 0.03) continue;

            final bc = [
              _Vec3(
                bx + (f.n.x - f.u.x - f.v.x) * half,
                by + (f.n.y - f.u.y - f.v.y) * half,
                bz + (f.n.z - f.u.z - f.v.z) * half,
              ),
              _Vec3(
                bx + (f.n.x + f.u.x - f.v.x) * half,
                by + (f.n.y + f.u.y - f.v.y) * half,
                bz + (f.n.z + f.u.z - f.v.z) * half,
              ),
              _Vec3(
                bx + (f.n.x + f.u.x + f.v.x) * half,
                by + (f.n.y + f.u.y + f.v.y) * half,
                bz + (f.n.z + f.u.z + f.v.z) * half,
              ),
              _Vec3(
                bx + (f.n.x - f.u.x + f.v.x) * half,
                by + (f.n.y - f.u.y + f.v.y) * half,
                bz + (f.n.z - f.u.z + f.v.z) * half,
              ),
            ].map((p) => _toCam(inAnim ? _rotY(p, animAngle) : p)).toList();

            final depth = (bc[0].z + bc[1].z + bc[2].z + bc[3].z) / 4.0;
            final light =
                (nc.z * 0.68 + nc.y * 0.30 + 0.34).clamp(0.58, 1.16);
            final spec = math
                    .pow(math.max(0.0, nc.z * 0.72 + nc.y * 0.52 - nc.x * 0.25),
                        5)
                    .toDouble() *
                style.gloss;

            quads.add(
              _ProjectedQuad(
                pts: bc.map(proj).toList(),
                depth: depth - 0.015,
                sticker: false,
                fill: style.coreColor,
                stroke: style.coreEdgeColor,
                fIdx: f.idx,
                x: x,
                y: y,
                z: z,
                light: light,
                spec: spec,
                label: '',
                centerTile: false,
                darkText: false,
                hl: false,
              ),
            );

            if (outer) {
              final sH = half * inset;
              const lift = half + 0.014;
              final sc = [
                _Vec3(
                  bx + f.n.x * lift + (-f.u.x - f.v.x) * sH,
                  by + f.n.y * lift + (-f.u.y - f.v.y) * sH,
                  bz + f.n.z * lift + (-f.u.z - f.v.z) * sH,
                ),
                _Vec3(
                  bx + f.n.x * lift + (f.u.x - f.v.x) * sH,
                  by + f.n.y * lift + (f.u.y - f.v.y) * sH,
                  bz + f.n.z * lift + (f.u.z - f.v.z) * sH,
                ),
                _Vec3(
                  bx + f.n.x * lift + (f.u.x + f.v.x) * sH,
                  by + f.n.y * lift + (f.u.y + f.v.y) * sH,
                  bz + f.n.z * lift + (f.u.z + f.v.z) * sH,
                ),
                _Vec3(
                  bx + f.n.x * lift + (-f.u.x + f.v.x) * sH,
                  by + f.n.y * lift + (-f.u.y + f.v.y) * sH,
                  bz + f.n.z * lift + (-f.u.z + f.v.z) * sH,
                ),
              ].map((p) => _toCam(inAnim ? _rotY(p, animAngle) : p)).toList();

              final isCenter = _isFaceCenter(x, y, z, f.idx);
              List<Offset>? circlePts;
              if (style.isGanGoldBody && isCenter) {
                final rad = sH * 0.96;
                circlePts = List<Offset>.generate(24, (k) {
                  final ang = (k / 24.0) * math.pi * 2.0;
                  final cu = math.cos(ang) * rad;
                  final cv = math.sin(ang) * rad;
                  final cp3 = _Vec3(
                    bx + f.n.x * lift + f.u.x * cu + f.v.x * cv,
                    by + f.n.y * lift + f.u.y * cu + f.v.y * cv,
                    bz + f.n.z * lift + f.u.z * cu + f.v.z * cv,
                  );
                  return proj(_toCam(inAnim ? _rotY(cp3, animAngle) : cp3));
                });
              }

              quads.add(
                _ProjectedQuad(
                  pts: sc.map(proj).toList(),
                  circlePts: circlePts,
                  depth: depth + 0.015,
                  sticker: true,
                  fill: _shade(style.faceColors[f.idx], light),
                  stroke: Colors.white38,
                  fIdx: f.idx,
                  x: x,
                  y: y,
                  z: z,
                  light: light,
                  spec: spec,
                  label: _getLabel(x, y, z, f.idx),
                  centerTile: isCenter,
                  darkText: style.darkTextFaces[f.idx],
                  hl: mode == RubiksGameMode.twistGrammar &&
                      f.idx == 2 &&
                      x == 0,
                ),
              );
            }
          }
        }
      }
    }

    quads.sort((a, b) => a.depth.compareTo(b.depth));
    hitTilesOut.clear();
    final sparkles = <_SparklePt>[];

    for (final q in quads) {
      if (!q.sticker) {
        final path = _roundedQuadPath(q.pts, style.bodyRadius);
        if (style.isDiamondMasterpiece) {
          final rect = path.getBounds();
          final paint = Paint()
            ..shader = LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: [
                _shade(const Color(0xFFFFF3B0), q.light),
                _shade(const Color(0xFFE5B842), q.light),
                _shade(const Color(0xFF9E7216), q.light),
                _shade(const Color(0xFFF5D36C), q.light),
              ],
            ).createShader(rect);
          canvas.drawPath(path, paint);
          canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..color = const Color(0xE0482D04)
              ..strokeWidth = 0.9,
          );
        } else if (style.isGanGoldBody) {
          final rect = path.getBounds();
          final paint = Paint()
            ..shader = LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: [
                _shade(const Color(0xFFE3C76A), q.light),
                _shade(const Color(0xFFB8963A), q.light),
                _shade(const Color(0xFF785E1B), q.light),
              ],
            ).createShader(rect);
          canvas.drawPath(path, paint);
          canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..color = const Color(0xB82A1F08)
              ..strokeWidth = 0.85,
          );
        } else {
          canvas.drawPath(path, Paint()..color = q.fill);
          canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..color = q.stroke
              ..strokeWidth = 0.7,
          );
        }
        continue;
      }

      // === STICKER / GEMSTONE FACES ===
      if (style.isDiamondMasterpiece) {
        final outerPath = _roundedQuadPath(q.pts, 0.04);
        canvas.drawPath(
          outerPath,
          Paint()..color = _shade(style.gemDarkColors[q.fIdx], q.light),
        );

        const int n = 4;
        final baseCol = style.faceColors[q.fIdx];
        final hiCol = style.gemBrightColors[q.fIdx];
        final loCol = style.gemDarkColors[q.fIdx];

        for (int gx = 0; gx < n; gx++) {
          for (int gy = 0; gy < n; gy++) {
            final u0 = gx / n, u1 = (gx + 1) / n;
            final v0 = gy / n, v1 = (gy + 1) / n;
            final gp = [
              _bilerp(q.pts, u0, v0),
              _bilerp(q.pts, u1, v0),
              _bilerp(q.pts, u1, v1),
              _bilerp(q.pts, u0, v1),
            ];
            final phase =
                gx * 2.17 + gy * 3.41 + q.x * 1.9 + q.y * 2.7 + q.z * 1.3;
            final glint = 0.5 +
                0.5 *
                    math.sin(
                      phase + yaw * 4.5 + pitch * 3.8 + shimmerTime * 2.2,
                    );
            final gPath = _polyPath(gp);
            final gRect = gPath.getBounds();
            canvas.drawPath(
              gPath,
              Paint()
                ..shader = LinearGradient(
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                  colors: [
                    _shade(hiCol, (q.light * (0.95 + glint * 0.42)).clamp(0.5, 1.35)),
                    _shade(baseCol, q.light * (0.88 + glint * 0.28)),
                    _shade(loCol, q.light * 0.92),
                  ],
                ).createShader(gRect),
            );
            canvas.drawPath(
              gPath,
              Paint()
                ..style = PaintingStyle.stroke
                ..color = const Color(0x7A1C1204)
                ..strokeWidth = 0.5,
            );

            if (glint > 0.72) {
              final tc = _bilerp(q.pts, (gx + 0.5) / n, (gy + 0.5) / n);
              final rSpec = math.max(0.85, (gp[1] - gp[0]).distance * 0.22);
              canvas.drawCircle(
                tc,
                rSpec,
                Paint()
                  ..color = Colors.white
                      .withValues(alpha: ((glint - 0.62) * 1.9).clamp(0.0, 1.0)),
              );
              if (glint > 0.945 &&
                  (q.fIdx == 0 || q.fIdx == 4 || q.fIdx == 1) &&
                  q.spec > 0.08) {
                sparkles.add(_SparklePt(tc, 4.5 + glint * 3.2, 0.92));
              }
            }
          }
        }

        // Solid 18K Gold Center Signature Plaque on White Diamond Face
        if (q.fIdx == 0 && q.centerTile) {
          final pq = [
            _bilerp(q.pts, 0.23, 0.23),
            _bilerp(q.pts, 0.77, 0.23),
            _bilerp(q.pts, 0.77, 0.77),
            _bilerp(q.pts, 0.23, 0.77),
          ];
          final pPath = _polyPath(pq);
          canvas.drawPath(
            pPath,
            Paint()
              ..shader = const LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                colors: [
                  Color(0xFFFFF5B8),
                  Color(0xFFD4AF37),
                  Color(0xFF9E7216),
                ],
              ).createShader(pPath.getBounds()),
          );
          canvas.drawPath(
            pPath,
            Paint()
              ..style = PaintingStyle.stroke
              ..color = const Color(0xD9482D04)
              ..strokeWidth = 0.85,
          );
        }

        canvas.drawPath(
          outerPath,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = q.hl ? const Color(0xFFFEF08A) : const Color(0xE0FFE88C)
            ..strokeWidth = q.hl ? 2.4 : 1.1,
        );
      } else if (style.isGanGoldBody && q.circlePts != null) {
        final cPath = _polyPath(q.circlePts!);
        canvas.drawPath(cPath, Paint()..color = q.fill);
        canvas.drawPath(
          cPath,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: [
                Colors.white.withValues(alpha: (0.32 + q.spec).clamp(0.0, 0.9)),
                Colors.white
                    .withValues(alpha: (0.06 + q.spec * 0.35).clamp(0.0, 0.5)),
                Colors.black.withValues(alpha: 0.14),
              ],
            ).createShader(cPath.getBounds()),
        );
        canvas.drawPath(
          cPath,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = q.hl ? const Color(0xFFFEF08A) : const Color(0xD15C4612)
            ..strokeWidth = q.hl ? 2.2 : 1.2,
        );
      } else {
        final sPath = _roundedQuadPath(q.pts, style.stickerRadius);
        canvas.drawPath(sPath, Paint()..color = q.fill);
        canvas.drawPath(
          sPath,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: [
                Colors.white.withValues(alpha: (0.30 + q.spec).clamp(0.0, 0.9)),
                Colors.white
                    .withValues(alpha: (0.05 + q.spec * 0.40).clamp(0.0, 0.5)),
                Colors.black.withValues(alpha: 0.14),
              ],
            ).createShader(sPath.getBounds()),
        );
        canvas.drawPath(
          sPath,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = q.hl
                ? style.highlightRim
                : (style.isGanGoldBody
                    ? const Color(0xAD5C4612)
                    : Colors.white.withValues(alpha: 0.38))
            ..strokeWidth = q.hl ? 2.2 : 0.95,
        );
      }

      // === EDUCATIONAL WORD LABEL ===
      if (q.label.isNotEmpty) {
        final mx =
            (q.pts[0].dx + q.pts[1].dx + q.pts[2].dx + q.pts[3].dx) / 4.0;
        final my =
            (q.pts[0].dy + q.pts[1].dy + q.pts[2].dy + q.pts[3].dy) / 4.0;
        final edgeLen = (q.pts[1] - q.pts[0]).distance;
        if (edgeLen > 15) {
          final fontSize =
              (edgeLen * (q.label.length > 6 ? 0.17 : 0.22)).clamp(7.5, 11.5);
          Color textColor;
          List<Shadow>? shadows;
          if (style.isDiamondMasterpiece && !(q.fIdx == 0 && q.centerTile)) {
            textColor = const Color(0xFFFEF08A);
          } else if (style.isDiamondMasterpiece && q.fIdx == 0 && q.centerTile) {
            textColor = const Color(0xFF3B2303);
          } else if (style.isGanGoldBody &&
              q.fIdx == 0 &&
              q.centerTile &&
              mode == RubiksGameMode.twistGrammar) {
            textColor = const Color(0xFF006CFF);
          } else {
            textColor = q.darkText
                ? const Color(0xEB0F172A)
                : const Color(0xFAFFFFFF);
            if (!q.darkText) {
              shadows = const [
                Shadow(color: Color(0x94000000), blurRadius: 3),
              ];
            }
          }

          final tp = TextPainter(
            text: TextSpan(
              text: q.label,
              style: TextStyle(
                color: textColor,
                fontSize: fontSize,
                fontWeight: FontWeight.w900,
                shadows: shadows,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();

          canvas.save();
          canvas.translate(mx, my);
          canvas.rotate(
            math.atan2(q.pts[1].dy - q.pts[0].dy, q.pts[1].dx - q.pts[0].dx),
          );

          if (style.isDiamondMasterpiece && !(q.fIdx == 0 && q.centerTile)) {
            final pillRect = Rect.fromCenter(
              center: Offset.zero,
              width: tp.width + 8,
              height: tp.height + 4,
            );
            final rrect =
                RRect.fromRectAndRadius(pillRect, const Radius.circular(3.5));
            canvas.drawRRect(
              rrect,
              Paint()..color = const Color(0xCC0E0A04),
            );
            canvas.drawRRect(
              rrect,
              Paint()
                ..style = PaintingStyle.stroke
                ..color = const Color(0xB8FACC15)
                ..strokeWidth = 0.75,
            );
          }

          tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
          canvas.restore();
        }
      }
      // Track every visible outer cubie tile + its layerY (1=Top, 0=Mid, -1=Bot) for direct hand-swipe twisting!
      hitTilesOut.add(_HitTile(q.pts, q.label, q.y));
    }

    // Draw crisp prismatic 4-point diamond star twinkles
    for (int i = 0; i < math.min(sparkles.length, 6); i++) {
      final sp = sparkles[i];
      final p = Path()
        ..moveTo(sp.pos.dx, sp.pos.dy - sp.size)
        ..quadraticBezierTo(sp.pos.dx, sp.pos.dy, sp.pos.dx + sp.size, sp.pos.dy)
        ..quadraticBezierTo(sp.pos.dx, sp.pos.dy, sp.pos.dx, sp.pos.dy + sp.size)
        ..quadraticBezierTo(sp.pos.dx, sp.pos.dy, sp.pos.dx - sp.size, sp.pos.dy)
        ..quadraticBezierTo(sp.pos.dx, sp.pos.dy, sp.pos.dx, sp.pos.dy - sp.size)
        ..close();
      canvas.drawPath(
        p,
        Paint()..color = Colors.white.withValues(alpha: sp.alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RubiksCubePainter oldDelegate) => true;
}
