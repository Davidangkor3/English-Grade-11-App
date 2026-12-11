import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'engagement_features_screen.dart';
import 'student_profile_screen.dart';

/// Walkable Interactive 3D Avatar & Trophy Showcase Room for English Grade 11.
/// Supports walking around the 3D room via on-screen directional pad,
/// tap-on-floor walk-to-point, keyboard WASD/arrows, 360° drag orbit,
/// zoom, 4 lighting/room themes, and tappable 3D trophy pedestals.
class Avatar3DRoomScreen extends StatefulWidget {
  final String studentName;
  final String studentClass;
  final String rankLabel;
  final int level;
  final int totalPoints;
  final bool isProUnlocked;
  final String initialSkinId;
  final List<String> unlockedBadgeIds;
  final ValueChanged<String>? onSelectSkin;
  final VoidCallback? onOpenFullStudio;

  const Avatar3DRoomScreen({
    super.key,
    required this.studentName,
    required this.studentClass,
    required this.rankLabel,
    required this.level,
    required this.totalPoints,
    required this.isProUnlocked,
    required this.initialSkinId,
    required this.unlockedBadgeIds,
    this.onSelectSkin,
    this.onOpenFullStudio,
  });

  @override
  State<Avatar3DRoomScreen> createState() => _Avatar3DRoomScreenState();
}

class _RoomThemePreset {
  final String id;
  final String label;
  final IconData icon;
  final Color skyTop;
  final Color skyBottom;
  final Color floorPrimary;
  final Color floorGrid;
  final Color wallGlow;
  final Color accent;

  const _RoomThemePreset({
    required this.id,
    required this.label,
    required this.icon,
    required this.skyTop,
    required this.skyBottom,
    required this.floorPrimary,
    required this.floorGrid,
    required this.wallGlow,
    required this.accent,
  });
}

const List<_RoomThemePreset> _kRoomThemes = [
  _RoomThemePreset(
    id: 'royal_angkor',
    label: 'Royal Angkor',
    icon: Icons.temple_buddhist_rounded,
    skyTop: Color(0xFF07122A),
    skyBottom: Color(0xFF2B0B19),
    floorPrimary: Color(0xFF14182D),
    floorGrid: Color(0xFFE8B931),
    wallGlow: Color(0xFFD4A017),
    accent: Color(0xFFFFD54F),
  ),
  _RoomThemePreset(
    id: 'bakan_morning',
    label: 'Bakan Morning',
    icon: Icons.wb_sunny_rounded,
    skyTop: Color(0xFF0F2942),
    skyBottom: Color(0xFF3E2723),
    floorPrimary: Color(0xFF2C1E1A),
    floorGrid: Color(0xFFFFB74D),
    wallGlow: Color(0xFFFFA726),
    accent: Color(0xFFFFCA28),
  ),
  _RoomThemePreset(
    id: 'cyber_study',
    label: 'Cyber Study',
    icon: Icons.auto_awesome_rounded,
    skyTop: Color(0xFF050B1F),
    skyBottom: Color(0xFF102A4C),
    floorPrimary: Color(0xFF0A1428),
    floorGrid: Color(0xFF00E5FF),
    wallGlow: Color(0xFF38BDF8),
    accent: Color(0xFF22D3EE),
  ),
  _RoomThemePreset(
    id: 'sunset_lounge',
    label: 'Sunset Lounge',
    icon: Icons.nights_stay_rounded,
    skyTop: Color(0xFF1E1038),
    skyBottom: Color(0xFF4A1942),
    floorPrimary: Color(0xFF1B1230),
    floorGrid: Color(0xFFF472B6),
    wallGlow: Color(0xFFC084FC),
    accent: Color(0xFFF9A8D4),
  ),
];

