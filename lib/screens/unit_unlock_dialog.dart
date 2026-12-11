import 'dart:ui' show ImageFilter;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/class_11a_roster_seed.dart';
import '../services/play_billing_service.dart';
import '../utils/app_logic_helpers.dart';
import '../utils/qr_save_helper_io.dart'
    if (dart.library.html) '../utils/qr_save_helper_web.dart';

const String kTeacherTelegramUsername = 'David_Phakdiy';

/// Optional live ABA Pay link (e.g. `https://pay.ababank.com/...`).
/// When empty, tapping Pay opens the live ABA KHQR (`SOPHAKDIY PAL`) + 1-tap account copy.
const String kAbaPayWayPaymentLinkUrl = '';
const String kAbaAccountHolderName = 'SOPHAKDIY PAL';
const String kAbaUsdAccountNumber = '500390528';
const String kAbaKhrAccountNumber = '014166825';
const int kStarsPerUnitUnlock = 50;
const int kDiamondsPerUnitUnlock = 3;
const int kProUnitUnlockCreditLimit = 20;

/// Bakan High School 50% Off Promo Code (case-insensitive match, never printed in student UI).
const bool kEnableBakanPromoCode = true;
const String kBakanPromoCode = 'DAVIDEG11';

bool isValidBakanPromoCode(String raw) =>
    kEnableBakanPromoCode && raw.trim().toUpperCase() == kBakanPromoCode;

/// Bright frosted white/sky-blue glass card with crisp sky border and soft elevation shadow.
class _FrostedGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? fillColor;
  final Gradient? gradient;
  final Color borderColor;
  final double borderWidth;
  final Color? shadowColor;
  final double blurSigma;
  final VoidCallback? onTap;
  final Key? inkWellKey;

  const _FrostedGlassCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.borderRadius = 20,
    this.fillColor,
    this.gradient,
    this.borderColor = const Color(0xFFBAE6FD),
    this.borderWidth = 1.4,
    this.shadowColor,
    this.blurSigma = 8,
    this.onTap,
    this.inkWellKey,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final effectiveShadow =
        shadowColor ?? const Color(0xFF0284C7).withValues(alpha: 0.08);
    final content = Padding(padding: padding, child: child);

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: effectiveShadow,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: gradient == null
                  ? (fillColor ?? Colors.white.withValues(alpha: 0.88))
                  : null,
              gradient: gradient,
              borderRadius: radius,
              border: Border.all(color: borderColor, width: borderWidth),
            ),
            child: onTap != null || inkWellKey != null
                ? Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      key: inkWellKey,
                      borderRadius: radius,
                      onTap: onTap,
                      child: content,
                    ),
                  )
                : content,
          ),
        ),
      ),
    );
  }
}

/// Opens the live ABA KHQR (`SOPHAKDIY PAL`) full-screen in a bright frosted
/// white & sky-blue glass card with 1-tap USD/KHR account copy buttons so
/// students can scan or transfer immediately in ABA Mobile.
Future<void> showLiveAbaKhqrPaymentDialog(
  BuildContext context, {
  required String amountLabel,
  required String itemLabel,
}) async {
  await showDialog<void>(
    context: context,
    barrierColor: const Color(0xFF0F172A).withValues(alpha: 0.36),
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(14),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: _FrostedGlassCard(
          padding: const EdgeInsets.all(16),
          borderRadius: 24,
          blurSigma: 12,
          borderColor: const Color(0xFFBAE6FD),
          borderWidth: 1.5,
          shadowColor: const Color(0xFF0284C7).withValues(alpha: 0.16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: 0.96),
              const Color(0xFFF0F9FF).withValues(alpha: 0.95),
              const Color(0xFFE0F2FE).withValues(alpha: 0.92),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Crisp Bright Glass Header Bar
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.90),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFDBEAFE)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F2FE),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFBAE6FD)),
                        ),
                        child: const Icon(
                          Icons.qr_code_2_rounded,
                          color: Color(0xFF005C7A),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'ABA KHQR',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 15.5,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            Text(
                              itemLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                color: Color(0xFF0284C7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0284C7),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          amountLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xFFF0F9FF),
                          foregroundColor: const Color(0xFF0F172A),
                        ),
                        icon: const Icon(Icons.close_rounded, size: 20),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Pure White Framed ABA KHQR with Pinch-to-Zoom
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFFBAE6FD),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0284C7).withValues(alpha: 0.10),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 360),
                        child: InteractiveViewer(
                          minScale: 1.0,
                          maxScale: 3.5,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              'assets/aba_qr_pal_sophakdiy.jpg',
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.pinch_rounded,
                            size: 14,
                            color: Color(0xFF0284C7),
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Pinch to zoom • ពង្រីក QR',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF334155),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Crisp Price & Transfer Instructions Strip
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.90),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFDBEAFE)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Scan with ABA Mobile or transfer $amountLabel to:',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        kAbaAccountHolderName,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.4,
                          color: Color(0xFF005C7A),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // 1-Tap USD / KHR Account Copy Buttons
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF005C7A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            vertical: 11,
                            horizontal: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          await Clipboard.setData(
                            const ClipboardData(text: kAbaUsdAccountNumber),
                          );
                          if (!ctx.mounted) return;
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Copied ABA USD Account: 500 390 528 (SOPHAKDIY PAL)',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded, size: 15),
                        label: const Text(
                          'USD: 500 390 528',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.92),
                          foregroundColor: const Color(0xFF005C7A),
                          side: const BorderSide(
                            color: Color(0xFF005C7A),
                            width: 1.4,
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 11,
                            horizontal: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          await Clipboard.setData(
                            const ClipboardData(text: kAbaKhrAccountNumber),
                          );
                          if (!ctx.mounted) return;
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Copied ABA KHR Account: 014 166 825 (SOPHAKDIY PAL)',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded, size: 15),
                        label: const Text(
                          'KHR: 014 166 825',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Save QR to Gallery CTA
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF059669),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    onPressed: () async {
                      try {
                        final savedLocation = await saveAbaQrScreenshot();
                        if (!ctx.mounted) return;
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(
                            backgroundColor: const Color(0xFF059669),
                            content: Text(
                              '📸 QR saved to $savedLocation! Open ABA Mobile → Scan QR → Upload from Gallery.',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        );
                      } catch (_) {
                        if (!ctx.mounted) return;
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content: Text(
                              '📸 Take a screenshot of this QR, then open ABA Mobile → Scan QR → Upload from Gallery.',
                            ),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: const Text(
                      'Save QR to Gallery • រក្សាទុក QR',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Clean Full-Screen, ZERO-TABS Bilingual Unit Unlock Page:
/// - Main Hero: My ABA KHQR + Payment ($1.00 / $0.50 w/ Promo) + 2 Separate Telegram Sends (1. Info Msg, 2. ID Only) + 8-Char Key
/// - PRO Users Only: Exact Credits Tracker (Used X / 20 • Left Y / 20) + 1-Tap Instant Unlock
/// - Clickable Rewards Row: ⭐ 50 Stars | 💎 3 Diamonds + compact 👑 Upgrade to PRO link
class UnitUnlockDialog extends StatefulWidget {
  final int unitNumber;
  final String unitTitle;
  final int currentStars;
  final int currentDiamonds;
  final String deviceRequestId;
  final String? proDeviceId;
  final bool isTeacher;
  final bool isProUser;
  final int proCreditsRemaining;
  final Future<bool> Function(String activationKey) onUnlockWithKey;
  final Future<bool> Function() onUnlockWithStars;
  final Future<bool> Function() onUnlockWithDiamonds;
  final Future<bool> Function()? onUnlockWithProCredit;
  final Future<bool> Function()? onUpgradeToPro;
  final VoidCallback? onTeacherBypass;
  final Future<bool> Function(String url)? onOpenExternalUrl;

  const UnitUnlockDialog({
    super.key,
    required this.unitNumber,
    required this.unitTitle,
    required this.currentStars,
    required this.currentDiamonds,
    required this.deviceRequestId,
    this.proDeviceId,
    this.isTeacher = false,
    this.isProUser = false,
    this.proCreditsRemaining = 0,
    required this.onUnlockWithKey,
    required this.onUnlockWithStars,
    required this.onUnlockWithDiamonds,
    this.onUnlockWithProCredit,
    this.onUpgradeToPro,
    this.onTeacherBypass,
    this.onOpenExternalUrl,
  });

  @override
  State<UnitUnlockDialog> createState() => _UnitUnlockDialogState();
}

class _UnitUnlockDialogState extends State<UnitUnlockDialog> {
  final TextEditingController _activationKeyController =
      TextEditingController();
  final TextEditingController _promoCodeController = TextEditingController();
  bool _isVerifying = false;
  String? _keyError;
  bool _promoApplied = false;
  String? _promoError;
  bool _copied = false;
  int _paymentStep = 0; // 0 = Screen 1 (Tier + QR + Promo + Next), 1 = Screen 2 (ID + Send + 8-Char Key + Unlock)
  bool _selectedProTier = false; // false = Standard ($1), true = PRO ($3)

  String get _activeRequestId {
    if (_selectedProTier &&
        widget.proDeviceId != null &&
        widget.proDeviceId!.trim().isNotEmpty) {
      return widget.proDeviceId!.trim();
    }
    return widget.deviceRequestId;
  }

  @override
  void dispose() {
    _activationKeyController.dispose();
    _promoCodeController.dispose();
    super.dispose();
  }

  void _applyPromoCode() {
    final raw = _promoCodeController.text.trim();
    if (raw.isEmpty) {
      setState(() {
        _promoApplied = false;
        _promoError = null;
      });
      return;
    }
    if (isValidBakanPromoCode(raw)) {
      setState(() {
        _promoApplied = true;
        _promoError = null;
      });
    } else {
      setState(() {
        _promoApplied = false;
        _promoError = 'Invalid promo code / លេខកូដមិនត្រឹមត្រូវ';
      });
    }
  }

  void _copyRequestId() {
    Clipboard.setData(ClipboardData(text: _activeRequestId));
    setState(() => _copied = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _selectedProTier
              ? '✓ PRO ID Copied ($_activeRequestId)!'
              : '✓ Standard ID Copied ($_activeRequestId)!',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  Future<void> _pasteKey() async {
    final data = await Clipboard.getData('text/plain');
    if (data?.text != null && data!.text!.trim().isNotEmpty) {
      setState(() {
        _activationKeyController.text = data.text!.trim();
        _keyError = null;
      });
    }
  }

  Future<void> _submitActivationKey() async {
    final key = _activationKeyController.text.trim();
    if (key.isEmpty) {
      setState(() => _keyError = 'Enter 8-character key / បញ្ចូលលេខកូដ ៨ ខ្ទង់');
      return;
    }
    setState(() {
      _isVerifying = true;
      _keyError = null;
    });

    final success = await widget.onUnlockWithKey(key);
    if (!mounted) return;
    setState(() => _isVerifying = false);

    if (success) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _keyError =
            'Invalid key for this device / លេខកូដមិនត្រឹមត្រូវសម្រាប់ទូរស័ព្ទនេះ';
      });
    }
  }

  Future<void> _launchTelegramText(String text, String fallbackMsg) async {
    final encoded = Uri.encodeComponent(text);
    final telegramUrl = 'https://t.me/$kTeacherTelegramUsername?text=$encoded';
    try {
      bool launched = false;
      if (widget.onOpenExternalUrl != null) {
        launched = await widget.onOpenExternalUrl!(telegramUrl);
      } else {
        const channel = MethodChannel('vocab_bank/tts');
        launched = (await channel.invokeMethod<bool>(
              'openBrowserUrl',
              {'url': telegramUrl},
            )) ??
            false;
      }
      if (!launched && mounted) {
        await Clipboard.setData(ClipboardData(text: text));
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(fallbackMsg)),
        );
      }
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(fallbackMsg)),
        );
      }
    }
  }

  /// Message 1: Clean short payment message (no ID mixed in!).
  Future<void> _sendPaymentMessageToTelegram() async {
    final msg = _selectedProTier
        ? 'Hello Teacher, I paid ${_promoApplied ? '\$1.50 USD (50% OFF)' : '\$3.00 USD'} for PRO Mode (English Grade 11).'
        : 'Hello Teacher, I paid ${_promoApplied ? '\$0.50 USD (50% OFF)' : '\$1.00 USD'} for Standard Mode (English Grade 11).';
    await _launchTelegramText(
      msg,
      'Message copied! Paste in Telegram @$kTeacherTelegramUsername.',
    );
  }

  /// Message 2: Pure Request ID ONLY so Teacher can 1-tap Copy directly into EG11 Key Gen!
  Future<void> _sendPureIdToTelegram() async {
    final id = _activeRequestId;
    await Clipboard.setData(ClipboardData(text: id));
    if (mounted) setState(() => _copied = true);
    await _launchTelegramText(
      id,
      'ID copied ($id)! Paste in Telegram @$kTeacherTelegramUsername.',
    );
  }

  Future<void> _saveQrToGallery() async {
    try {
      final savedLocation = await saveAbaQrScreenshot();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF059669),
          content: Text(
            '📸 QR saved ($savedLocation)! Open ABA Mobile → Scan QR → Upload.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('📸 Take a screenshot of the QR and upload in ABA Mobile.'),
        ),
      );
    }
  }

  Future<void> _confirmAndUnlockWithStars() async {
    if (widget.currentStars < kStarsPerUnitUnlock) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Need ${kStarsPerUnitUnlock - widget.currentStars} more ⭐ Stars (50 ⭐ = 1 Unit).',
          ),
        ),
      );
      return;
    }
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFBAE6FD), width: 1.4),
        ),
        title: const Text(
          'Unlock with 50 ⭐ Stars?',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Text(
          'Use $kStarsPerUnitUnlock ⭐ to unlock Unit ${widget.unitNumber}?\n'
          'Balance: ${widget.currentStars} → ${widget.currentStars - kStarsPerUnitUnlock} ⭐',
          style: const TextStyle(
            color: Color(0xFF334155),
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF475569),
            ),
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB45309),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Unlock ($kStarsPerUnitUnlock ⭐)',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    setState(() => _isVerifying = true);
    final ok = await widget.onUnlockWithStars();
    if (!mounted) return;
    setState(() => _isVerifying = false);
    if (ok) Navigator.of(context).pop(true);
  }

  Future<void> _confirmAndUnlockWithDiamonds() async {
    if (widget.currentDiamonds < kDiamondsPerUnitUnlock) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Need ${kDiamondsPerUnitUnlock - widget.currentDiamonds} more 💎 Diamonds (3 💎 = 1 Unit).',
          ),
        ),
      );
      return;
    }
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFBAE6FD), width: 1.4),
        ),
        title: const Text(
          'Unlock with 3 💎 Diamonds?',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Text(
          'Use $kDiamondsPerUnitUnlock 💎 to unlock Unit ${widget.unitNumber}?\n'
          'Balance: ${widget.currentDiamonds} → ${widget.currentDiamonds - kDiamondsPerUnitUnlock} 💎',
          style: const TextStyle(
            color: Color(0xFF334155),
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF475569),
            ),
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0284C7),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Unlock ($kDiamondsPerUnitUnlock 💎)',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    setState(() => _isVerifying = true);
    final ok = await widget.onUnlockWithDiamonds();
    if (!mounted) return;
    setState(() => _isVerifying = false);
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final effectivePrice = _promoApplied ? '\$0.50' : '\$1.00';
    final proUsed = (kProUnitUnlockCreditLimit - widget.proCreditsRemaining)
        .clamp(0, kProUnitUnlockCreditLimit);
    final hasStars = widget.currentStars >= kStarsPerUnitUnlock;
    final hasDiamonds = widget.currentDiamonds >= kDiamondsPerUnitUnlock;

    final skyInputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFBAE6FD), width: 1.3),
    );
    final skyFocusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFF0284C7), width: 1.8),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF0F9FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAFC).withValues(alpha: 0.94),
        foregroundColor: const Color(0xFF0F172A),
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: const Color(0xFFDBEAFE),
          ),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFE0F2FE),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFBAE6FD)),
              ),
              child: const Icon(
                Icons.lock_open_rounded,
                color: Color(0xFF0284C7),
                size: 18,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                _paymentStep == 0
                    ? 'Payment • ការបង់ប្រាក់'
                    : 'Unlock • បើកសោ',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontWeight: FontWeight.w900,
                  fontSize: 15.5,
                ),
              ),
            ),
          ],
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF0F9FF),
              Color(0xFFE0F2FE),
              Color(0xFFFFFFFF),
            ],
            stops: [0.0, 0.48, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Soft luminous sky-blue frosted light accents behind glass cards
            Positioned(
              top: -80,
              right: -70,
              child: IgnorePointer(
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF38BDF8).withValues(alpha: 0.18),
                        const Color(0xFF38BDF8).withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 260,
              left: -90,
              child: IgnorePointer(
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF7DD3FC).withValues(alpha: 0.20),
                        const Color(0xFF7DD3FC).withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
                    children: [
                      // 0. PRO USERS ONLY: Exact Credits Used & Left + Instant 1-Tap Unlock
                      if (widget.isProUser) ...[
                        _FrostedGlassCard(
                          padding: const EdgeInsets.all(15),
                          margin: const EdgeInsets.only(bottom: 14),
                          borderRadius: 20,
                          borderColor:
                              const Color(0xFFF59E0B).withValues(alpha: 0.60),
                          borderWidth: 1.5,
                          shadowColor:
                              const Color(0xFFB45309).withValues(alpha: 0.10),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.94),
                              const Color(0xFFFFFBEB).withValues(alpha: 0.94),
                              const Color(0xFFFEF3C7).withValues(alpha: 0.86),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFEF3C7),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFFFCD34D),
                                      ),
                                    ),
                                    child: const Text(
                                      '👑',
                                      style: TextStyle(fontSize: 18),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'PRO Credits: Used $proUsed / $kProUnitUnlockCreditLimit  •  Left ${widget.proCreditsRemaining}',
                                          style: const TextStyle(
                                            color: Color(0xFF0F172A),
                                            fontWeight: FontWeight.w900,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'ប្រើអស់: $proUsed / $kProUnitUnlockCreditLimit  •  នៅសល់: ${widget.proCreditsRemaining}',
                                          style: const TextStyle(
                                            color: Color(0xFFB45309),
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (widget.proCreditsRemaining > 0 &&
                                  widget.onUnlockWithProCredit != null) ...[
                                const SizedBox(height: 12),
                                FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFFB45309),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                  ),
                                  onPressed: _isVerifying
                                      ? null
                                      : () async {
                                          setState(() => _isVerifying = true);
                                          final ok = await widget
                                              .onUnlockWithProCredit!();
                                          if (!mounted) return;
                                          setState(() => _isVerifying = false);
                                          if (ok && context.mounted) {
                                            Navigator.of(context).pop(true);
                                          }
                                        },
                                  icon: const Icon(Icons.bolt_rounded, size: 19),
                                  label: Text(
                                    'Unlock Unit ${widget.unitNumber} Now (Use 1 PRO Credit)',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],

                      // 1. MAIN HERO: MY ABA KHQR + WHOLE BOOK PAYMENT ($1.00 / $0.50 w/ Promo)
                      _FrostedGlassCard(
                        padding: const EdgeInsets.all(16),
                        borderRadius: 22,
                        fillColor: Colors.white.withValues(alpha: 0.88),
                        borderColor: const Color(0xFFBAE6FD),
                        borderWidth: 1.5,
                        shadowColor:
                            const Color(0xFF0284C7).withValues(alpha: 0.08),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_paymentStep == 0) ...[
                            // Top Compact 50 Stars & 3 Diamonds Reward Pills
                            Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(14),
                                    onTap: _isVerifying || widget.currentStars < 50
                                        ? null
                                        : () async {
                                            setState(() => _isVerifying = true);
                                            final ok = await widget
                                                .onUnlockWithStars();
                                            if (!mounted) return;
                                            setState(() => _isVerifying = false);
                                            if (ok && context.mounted) {
                                              Navigator.of(context).pop(true);
                                            }
                                          },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 9,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFFBEB),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: const Color(0xFFFCD34D),
                                          width: 1.3,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.star_rounded,
                                            size: 18,
                                            color: Color(0xFFD97706),
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            '50 Stars (${widget.currentStars}★)',
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w900,
                                              color: Color(0xFF92400E),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(14),
                                    onTap: _isVerifying || widget.currentDiamonds < 3
                                        ? null
                                        : () async {
                                            setState(() => _isVerifying = true);
                                            final ok = await widget
                                                .onUnlockWithDiamonds();
                                            if (!mounted) return;
                                            setState(() => _isVerifying = false);
                                            if (ok && context.mounted) {
                                              Navigator.of(context).pop(true);
                                            }
                                          },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 9,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF0F9FF),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: const Color(0xFF7DD3FC),
                                          width: 1.3,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.diamond_rounded,
                                            size: 17,
                                            color: Color(0xFF0284C7),
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            '3 Diamonds (${widget.currentDiamonds}💎)',
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w900,
                                              color: Color(0xFF0369A1),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Side-by-Side Tier Selector: Standard ($1) on Left, PRO ($3) on Right
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => setState(
                                        () => _selectedProTier = false),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: !_selectedProTier
                                            ? const Color(0xFFE0F2FE)
                                            : const Color(0xFFF8FAFC),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: !_selectedProTier
                                              ? const Color(0xFF0284C7)
                                              : const Color(0xFFCBD5E1),
                                          width: !_selectedProTier ? 2.2 : 1.2,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          const Text(
                                            'Standard',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w900,
                                              color: Color(0xFF0F172A),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _promoApplied ? '\$0.50' : '\$1.00',
                                            style: const TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w900,
                                              color: Color(0xFF0284C7),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => setState(
                                        () => _selectedProTier = true),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _selectedProTier
                                            ? const Color(0xFFFEF3C7)
                                            : const Color(0xFFF8FAFC),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: _selectedProTier
                                              ? const Color(0xFFD97706)
                                              : const Color(0xFFCBD5E1),
                                          width: _selectedProTier ? 2.2 : 1.2,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          const Text(
                                            'PRO 👑',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w900,
                                              color: Color(0xFF0F172A),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _promoApplied ? '\$1.50' : '\$3.00',
                                            style: const TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w900,
                                              color: Color(0xFFB45309),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            if (kIsPlayStoreBuild) ...[
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF0284C7),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                icon: const Icon(Icons.shopping_bag_rounded, size: 20),
                                label: Text(
                                  'Unlock Standard via Google Play (${PlayBillingService.instance.displayPrice(kPlayProductStandard, '\$1.00')})',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14,
                                  ),
                                ),
                                onPressed: () async {
                                  final err = await PlayBillingService.instance
                                      .buyProduct(kPlayProductStandard);
                                  if (err != null && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(err)),
                                    );
                                  }
                                },
                              ),
                              const SizedBox(height: 8),
                              OutlinedButton.icon(
                                icon: const Icon(Icons.restore_rounded, size: 18),
                                label: const Text('Restore Google Play Purchase'),
                                onPressed: () async {
                                  await PlayBillingService.instance
                                      .restorePurchases();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Checking Google Play for previous purchases...',
                                        ),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ] else ...[
                            // Prominent ABA KHQR Image (Tap to Zoom)
                            Center(
                              child: GestureDetector(
                                onTap: () => showLiveAbaKhqrPaymentDialog(
                                  context,
                                  amountLabel: effectivePrice,
                                  itemLabel: 'Whole Book',
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: const Color(0xFFBAE6FD),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF0284C7)
                                            .withValues(alpha: 0.10),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxHeight: 230,
                                        ),
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          child: Image.asset(
                                            'assets/aba_qr_pal_sophakdiy.jpg',
                                            fit: BoxFit.contain,
                                            filterQuality: FilterQuality.high,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.zoom_in_rounded,
                                            size: 14,
                                            color: Color(0xFF0284C7),
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'Tap QR to zoom • ចុចដើម្បីពង្រីក',
                                            style: TextStyle(
                                              color: Color(0xFF0284C7),
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // 1-Tap Account Copy & Save QR Row
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                        horizontal: 8,
                                      ),
                                      backgroundColor: const Color(0xFF005C7A),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () {
                                      Clipboard.setData(
                                        const ClipboardData(
                                          text: kAbaUsdAccountNumber,
                                        ),
                                      );
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content:
                                              Text('Copied USD: 500 390 528'),
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.copy_rounded,
                                      size: 15,
                                    ),
                                    label: const Text(
                                      'USD 500390528',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                        horizontal: 8,
                                      ),
                                      backgroundColor: const Color(0xFFECFDF5),
                                      foregroundColor: const Color(0xFF059669),
                                      side: const BorderSide(
                                        color: Color(0xFF6EE7B7),
                                        width: 1.4,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: _saveQrToGallery,
                                    icon: const Icon(
                                      Icons.download_rounded,
                                      size: 16,
                                    ),
                                    label: const Text(
                                      'Save QR',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // Optional Promo Code Row (Code Never Shown!)
                            if (kEnableBakanPromoCode) ...[
                              const SizedBox(height: 12),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _promoCodeController,
                                      style: const TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13.5,
                                      ),
                                      textCapitalization:
                                          TextCapitalization.characters,
                                      decoration: InputDecoration(
                                        hintText:
                                            'Promo Code (Optional) / លេខកូដបញ្ចុះតម្លៃ',
                                        hintStyle: const TextStyle(
                                          color: Color(0xFF64748B),
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                        ),
                                        errorText: _promoError,
                                        isDense: true,
                                        filled: true,
                                        fillColor: const Color(0xFFF8FAFC),
                                        enabledBorder: skyInputBorder,
                                        focusedBorder: skyFocusedBorder,
                                        border: skyInputBorder,
                                      ),
                                      onChanged: (_) {
                                        if (_promoError != null) {
                                          setState(() => _promoError = null);
                                        }
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: _promoApplied
                                          ? const Color(0xFF059669)
                                          : const Color(0xFFE0F2FE),
                                      foregroundColor: _promoApplied
                                          ? Colors.white
                                          : const Color(0xFF0284C7),
                                      elevation: 0,
                                      side: BorderSide(
                                        color: _promoApplied
                                            ? const Color(0xFF059669)
                                            : const Color(0xFF7DD3FC),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: _applyPromoCode,
                                    child: Text(
                                      _promoApplied ? '✓ 50%' : 'Apply',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            ],
                            const SizedBox(height: 16),
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF38BDF8), Color(0xFF0284C7)],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF0284C7)
                                        .withValues(alpha: 0.38),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size.fromHeight(54),
                                  shape: const StadiumBorder(),
                                ),
                                onPressed: () =>
                                    setState(() => _paymentStep = 1),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Next • បន្ទាប់',
                                      style: TextStyle(
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Icon(Icons.arrow_forward_rounded, size: 20),
                                  ],
                                ),
                              ),
                            ),
                            ] else ...[
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton.icon(
                                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                                label: const Text(
                                  'Back to QR • ត្រឡប់ទៅ QR',
                                  style: TextStyle(fontWeight: FontWeight.w800),
                                ),
                                onPressed: () =>
                                    setState(() => _paymentStep = 0),
                              ),
                            ),
                            const SizedBox(height: 6),

                            // Request ID Box + Copy
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0F9FF),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: const Color(0xFFBAE6FD),
                                  width: 1.3,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _selectedProTier
                                              ? 'YOUR PRO ID • លេខសម្គាល់ PRO'
                                              : 'YOUR STANDARD ID • លេខសម្គាល់ទូរស័ព្ទ',
                                          style: TextStyle(
                                            color: _selectedProTier
                                                ? const Color(0xFFB45309)
                                                : const Color(0xFF0284C7),
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 0.4,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        SelectableText(
                                          _activeRequestId,
                                          style: const TextStyle(
                                            color: Color(0xFF0F172A),
                                            fontFamily: 'monospace',
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: _copied
                                          ? const Color(0xFF059669)
                                          : const Color(0xFFE0F2FE),
                                      foregroundColor: _copied
                                          ? Colors.white
                                          : const Color(0xFF0284C7),
                                      elevation: 0,
                                      side: BorderSide(
                                        color: _copied
                                            ? const Color(0xFF059669)
                                            : const Color(0xFF7DD3FC),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 9,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(11),
                                      ),
                                    ),
                                    onPressed: _copyRequestId,
                                    icon: Icon(
                                      _copied
                                          ? Icons.check_rounded
                                          : Icons.copy_rounded,
                                      size: 15,
                                    ),
                                    label: Text(
                                      _copied ? 'Copied' : 'Copy',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 11),

                            // 2 Separate Clean Telegram Send Buttons (1. Payment Msg, 2. Pure ID Only!)
                            const Padding(
                              padding: EdgeInsets.only(bottom: 6),
                              child: Text(
                                'Send to Teacher @$kTeacherTelegramUsername on Telegram:',
                                style: TextStyle(
                                  color: Color(0xFF334155),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFF0284C7),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                        horizontal: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: _sendPaymentMessageToTelegram,
                                    icon: const Icon(
                                      Icons.chat_rounded,
                                      size: 16,
                                    ),
                                    label: const Text(
                                      '1. Send Msg',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: FilledButton.icon(
                                    key: const Key(
                                      'send_request_id_telegram_btn',
                                    ),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFF005C7A),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                        horizontal: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: _sendPureIdToTelegram,
                                    icon: const Icon(
                                      Icons.send_rounded,
                                      size: 16,
                                    ),
                                    label: const Text(
                                      '2. Send ID Only',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 13),
                              child: Divider(
                                height: 1,
                                color: Color(0xFFDBEAFE),
                              ),
                            ),

                            // Enter 8-Char Activation Key / Student-Name Recovery Key + Unlock Button
                            TextField(
                              controller: _activationKeyController,
                              style: const TextStyle(
                                color: Color(0xFF0F172A),
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                                letterSpacing: 1.5,
                              ),
                              textCapitalization: TextCapitalization.characters,
                              autocorrect: false,
                              decoration: InputDecoration(
                                hintText:
                                    '8-Character Key / លេខកូដបើកសោ ៨ ខ្ទង់',
                                hintStyle: const TextStyle(
                                  color: Color(0xFF64748B),
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0,
                                  fontSize: 12.5,
                                ),
                                errorText: _keyError,
                                filled: true,
                                fillColor: const Color(0xFFF8FAFC),
                                prefixIcon: const Icon(
                                  Icons.vpn_key_rounded,
                                  color: Color(0xFF0284C7),
                                  size: 19,
                                ),
                                suffixIcon: TextButton(
                                  style: TextButton.styleFrom(
                                    foregroundColor: const Color(0xFF0284C7),
                                  ),
                                  onPressed: _pasteKey,
                                  child: const Text(
                                    'Paste',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w900),
                                  ),
                                ),
                                enabledBorder: skyInputBorder,
                                focusedBorder: skyFocusedBorder,
                                border: skyInputBorder,
                              ),
                              onChanged: (_) {
                                if (_keyError != null) {
                                  setState(() => _keyError = null);
                                }
                              },
                            ),
                            const SizedBox(height: 5),
                            const Text(
                              'Supports Device Key & Student-Name Recovery Key • គាំទ្រកូដទូរស័ព្ទ និងកូដស្តារឈ្មោះសិស្ស',
                              style: TextStyle(
                                color: Color(0xFF334155),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF059669),
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 13.5),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(13),
                                ),
                              ),
                              onPressed:
                                  _isVerifying ? null : _submitActivationKey,
                              icon: _isVerifying
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.lock_open_rounded,
                                      size: 19,
                                    ),
                              label: const Text(
                                'Unlock • បើកសោ',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            ],
                          ],
                        ),
                      ),

                      // Teacher Free Bypass
                      if (widget.isTeacher &&
                          widget.onTeacherBypass != null) ...[
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.88),
                            foregroundColor: const Color(0xFF0284C7),
                            side: const BorderSide(
                              color: Color(0xFF7DD3FC),
                              width: 1.4,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          onPressed: () {
                            widget.onTeacherBypass?.call();
                            Navigator.of(context).pop(true);
                          },
                          icon: const Icon(Icons.school_rounded, size: 18),
                          label: const Text(
                            'Teacher Free Bypass',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lightweight student record for the Teacher Activation Key Generator ("Sell & Lock").
class KeyGenStudentOption {
  final String studentId;
  String studentName;
  String className;
  final String deviceId;

  KeyGenStudentOption({
    required this.studentId,
    required this.studentName,
    required this.className,
    this.deviceId = '',
  });
}

/// Dialog for Teachers to generate the 8-character activation key for any student's Request ID,
/// filter by Grade (11A–11G), auto-sync student name/Device ID from Student ID, and edit student names.
class TeacherActivationCodeGeneratorDialog extends StatefulWidget {
  final int initialUnitNumber;
  final List<KeyGenStudentOption> students;
  final Future<void> Function(
    String oldName,
    String newName,
    String className,
    String studentId,
  )? onSaveStudentInfo;

  const TeacherActivationCodeGeneratorDialog({
    super.key,
    this.initialUnitNumber = 2,
    this.students = const [],
    this.onSaveStudentInfo,
  });

  @override
  State<TeacherActivationCodeGeneratorDialog> createState() =>
      _TeacherActivationCodeGeneratorDialogState();
}

class _TeacherActivationCodeGeneratorDialogState
    extends State<TeacherActivationCodeGeneratorDialog> {
  static const String _kAllClasses = 'ALL';
  late int _selectedUnit;
  bool _isProKeyMode = false;
  bool _isScholarshipMode = false;
  final TextEditingController _requestIdCtrl = TextEditingController();
  final TextEditingController _studentIdCtrl = TextEditingController();
  final TextEditingController _studentNameCtrl = TextEditingController();

  late List<KeyGenStudentOption> _allStudents;
  String _selectedClass = _kAllClasses;
  String? _selectedStudentKey;
  String _originalSelectedName = '';
  bool _savingName = false;
  String _generatedKey = '';
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _selectedUnit = widget.initialUnitNumber.clamp(2, 35);
    _initStudents();
  }

  void _initStudents() {
    final mapByKey = <String, KeyGenStudentOption>{};
    final idSet = <String>{};
    for (final s in widget.students) {
      final cleanId = s.studentId.trim();
      final cleanName = s.studentName.trim();
      if (cleanName.isEmpty && cleanId.isEmpty) continue;
      final cls = _normalizeGradeClass(s.className);
      final opt = KeyGenStudentOption(
        studentId: cleanId,
        studentName: cleanName,
        className: cls,
        deviceId: s.deviceId.trim(),
      );
      mapByKey[_optionKey(opt)] = opt;
      if (cleanId.isNotEmpty) idSet.add(cleanId.toLowerCase());
    }
    for (final seed in kAllBakanGrade11Students) {
      final cleanId = seed.studentId.trim();
      final cleanName = seed.name.trim();
      if (cleanId.isNotEmpty && idSet.contains(cleanId.toLowerCase())) continue;
      if (mapByKey.values.any((o) => o.studentName.toLowerCase() == cleanName.toLowerCase())) {
        continue;
      }
      final opt = KeyGenStudentOption(
        studentId: cleanId,
        studentName: cleanName,
        className: _normalizeGradeClass(seed.className),
      );
      mapByKey[_optionKey(opt)] = opt;
    }
    _allStudents = mapByKey.values.toList();
    _allStudents.sort((a, b) {
      final cc = a.className.compareTo(b.className);
      if (cc != 0) return cc;
      final ic = a.studentId.compareTo(b.studentId);
      if (ic != 0) return ic;
      return a.studentName.toLowerCase().compareTo(b.studentName.toLowerCase());
    });
  }

  static String _normalizeGradeClass(String raw) {
    final up = raw.trim().toUpperCase();
    for (final c in kDefaultSevenClasses) {
      if (up == c || up.contains(c)) return c;
    }
    return raw.trim();
  }

  static String _optionKey(KeyGenStudentOption o) =>
      '${o.studentId.trim()}|${o.studentName.trim().toLowerCase()}';

  List<KeyGenStudentOption> get _filteredStudents {
    if (_selectedClass == _kAllClasses) return _allStudents;
    return _allStudents
        .where((s) => _normalizeGradeClass(s.className) == _selectedClass)
        .toList();
  }

  KeyGenStudentOption? get _currentStudent {
    if (_selectedStudentKey == null) return null;
    for (final s in _allStudents) {
      if (_optionKey(s) == _selectedStudentKey) return s;
    }
    return null;
  }

  void _selectStudent(KeyGenStudentOption s, {bool keepStudentIdText = false}) {
    setState(() {
      final normCls = _normalizeGradeClass(s.className);
      if (kDefaultSevenClasses.contains(normCls)) {
        _selectedClass = normCls;
      }
      _selectedStudentKey = _optionKey(s);
      _originalSelectedName = s.studentName;
      if (!keepStudentIdText) {
        _studentIdCtrl.text = s.studentId;
      }
      _studentNameCtrl.text = s.studentName;
      if (s.deviceId.trim().isNotEmpty) {
        final rawDev = s.deviceId.trim();
        final unitMatch = RegExp(r'^EG11-U(\d+)-', caseSensitive: false).firstMatch(rawDev);
        if (unitMatch != null) {
          final u = int.tryParse(unitMatch.group(1) ?? '');
          if (u != null && u >= 2 && u <= 35) {
            _selectedUnit = u;
          }
          _requestIdCtrl.text = rawDev.toUpperCase();
        } else if (!_isProKeyMode && rawDev.toUpperCase().startsWith('DEV_')) {
          _requestIdCtrl.text = formatUnitRequestIdForDevice(
            unitNumber: _selectedUnit,
            deviceIdOrRequestId: rawDev,
          );
        } else {
          _requestIdCtrl.text = rawDev;
        }
      }
    });
    _generate();
  }

  void _onStudentIdChanged(String rawId) {
    final q = rawId.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() {
        _selectedStudentKey = null;
        _originalSelectedName = '';
      });
      return;
    }
    KeyGenStudentOption? match;
    for (final s in _allStudents) {
      if (s.studentId.trim().toLowerCase() == q) {
        match = s;
        break;
      }
    }
    if (match != null) {
      _selectStudent(match, keepStudentIdText: true);
    }
  }

  Future<void> _saveEditedStudentName() async {
    final newName = _studentNameCtrl.text.trim();
    if (newName.isEmpty) return;
    final cur = _currentStudent;
    final oldName = _originalSelectedName.trim().isNotEmpty
        ? _originalSelectedName.trim()
        : newName;
    final stuId = _studentIdCtrl.text.trim();
    final cls = _selectedClass == _kAllClasses
        ? (cur?.className.isNotEmpty == true ? cur!.className : '11A')
        : _selectedClass;
    setState(() => _savingName = true);
    try {
      await widget.onSaveStudentInfo?.call(oldName, newName, cls, stuId);
      if (!mounted) return;
      setState(() {
        if (cur != null) {
          cur.studentName = newName;
          cur.className = cls;
          _selectedStudentKey = _optionKey(cur);
        } else {
          final created = KeyGenStudentOption(
            studentId: stuId,
            studentName: newName,
            className: cls,
            deviceId: _requestIdCtrl.text.trim(),
          );
          _allStudents.add(created);
          _selectedStudentKey = _optionKey(created);
        }
        _originalSelectedName = newName;
        _savingName = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved "$newName" ($cls${stuId.isNotEmpty ? ' • ID $stuId' : ''}).'),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (_) {
      if (mounted) setState(() => _savingName = false);
    }
  }

  @override
  void dispose() {
    _requestIdCtrl.dispose();
    _studentIdCtrl.dispose();
    _studentNameCtrl.dispose();
    super.dispose();
  }

  void _syncRequestIdForCurrentMode() {
    final curDev = (_currentStudent?.deviceId ?? '').trim();
    final curText = _requestIdCtrl.text.trim();
    if (_isProKeyMode) {
      if (curDev.toUpperCase().startsWith('DEV_')) {
        _requestIdCtrl.text = curDev.toUpperCase();
      }
    } else {
      final src = curText.toUpperCase().startsWith('DEV_')
          ? curText
          : (curDev.toUpperCase().startsWith('DEV_') && curText.isEmpty ? curDev : '');
      if (src.isNotEmpty) {
        _requestIdCtrl.text = formatUnitRequestIdForDevice(
          unitNumber: _selectedUnit,
          deviceIdOrRequestId: src,
        );
      } else {
        final m = RegExp(r'^EG11-U\d+-([A-Z0-9]+)$', caseSensitive: false).firstMatch(curText);
        if (m != null) {
          _requestIdCtrl.text = 'EG11-U$_selectedUnit-${m.group(1)!.toUpperCase()}';
        }
      }
    }
  }

  void _generate({bool autoExtractFromInput = false}) {
    var reqId = _requestIdCtrl.text.trim();
    if (reqId.isEmpty) {
      setState(() => _generatedKey = '');
      return;
    }
    if (autoExtractFromInput) {
      final upper = reqId.toUpperCase();
      final unitRx = RegExp(r'EG11-U(\d+)-[A-Z0-9_]+').firstMatch(upper);
      final devRx = RegExp(r'DEV_[0-9A-Z_]+').firstMatch(upper);
      if (unitRx != null) {
        reqId = unitRx.group(0)!;
        final u = int.tryParse(unitRx.group(1) ?? '');
        if (u != null && u >= 2 && u <= 35) {
          _selectedUnit = u;
        }
      } else if (devRx != null) {
        reqId = devRx.group(0)!;
        if (!_isProKeyMode) {
          reqId = formatUnitRequestIdForDevice(
            unitNumber: _selectedUnit,
            deviceIdOrRequestId: reqId,
          );
        }
      }
      if (reqId != _requestIdCtrl.text.trim().toUpperCase()) {
        _requestIdCtrl.value = TextEditingValue(
          text: reqId,
          selection: TextSelection.collapsed(offset: reqId.length),
        );
      }
    } else {
      final unitMatch = RegExp(r'^EG11-U(\d+)-', caseSensitive: false).firstMatch(reqId);
      if (unitMatch != null) {
        final u = int.tryParse(unitMatch.group(1) ?? '');
        if (u != null && u >= 2 && u <= 35) {
          _selectedUnit = u;
        }
      } else if (!_isProKeyMode && reqId.toUpperCase().startsWith('DEV_')) {
        reqId = formatUnitRequestIdForDevice(
          unitNumber: _selectedUnit,
          deviceIdOrRequestId: reqId,
        );
        _requestIdCtrl.text = reqId;
      }
    }
    final key = _isProKeyMode
        ? generateProActivationCode(requestId: reqId)
        : generateUnitActivationCode(
            unitNumber: _selectedUnit,
            requestId: reqId,
          );
    setState(() {
      _generatedKey = key;
      _copied = false;
    });
  }

  void _copyKey() {
    if (_generatedKey.isEmpty) return;
    final clipText = _isScholarshipMode
        ? '🎓 Free Scholarship ${_isProKeyMode ? 'PRO' : 'Book'} Key (English Grade 11): $_generatedKey — No payment needed! Keep studying hard! 💪'
        : _generatedKey;
    Clipboard.setData(ClipboardData(text: clipText));
    setState(() => _copied = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isScholarshipMode
              ? '🎓 Free Scholarship key "$_generatedKey" copied with message!'
              : (_isProKeyMode
                  ? '👑 PRO Activation Key "$_generatedKey" copied to clipboard!'
                  : '📘 Activation Key "$_generatedKey" copied to clipboard!'),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredStudents;
    final validSelectedKey = filtered.any((s) => _optionKey(s) == _selectedStudentKey)
        ? _selectedStudentKey
        : null;
    final selectedClsDisplay = _selectedClass == _kAllClasses
        ? (_currentStudent?.className ?? '11A–11G')
        : _selectedClass;

    return AlertDialog(
      title: Row(
        children: [
          Icon(
            _isProKeyMode ? Icons.workspace_premium_rounded : Icons.key_rounded,
            color: _isProKeyMode
                ? const Color(0xFFD97706)
                : const Color(0xFF4F46E5),
          ),
          const SizedBox(width: 8),
          const Flexible(
            child: Text(
              'Sell & Lock • Activation Key Generator',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      selected: !_isProKeyMode,
                      onSelected: (_) {
                        setState(() {
                          _isProKeyMode = false;
                          _syncRequestIdForCurrentMode();
                        });
                        _generate();
                      },
                      selectedColor: const Color(0xFF4F46E5),
                      label: SizedBox(
                        width: double.infinity,
                        child: Text(
                          '📘 Whole Book (\$1)',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            color: !_isProKeyMode ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      selected: _isProKeyMode,
                      onSelected: (_) {
                        setState(() {
                          _isProKeyMode = true;
                          _syncRequestIdForCurrentMode();
                        });
                        _generate();
                      },
                      selectedColor: const Color(0xFFD97706),
                      label: SizedBox(
                        width: double.infinity,
                        child: Text(
                          '👑 PRO Version (\$3)',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            color: _isProKeyMode ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _isScholarshipMode
                      ? const Color(0xFFECFDF5)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _isScholarshipMode
                        ? const Color(0xFF10B981)
                        : Colors.grey.shade300,
                  ),
                ),
                child: Row(
                  children: [
                    const Text('🎓', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Free Scholarship Unlock (\$0)',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 12.5,
                              color: Color(0xFF065F46),
                            ),
                          ),
                          Text(
                            'Help a student who cannot afford to pay',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _isScholarshipMode,
                      activeThumbColor: const Color(0xFF059669),
                      onChanged: (v) => setState(() => _isScholarshipMode = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Student Sync Box: Grade (11A–11G) + Student ID Auto-Sync + Student Dropdown + Editable Name
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: DropdownButtonFormField<String>(
                            key: ValueKey('cls_$_selectedClass'),
                            initialValue: _selectedClass,
                            isExpanded: true,
                            isDense: true,
                            decoration: const InputDecoration(
                              labelText: 'Grade / Class',
                              prefixIcon: Icon(Icons.class_rounded, size: 18),
                            ),
                            items: [
                              const DropdownMenuItem(
                                value: _kAllClasses,
                                child: Text('All (11A–11G)'),
                              ),
                              ...kDefaultSevenClasses.map(
                                (c) => DropdownMenuItem(
                                  value: c,
                                  child: Text('Grade $c'),
                                ),
                              ),
                            ],
                            onChanged: (val) {
                              if (val == null) return;
                              setState(() {
                                _selectedClass = val;
                                if (_selectedStudentKey != null &&
                                    !_filteredStudents.any((s) => _optionKey(s) == _selectedStudentKey)) {
                                  _selectedStudentKey = null;
                                }
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 5,
                          child: TextField(
                            controller: _studentIdCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Student ID (Auto-Sync)',
                              hintText: 'e.g. 112026',
                              isDense: true,
                              prefixIcon: Icon(Icons.badge_outlined, size: 18),
                            ),
                            onChanged: _onStudentIdChanged,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      key: ValueKey('stu_${validSelectedKey ?? 'none'}_$_selectedClass'),
                      initialValue: validSelectedKey,
                      isExpanded: true,
                      isDense: true,
                      decoration: InputDecoration(
                        labelText: 'Select Student (${filtered.length})',
                        prefixIcon: const Icon(Icons.person_search_rounded, size: 18),
                      ),
                      items: filtered.map((s) {
                        final idPart = s.studentId.isNotEmpty ? '${s.studentId} • ' : '';
                        final syncTag = s.deviceId.isNotEmpty ? ' 📱' : '';
                        return DropdownMenuItem<String>(
                          value: _optionKey(s),
                          child: Text(
                            '$idPart${s.studentName} (${s.className})$syncTag',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val == null) return;
                        final found = filtered.where((s) => _optionKey(s) == val).firstOrNull;
                        if (found != null) {
                          _selectStudent(found);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _studentNameCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Student Name (Editable)',
                              hintText: 'Edit student name if needed',
                              isDense: true,
                              prefixIcon: Icon(Icons.edit_rounded, size: 18),
                            ),
                          ),
                        ),
                        if (widget.onSaveStudentInfo != null) ...[
                          const SizedBox(width: 8),
                          FilledButton.tonalIcon(
                            onPressed: _savingName ? null : _saveEditedStudentName,
                            icon: _savingName
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.save_rounded, size: 16),
                            label: const Text('Save'),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _requestIdCtrl,
                decoration: InputDecoration(
                  labelText: 'Student Device Request ID',
                  hintText: _isProKeyMode
                      ? 'e.g. DEV_1796622419823412_48291'
                      : 'e.g. EG11-U2-41984829',
                  prefixIcon: const Icon(Icons.perm_device_info_rounded),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.paste_rounded),
                    tooltip: 'Paste from clipboard',
                    onPressed: () async {
                      final data = await Clipboard.getData('text/plain');
                      if (data?.text != null) {
                        _requestIdCtrl.text = data!.text!.trim();
                        _generate(autoExtractFromInput: true);
                      }
                    },
                  ),
                ),
                onChanged: (_) => _generate(autoExtractFromInput: true),
              ),
              const SizedBox(height: 14),
              if (_generatedKey.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _isProKeyMode
                        ? Colors.amber.shade50
                        : Colors.indigo.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _isProKeyMode
                          ? Colors.amber.shade400
                          : Colors.indigo.shade200,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _isProKeyMode
                            ? '👑 Generated 8-Character PRO Key ($selectedClsDisplay):'
                            : '📘 Generated 8-Character Book Key ($selectedClsDisplay):',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.black54,
                        ),
                      ),
                      if (_studentNameCtrl.text.trim().isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          '${_studentNameCtrl.text.trim()}${_studentIdCtrl.text.trim().isNotEmpty ? ' • ID ${_studentIdCtrl.text.trim()}' : ''} ($selectedClsDisplay)',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      SelectableText(
                        _generatedKey,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.0,
                          color: _isProKeyMode
                              ? const Color(0xFF92400E)
                              : const Color(0xFF1E1B4B),
                        ),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _copyKey,
                        icon: Icon(_copied ? Icons.check : Icons.copy_rounded,
                            size: 16),
                        label: Text(
                          _copied
                              ? 'Copied Key'
                              : (_isProKeyMode
                                  ? 'Copy PRO Key to Send Student'
                                  : 'Copy Book Key to Send Student'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