class _Avatar3DRoomScreenState extends State<Avatar3DRoomScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loopCtrl;
  final FocusNode _focusNode = FocusNode();

  late String _selectedSkinId;
  int _themeIndex = 0;

  // 3D Camera Orbit & Zoom
  double _yaw = 0.0;
  double _pitch = 0.14;
  double _zoom = 1.0;
  bool _autoOrbit = false;
  bool _showTrophies = true;
  bool _showControls = true;

  // Walkable 3D Avatar Position inside 10m x 10m room (-4.6 .. +4.6)
  double _playerX = 0.0;
  double _playerZ = 0.0;
  double _walkPhase = 0.0;
  double _walkTilt = 0.0;
  bool _isWalking = false;

  // Active movement directions (D-Pad / WASD)
  bool _moveFwd = false;
  bool _moveBack = false;
  bool _moveLeft = false;
  bool _moveRight = false;

  // Optional tap-to-walk target
  double? _targetX;
  double? _targetZ;

  int _lastTickMs = 0;

  // Fixed world positions for up to 8 trophy pedestals in the 3D room
  static const List<(double, double)> _trophyWorldPositions = [
    (-3.2, -3.2),
    (0.0, -3.8),
    (3.2, -3.2),
    (-3.8, 0.2),
    (3.8, 0.2),
    (-2.8, 3.0),
    (2.8, 3.0),
    (0.0, 3.6),
  ];

  @override
  void initState() {
    super.initState();
    _selectedSkinId = widget.initialSkinId;
    _lastTickMs = DateTime.now().millisecondsSinceEpoch;
    _loopCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )
      ..addListener(_onFrameTick)
      ..repeat();
  }

  @override
  void dispose() {
    _loopCtrl.removeListener(_onFrameTick);
    _loopCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onFrameTick() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final dt = ((now - _lastTickMs) / 1000.0).clamp(0.001, 0.05);
    _lastTickMs = now;

    if (_autoOrbit) {
      _yaw += dt * 0.45;
    }

    double dx = 0.0;
    double dz = 0.0;
    final inputX = (_moveRight ? 1.0 : 0.0) - (_moveLeft ? 1.0 : 0.0);
    final inputZ = (_moveBack ? 1.0 : 0.0) - (_moveFwd ? 1.0 : 0.0);

    if (inputX != 0.0 || inputZ != 0.0) {
      // Cancel tap-to-walk when using D-pad / WASD
      _targetX = null;
      _targetZ = null;
      final cosY = math.cos(_yaw);
      final sinY = math.sin(_yaw);
      // Move relative to current camera yaw
      dx = (inputX * cosY - inputZ * sinY);
      dz = (inputX * sinY + inputZ * cosY);
      final len = math.sqrt(dx * dx + dz * dz);
      if (len > 0.001) {
        dx /= len;
        dz /= len;
      }
      const speed = 3.2;
      _playerX = (_playerX + dx * speed * dt).clamp(-4.6, 4.6);
      _playerZ = (_playerZ + dz * speed * dt).clamp(-4.6, 4.6);
      _walkPhase += dt * 11.0;
      _walkTilt = (inputX * 0.14).clamp(-0.16, 0.16);
      _isWalking = true;
    } else if (_targetX != null && _targetZ != null) {
      final toX = _targetX! - _playerX;
      final toZ = _targetZ! - _playerZ;
      final dist = math.sqrt(toX * toX + toZ * toZ);
      if (dist < 0.12) {
        _targetX = null;
        _targetZ = null;
        _isWalking = false;
        _walkTilt *= 0.8;
      } else {
        const speed = 3.2;
        final step = math.min(dist, speed * dt);
        _playerX = (_playerX + (toX / dist) * step).clamp(-4.6, 4.6);
        _playerZ = (_playerZ + (toZ / dist) * step).clamp(-4.6, 4.6);
        _walkPhase += dt * 11.0;
        _walkTilt = ((toX / dist) * 0.12).clamp(-0.14, 0.14);
        _isWalking = true;
      }
    } else {
      _isWalking = false;
      _walkTilt *= 0.82;
    }
  }

  StudentAvatarSkin get _activeSkin {
    return kStudentAvatarSkins.firstWhere(
      (s) => s.id == _selectedSkinId,
      orElse: () => kStudentAvatarSkins.first,
    );
  }

  bool _isSkinUnlocked(StudentAvatarSkin skin) {
    if (skin.proOnly) return widget.isProUnlocked;
    return widget.level >= skin.requiredLevel;
  }

  List<MilestoneBadgeDefinition> get _roomBadges {
    final unlockedSet = widget.unlockedBadgeIds.toSet();
    final unlocked = kMilestoneBadgeDefinitions
        .where((b) => unlockedSet.contains(b.id))
        .toList();
    if (unlocked.isNotEmpty) return unlocked.take(8).toList();
    return kMilestoneBadgeDefinitions.take(6).toList();
  }

  void _inspectBadge(MilestoneBadgeDefinition badge, bool isUnlocked) {
    HapticFeedback.selectionClick();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0F172A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: badge.color.withValues(alpha: 0.75), width: 2),
        ),
        title: Row(
          children: [
            Text(badge.emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                badge.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: (isUnlocked ? Colors.green : Colors.amber)
                    .withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: isUnlocked ? Colors.greenAccent : Colors.amberAccent,
                ),
              ),
              child: Text(
                isUnlocked ? 'UNLOCKED TROPHY' : 'LOCKED — KEEP PRACTICING',
                style: TextStyle(
                  color: isUnlocked ? Colors.greenAccent : Colors.amberAccent,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              badge.description,
              style: const TextStyle(
                color: Color(0xFFE2E8F0),
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Close',
              style: TextStyle(
                color: Color(0xFFFFD54F),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Projects a 3D world point (wx, wy, wz) relative to the player/camera into 2D screen space.
  ({double sx, double sy, double depth, double scale, bool visible})
      _projectPoint({
    required double wx,
    required double wy,
    required double wz,
    required double width,
    required double height,
  }) {
    // Camera follows the player smoothly from behind at distance 6.2
    final relX = wx - _playerX;
    final relZ = wz - _playerZ;
    final cosY = math.cos(-_yaw);
    final sinY = math.sin(-_yaw);
    final camX = relX * cosY - relZ * sinY;
    final camZ = relX * sinY + relZ * cosY + 5.8 / _zoom;

    if (camZ < 0.7) {
      return (sx: 0, sy: 0, depth: camZ, scale: 0, visible: false);
    }

    final focal = math.min(width, height) * 0.92;
    final scale = focal / camZ;
    final horizonY = height * (0.43 + _pitch * 0.34);
    final sx = width * 0.5 + camX * scale;
    final sy = horizonY - (wy - 1.25 - _pitch * 1.4) * scale;
    return (sx: sx, sy: sy, depth: camZ, scale: scale, visible: true);
  }

  void _handleFloorTap(TapUpDetails details, double w, double h) {
    final horizonY = h * (0.43 + _pitch * 0.34);
    if (details.localPosition.dy <= horizonY + 12) return;
    // Map floor tap into a walkable target relative to player
    final nx = ((details.localPosition.dx - w * 0.5) / (w * 0.36)).clamp(-1.5, 1.5);
    final nz = ((details.localPosition.dy - (horizonY + h * 0.22)) / (h * 0.25))
        .clamp(-1.8, 1.4);
    final cosY = math.cos(_yaw);
    final sinY = math.sin(_yaw);
    final worldDx = (nx * 2.4) * cosY - (nz * 2.4) * sinY;
    final worldDz = (nx * 2.4) * sinY + (nz * 2.4) * cosY;
    setState(() {
      _targetX = (_playerX + worldDx).clamp(-4.6, 4.6);
      _targetZ = (_playerZ + worldDz).clamp(-4.6, 4.6);
    });
    HapticFeedback.selectionClick();
  }

  Widget _buildPadButton({
    required IconData icon,
    required VoidCallback onDown,
    required VoidCallback onUp,
    required Color accent,
  }) {
    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.selectionClick();
        onDown();
      },
      onTapUp: (_) => onUp(),
      onTapCancel: onUp,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFF07122A).withValues(alpha: 0.82),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: accent.withValues(alpha: 0.65), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 10,
            ),
          ],
        ),
        child: Icon(icon, color: accent, size: 22),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = _kRoomThemes[_themeIndex];
    final skin = _activeSkin;
    final unlockedSet = widget.unlockedBadgeIds.toSet();
    final roomBadges = _roomBadges;

    return KeyboardListener(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: (event) {
        final isDown = event is KeyDownEvent || event is KeyRepeatEvent;
        final k = event.logicalKey;
        if (k == LogicalKeyboardKey.keyW || k == LogicalKeyboardKey.arrowUp) {
          _moveFwd = isDown;
        } else if (k == LogicalKeyboardKey.keyS ||
            k == LogicalKeyboardKey.arrowDown) {
          _moveBack = isDown;
        } else if (k == LogicalKeyboardKey.keyA ||
            k == LogicalKeyboardKey.arrowLeft) {
          _moveLeft = isDown;
        } else if (k == LogicalKeyboardKey.keyD ||
            k == LogicalKeyboardKey.arrowRight) {
          _moveRight = isDown;
        }
      },
      child: Scaffold(
        backgroundColor: theme.skyTop,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (d) => _handleFloorTap(d, w, h),
              onPanUpdate: (details) {
                setState(() {
                  _autoOrbit = false;
                  _yaw += details.delta.dx * 0.011;
                  _pitch = (_pitch - details.delta.dy * 0.006).clamp(-0.20, 0.42);
                });
              },
              child: AnimatedBuilder(
                animation: _loopCtrl,
                builder: (context, _) {
                  final t = _loopCtrl.value;
                  final playerDepth = 5.8 / _zoom;

                  // Project every fixed 3D trophy pedestal in the room
                  final projectedBadges = <({
                    MilestoneBadgeDefinition badge,
                    bool unlocked,
                    double sx,
                    double sy,
                    double depth,
                    double scale,
                    bool isNear,
                  })>[];

                  if (_showTrophies) {
                    for (int i = 0; i < roomBadges.length; i++) {
                      final (tx, tz) =
                          _trophyWorldPositions[i % _trophyWorldPositions.length];
                      final bob = math.sin(t * math.pi * 2 * 2 + i) * 0.09;
                      final p = _projectPoint(
                        wx: tx,
                        wy: 1.35 + bob,
                        wz: tz,
                        width: w,
                        height: h,
                      );
                      if (!p.visible) continue;
                      final distToPlayer = math.sqrt(
                        math.pow(tx - _playerX, 2) + math.pow(tz - _playerZ, 2),
                      );
                      projectedBadges.add((
                        badge: roomBadges[i],
                        unlocked: unlockedSet.contains(roomBadges[i].id),
                        sx: p.sx,
                        sy: p.sy,
                        depth: p.depth,
                        scale: (p.scale / 115.0).clamp(0.45, 1.65),
                        isNear: distToPlayer < 2.2,
                      ));
                    }
                    // Farther objects drawn first
                    projectedBadges.sort((a, b) => b.depth.compareTo(a.depth));
                  }

                  final backBadges = projectedBadges
                      .where((b) => b.depth > playerDepth)
                      .toList();
                  final frontBadges = projectedBadges
                      .where((b) => b.depth <= playerDepth)
                      .toList();

                  final walkBobY = _isWalking
                      ? -math.sin(_walkPhase).abs() * 14.0
                      : math.sin(t * math.pi * 2 * 2) * 5.0;
                  final horizonY = h * (0.43 + _pitch * 0.34);
                  final avatarHeight = math.min(h * 0.44, 370.0) * _zoom;
                  final avatarWidth = avatarHeight * 0.60;

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      // 1. Walkable 3D Perspective Room, Moving Floor Grid, Pedestal & Walls
                      CustomPaint(
                        painter: _WalkableRoom3DPainter(
                          theme: theme,
                          playerX: _playerX,
                          playerZ: _playerZ,
                          targetX: _targetX,
                          targetZ: _targetZ,
                          yaw: _yaw,
                          pitch: _pitch,
                          zoom: _zoom,
                          phase: t,
                          isWalking: _isWalking,
                        ),
                      ),

                      // 2. Farther 3D Trophy Pedestals (behind the walking avatar)
                      for (final b in backBadges)
                        _buildProjectedBadgeWidget(b, theme.accent),

                      // 3. Walkable Center Living Avatar with stride bob & lean
                      Positioned(
                        left: w * 0.5 - avatarWidth * 0.5,
                        top: horizonY - avatarHeight * 0.62 + walkBobY,
                        width: avatarWidth,
                        height: avatarHeight,
                        child: Transform(
                          alignment: Alignment.bottomCenter,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.0016)
                            ..rotateZ(_walkTilt)
                            ..rotateY(math.sin(_walkPhase) * (_isWalking ? 0.08 : 0.0)),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: theme.accent.withValues(alpha: 0.82),
                                width: 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: theme.accent.withValues(alpha: 0.36),
                                  blurRadius: 34,
                                  spreadRadius: 4,
                                ),
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.55),
                                  blurRadius: 24,
                                  offset: const Offset(0, 14),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: LivingAvatarMotionView(
                              assetPath: skin.assetPath,
                              accent: skin.accent,
                              animate: true,
                            ),
                          ),
                        ),
                      ),

                      // 4. Closer 3D Trophy Pedestals (in front of the walking avatar)
                      for (final b in frontBadges)
                        _buildProjectedBadgeWidget(b, theme.accent),

                      // 5. Top HUD Bar
                      Positioned(
                        top: MediaQuery.paddingOf(context).top + 10,
                        left: 12,
                        right: 12,
                        child: Row(
                          children: [
                            IconButton.filledTonal(
                              style: IconButton.styleFrom(
                                backgroundColor:
                                    Colors.black.withValues(alpha: 0.52),
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 18,
                              ),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.54),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: theme.accent.withValues(alpha: 0.45),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.directions_walk_rounded,
                                      color: theme.accent,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            '${widget.studentName} • ${widget.studentClass}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 13.5,
                                            ),
                                          ),
                                          Text(
                                            'WALKABLE 3D ROOM (${_playerX.toStringAsFixed(1)}m, ${_playerZ.toStringAsFixed(1)}m) • TAP FLOOR OR USE PAD',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: theme.accent,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 9.5,
                                              letterSpacing: 0.3,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filledTonal(
                              tooltip:
                                  _autoOrbit ? 'Pause Orbit' : 'Auto 360° Orbit',
                              style: IconButton.styleFrom(
                                backgroundColor: _autoOrbit
                                    ? theme.accent.withValues(alpha: 0.28)
                                    : Colors.black.withValues(alpha: 0.52),
                                foregroundColor:
                                    _autoOrbit ? theme.accent : Colors.white,
                              ),
                              icon: const Icon(Icons.threesixty_rounded,
                                  size: 20),
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                setState(() => _autoOrbit = !_autoOrbit);
                              },
                            ),
                            const SizedBox(width: 6),
                            IconButton.filledTonal(
                              tooltip: _showControls
                                  ? 'Hide Controls'
                                  : 'Show Controls',
                              style: IconButton.styleFrom(
                                backgroundColor:
                                    Colors.black.withValues(alpha: 0.52),
                                foregroundColor: Colors.white,
                              ),
                              icon: Icon(
                                _showControls
                                    ? Icons.visibility_off_rounded
                                    : Icons.tune_rounded,
                                size: 19,
                              ),
                              onPressed: () =>
                                  setState(() => _showControls = !_showControls),
                            ),
                          ],
                        ),
                      ),

                      // 6. On-Screen Walk D-Pad (Left side above dock)
                      Positioned(
                        left: 16,
                        bottom: (_showControls ? 206 : 24) +
                            MediaQuery.paddingOf(context).bottom,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildPadButton(
                              icon: Icons.keyboard_arrow_up_rounded,
                              onDown: () => _moveFwd = true,
                              onUp: () => _moveFwd = false,
                              accent: theme.accent,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildPadButton(
                                  icon: Icons.keyboard_arrow_left_rounded,
                                  onDown: () => _moveLeft = true,
                                  onUp: () => _moveLeft = false,
                                  accent: theme.accent,
                                ),
                                const SizedBox(width: 4),
                                _buildPadButton(
                                  icon: Icons.my_location_rounded,
                                  onDown: () {
                                    setState(() {
                                      _playerX = 0.0;
                                      _playerZ = 0.0;
                                      _targetX = null;
                                      _targetZ = null;
                                      _yaw = 0.0;
                                    });
                                  },
                                  onUp: () {},
                                  accent: Colors.white70,
                                ),
                                const SizedBox(width: 4),
                                _buildPadButton(
                                  icon: Icons.keyboard_arrow_right_rounded,
                                  onDown: () => _moveRight = true,
                                  onUp: () => _moveRight = false,
                                  accent: theme.accent,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            _buildPadButton(
                              icon: Icons.keyboard_arrow_down_rounded,
                              onDown: () => _moveBack = true,
                              onUp: () => _moveBack = false,
                              accent: theme.accent,
                            ),
                          ],
                        ),
                      ),

                      // 7. Bottom Room Theme + Skin + Customize Dock
                      if (_showControls)
                        Positioned(
                          left: 12,
                          right: 12,
                          bottom: MediaQuery.paddingOf(context).bottom + 12,
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF07122A)
                                  .withValues(alpha: 0.86),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: theme.accent.withValues(alpha: 0.5),
                                width: 1.4,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.5),
                                  blurRadius: 24,
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      for (int i = 0;
                                          i < _kRoomThemes.length;
                                          i++) ...[
                                        ChoiceChip(
                                          selected: _themeIndex == i,
                                          onSelected: (_) {
                                            HapticFeedback.selectionClick();
                                            setState(() => _themeIndex = i);
                                          },
                                          avatar: Icon(
                                            _kRoomThemes[i].icon,
                                            size: 15,
                                            color: _themeIndex == i
                                                ? Colors.black
                                                : _kRoomThemes[i].accent,
                                          ),
                                          label: Text(
                                            _kRoomThemes[i].label,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w800,
                                              color: _themeIndex == i
                                                  ? Colors.black
                                                  : Colors.white,
                                            ),
                                          ),
                                          selectedColor: _kRoomThemes[i].accent,
                                          backgroundColor: Colors.white
                                              .withValues(alpha: 0.08),
                                          side: BorderSide(
                                            color: _kRoomThemes[i]
                                                .accent
                                                .withValues(alpha: 0.45),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                      ],
                                      FilterChip(
                                        selected: _showTrophies,
                                        onSelected: (v) =>
                                            setState(() => _showTrophies = v),
                                        label: Text(
                                          '3D Badges',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w800,
                                            color: _showTrophies
                                                ? Colors.black
                                                : Colors.white,
                                          ),
                                        ),
                                        selectedColor: theme.accent,
                                        backgroundColor: Colors.white
                                            .withValues(alpha: 0.08),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                SizedBox(
                                  height: 50,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: kStudentAvatarSkins.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(width: 8),
                                    itemBuilder: (ctx, idx) {
                                      final s = kStudentAvatarSkins[idx];
                                      final unlocked = _isSkinUnlocked(s);
                                      final selected = s.id == _selectedSkinId;
                                      return GestureDetector(
                                        onTap: () {
                                          if (!unlocked) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                duration:
                                                    const Duration(seconds: 2),
                                                content: Text(
                                                  s.proOnly
                                                      ? '👑 ${s.name} requires Pro Avatar Studio.'
                                                      : '🔒 Reach Level ${s.requiredLevel} to unlock ${s.name}.',
                                                ),
                                              ),
                                            );
                                            return;
                                          }
                                          HapticFeedback.selectionClick();
                                          setState(() => _selectedSkinId = s.id);
                                          widget.onSelectSkin?.call(s.id);
                                        },
                                        child: Container(
                                          width: 48,
                                          height: 48,
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                              color: selected
                                                  ? theme.accent
                                                  : Colors.white
                                                      .withValues(alpha: 0.25),
                                              width: selected ? 2.5 : 1.2,
                                            ),
                                          ),
                                          clipBehavior: Clip.antiAlias,
                                          child: Stack(
                                            fit: StackFit.expand,
                                            children: [
                                              Opacity(
                                                opacity: unlocked ? 1.0 : 0.4,
                                                child: Image.asset(
                                                  s.assetPath,
                                                  fit: BoxFit.cover,
                                                  alignment: Alignment.topCenter,
                                                ),
                                              ),
                                              if (!unlocked)
                                                const Center(
                                                  child: Icon(
                                                    Icons.lock_rounded,
                                                    color: Colors.white,
                                                    size: 16,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(Icons.zoom_out_rounded,
                                        color: Colors.white70, size: 17),
                                    Expanded(
                                      child: SliderTheme(
                                        data: SliderTheme.of(context).copyWith(
                                          trackHeight: 3,
                                          thumbShape:
                                              const RoundSliderThumbShape(
                                            enabledThumbRadius: 7,
                                          ),
                                          activeTrackColor: theme.accent,
                                          thumbColor: theme.accent,
                                          inactiveTrackColor: Colors.white24,
                                        ),
                                        child: Slider(
                                          value: _zoom,
                                          min: 0.78,
                                          max: 1.32,
                                          onChanged: (v) =>
                                              setState(() => _zoom = v),
                                        ),
                                      ),
                                    ),
                                    const Icon(Icons.zoom_in_rounded,
                                        color: Colors.white70, size: 17),
                                    if (widget.onOpenFullStudio != null) ...[
                                      const SizedBox(width: 10),
                                      FilledButton.icon(
                                        style: FilledButton.styleFrom(
                                          backgroundColor: theme.accent,
                                          foregroundColor: Colors.black,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                          widget.onOpenFullStudio?.call();
                                        },
                                        icon: const Icon(Icons.tune_rounded,
                                            size: 16),
                                        label: const Text(
                                          'Customize',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProjectedBadgeWidget(
    ({
      MilestoneBadgeDefinition badge,
      bool unlocked,
      double sx,
      double sy,
      double depth,
      double scale,
      bool isNear,
    }) b,
    Color accent,
  ) {
    final size = 56.0 * b.scale;
    return Positioned(
      left: b.sx - size * 0.5,
      top: b.sy - size * 0.5,
      width: size + 24,
      height: size + 28,
      child: GestureDetector(
        onTap: () => _inspectBadge(b.badge, b.unlocked),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: b.unlocked
                      ? [
                          b.badge.color.withValues(alpha: 0.94),
                          const Color(0xFF0F172A),
                        ]
                      : [
                          Colors.blueGrey.shade700.withValues(alpha: 0.65),
                          const Color(0xFF0F172A).withValues(alpha: 0.85),
                        ],
                ),
                border: Border.all(
                  color: b.isNear
                      ? Colors.white
                      : (b.unlocked
                          ? const Color(0xFFFFD54F)
                          : Colors.white24),
                  width: b.isNear ? 3.0 : (b.unlocked ? 2.2 : 1.2),
                ),
                boxShadow: [
                  BoxShadow(
                    color: (b.isNear
                            ? accent
                            : (b.unlocked ? b.badge.color : Colors.black))
                        .withValues(alpha: b.isNear ? 0.8 : 0.5),
                    blurRadius: b.isNear ? 24 : 14,
                  ),
                ],
              ),
              child: Center(
                child: Opacity(
                  opacity: b.unlocked ? 1.0 : 0.45,
                  child: Text(
                    b.badge.emoji,
                    style: TextStyle(fontSize: 24 * b.scale),
                  ),
                ),
              ),
            ),
            if (b.isNear)
              Container(
                margin: const EdgeInsets.only(top: 3),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: accent, width: 1),
                ),
                child: Text(
                  b.badge.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: accent,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WalkableRoom3DPainter extends CustomPainter {
  final _RoomThemePreset theme;
  final double playerX;
  final double playerZ;
  final double? targetX;
  final double? targetZ;
  final double yaw;
  final double pitch;
  final double zoom;
  final double phase;
  final bool isWalking;

  const _WalkableRoom3DPainter({
    required this.theme,
    required this.playerX,
    required this.playerZ,
    required this.targetX,
    required this.targetZ,
    required this.yaw,
    required this.pitch,
    required this.zoom,
    required this.phase,
    required this.isWalking,
  });

  Offset? _proj(double wx, double wy, double wz, Size size) {
    final relX = wx - playerX;
    final relZ = wz - playerZ;
    final cosY = math.cos(-yaw);
    final sinY = math.sin(-yaw);
    final camX = relX * cosY - relZ * sinY;
    final camZ = relX * sinY + relZ * cosY + 5.8 / zoom;
    if (camZ < 0.65) return null;
    final focal = math.min(size.width, size.height) * 0.92;
    final scale = focal / camZ;
    final horizonY = size.height * (0.43 + pitch * 0.34);
    return Offset(
      size.width * 0.5 + camX * scale,
      horizonY - (wy - 1.25 - pitch * 1.4) * scale,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final horizonY = h * (0.43 + pitch * 0.34);

    // 1. Sky / Room Backdrop
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [theme.skyTop, theme.skyBottom, theme.floorPrimary],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Offset.zero & size),
    );

    // 2. True 3D World-Space Floor Grid (-5m .. +5m) that moves as you walk!
    final gridPaint = Paint()
      ..color = theme.floorGrid.withValues(alpha: 0.28)
      ..strokeWidth = 1.3;
    for (int i = -5; i <= 5; i++) {
      final a1 = _proj(i.toDouble(), 0, -5, size);
      final a2 = _proj(i.toDouble(), 0, 5, size);
      if (a1 != null && a2 != null) canvas.drawLine(a1, a2, gridPaint);

      final b1 = _proj(-5, 0, i.toDouble(), size);
      final b2 = _proj(5, 0, i.toDouble(), size);
      if (b1 != null && b2 != null) canvas.drawLine(b1, b2, gridPaint);
    }

    // 3. 3D Room Corner Pillars at (-5,-5), (5,-5), (-5,5), (5,5)
    final pillarPaint = Paint()
      ..color = theme.accent.withValues(alpha: 0.34)
      ..strokeWidth = 3.0;
    for (final (px, pz) in const [(-5.0, -5.0), (5.0, -5.0), (-5.0, 5.0), (5.0, 5.0)]) {
      final bot = _proj(px, 0, pz, size);
      final top = _proj(px, 3.8, pz, size);
      if (bot != null && top != null) {
        canvas.drawLine(bot, top, pillarPaint);
      }
    }

    // 4. Center World Hexagonal Stage at (0, 0, 0) — you can walk OFF it and back ON it!
    final hexPts = <Offset>[];
    for (int i = 0; i < 6; i++) {
      final a = (i / 6.0) * math.pi * 2;
      final pt = _proj(math.cos(a) * 1.45, 0.04, math.sin(a) * 1.45, size);
      if (pt != null) hexPts.add(pt);
    }
    if (hexPts.length == 6) {
      final hexPath = Path()..addPolygon(hexPts, true);
      canvas.drawPath(
        hexPath,
        Paint()..color = theme.accent.withValues(alpha: 0.16),
      );
      canvas.drawPath(
        hexPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..color = theme.accent.withValues(alpha: 0.82),
      );
    }

    // 5. Glowing Tap-to-Walk Destination Ring on the 3D Floor
    if (targetX != null && targetZ != null) {
      final tp = _proj(targetX!, 0.02, targetZ!, size);
      if (tp != null) {
        final pulse = 14.0 + math.sin(phase * math.pi * 8) * 5.0;
        canvas.drawCircle(
          tp,
          pulse,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..color = theme.accent.withValues(alpha: 0.9),
        );
      }
    }

    // 6. Player Ground Shadow & Footprint Ring under the Walking Avatar
    final playerFoot = _proj(playerX, 0.02, playerZ, size);
    if (playerFoot != null) {
      canvas.drawOval(
        Rect.fromCenter(
          center: playerFoot,
          width: 110 * zoom,
          height: 34 * zoom,
        ),
        Paint()
          ..shader = RadialGradient(
            colors: [
              theme.accent.withValues(alpha: isWalking ? 0.55 : 0.38),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCenter(
              center: playerFoot,
              width: 110 * zoom,
              height: 34 * zoom,
            ),
          ),
      );
    }

    // 7. Ambient Floating 3D Golden Dust Particles
    final pPaint = Paint();
    for (int i = 0; i < 18; i++) {
      final a = i * 1.618 + phase * math.pi * 2;
      final wx = math.cos(a) * (1.8 + (i % 4) * 0.9);
      final wz = math.sin(a) * (1.8 + (i % 4) * 0.9);
      final wy = ((phase + i / 18.0) % 1.0) * 3.0;
      final pt = _proj(wx, wy, wz, size);
      if (pt != null && pt.dy < h && pt.dy > 0) {
        pPaint.color = theme.accent.withValues(alpha: 0.45);
        canvas.drawCircle(pt, 2.2 * zoom, pPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WalkableRoom3DPainter oldDelegate) => true;
}
