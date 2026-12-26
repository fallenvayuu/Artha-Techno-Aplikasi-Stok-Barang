import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Callback pelaporan progres asli ke splash screen (nilai 0.0 - 1.0).
typedef SplashProgressCallback = void Function(double progress, String status);

/// Tugas inisialisasi aplikasi yang dijalankan saat splash screen tampil.
typedef SplashLoadTask = Future<void> Function(
  SplashProgressCallback onProgress,
);

/// Splash screen teranimasi CV Artha Techno.
///
/// Seluruh animasi memakai widget & API bawaan Flutter tanpa package tambahan.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onLoad,
    required this.onCompleted,
  });

  final SplashLoadTask onLoad;
  final VoidCallback onCompleted;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const Duration _minDisplayDuration = Duration(milliseconds: 2500);
  static const Duration _entranceDuration = Duration(milliseconds: 1150);
  static const Duration _iconEntranceDuration = Duration(milliseconds: 900);
  static const Duration _breathDuration = Duration(seconds: 2);
  static const Duration _sheenDuration = Duration(milliseconds: 3600);
  static const Duration _shimmerDuration = Duration(milliseconds: 1450);
  static const Duration _waveDuration = Duration(seconds: 24);
  static const Duration _circleADuration = Duration(milliseconds: 4200);
  static const Duration _circleBDuration = Duration(milliseconds: 5600);

  static const String _statusPreparing = 'Menyiapkan aplikasi...';
  static const String _statusLoading = 'Memuat data servis...';
  static const String _statusFinishing = 'Hampir selesai...';

  // Controller masuk (ikon, teks, panel loading).
  late final AnimationController _iconEntranceController;
  late final AnimationController _contentEntranceController;

  // Controller berulang terus-menerus (dibungkus RepaintBoundary).
  late final AnimationController _breathController;
  late final AnimationController _sheenController;
  late final AnimationController _shimmerController;
  late final AnimationController _waveController;
  late final AnimationController _circleAController;
  late final AnimationController _circleBController;

  // Controller progres bar halus (0.0 -> 1.0 tanpa melompat).
  late final AnimationController _progressController;

  // Animasi turunan.
  late final Animation<double> _iconScaleEntrance;
  late final Animation<double> _iconFadeEntrance;
  late final Animation<double> _title1Progress;
  late final Animation<double> _title2Progress;
  late final Animation<double> _panelProgress;

  Timer? _creepTimer;
  Timer? _minPhaseTimer;
  Timer? _minDisplayTimer;

  double _targetProgress = 0.0;
  int _statusStage = 0; // 0: Menyiapkan, 1: Memuat, 2: Hampir selesai
  bool _loadFinished = false;
  bool _minPhaseReached = false;
  bool _minDisplayReached = false;
  bool _finalizing = false;
  bool _hasError = false;
  bool _didComplete = false;
  bool _reducedMotion = false;
  bool _started = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _iconEntranceController = AnimationController(
      vsync: this,
      duration: _iconEntranceDuration,
    );
    _contentEntranceController = AnimationController(
      vsync: this,
      duration: _entranceDuration,
    );
    _breathController = AnimationController(
      vsync: this,
      duration: _breathDuration,
    );
    _sheenController = AnimationController(
      vsync: this,
      duration: _sheenDuration,
    );
    _shimmerController = AnimationController(
      vsync: this,
      duration: _shimmerDuration,
    );
    _waveController = AnimationController(
      vsync: this,
      duration: _waveDuration,
    );
    _circleAController = AnimationController(
      vsync: this,
      duration: _circleADuration,
    );
    _circleBController = AnimationController(
      vsync: this,
      duration: _circleBDuration,
    );
    _progressController = AnimationController(
      vsync: this,
      lowerBound: 0.0,
      upperBound: 1.0,
      value: 0.0,
    );

    _iconScaleEntrance = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(
        parent: _iconEntranceController,
        curve: Curves.easeOutBack,
      ),
    );
    _iconFadeEntrance = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _iconEntranceController,
        curve: Curves.easeIn,
      ),
    );

    // Teks 1 mulai 400 ms setelah ikon (berakhir di 1000 ms).
    _title1Progress = CurvedAnimation(
      parent: _contentEntranceController,
      curve: const Interval(
        400 / 1150,
        1000 / 1150,
        curve: Curves.easeOutCubic,
      ),
    );
    // Teks 2 menyusul 150 ms kemudian (550 ms -> 1150 ms).
    _title2Progress = CurvedAnimation(
      parent: _contentEntranceController,
      curve: const Interval(
        550 / 1150,
        1.0,
        curve: Curves.easeOutCubic,
      ),
    );
    // Panel loading bar fade + naik dari bawah (480 ms -> 1080 ms).
    _panelProgress = CurvedAnimation(
      parent: _contentEntranceController,
      curve: const Interval(
        480 / 1150,
        1080 / 1150,
        curve: Curves.easeOutCubic,
      ),
    );

    _iconEntranceController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted && !_reducedMotion) {
        _breathController.repeat();
      }
    });

    _progressController.addListener(_handleProgressTick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    _reducedMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    if (_reducedMotion) {
      _iconEntranceController.value = 1.0;
      _contentEntranceController.value = 1.0;
    } else {
      _iconEntranceController.forward();
      _contentEntranceController.forward();
      _sheenController.repeat();
      _shimmerController.repeat();
      _waveController.repeat();
      _circleAController.repeat();
      _circleBController.repeat();
    }

    _startLoadingSequence();
  }

  @override
  void dispose() {
    _creepTimer?.cancel();
    _minPhaseTimer?.cancel();
    _minDisplayTimer?.cancel();
    _progressController.removeListener(_handleProgressTick);
    _iconEntranceController.dispose();
    _contentEntranceController.dispose();
    _breathController.dispose();
    _sheenController.dispose();
    _shimmerController.dispose();
    _waveController.dispose();
    _circleAController.dispose();
    _circleBController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  void _handleProgressTick() {
    final value = _progressController.value;
    final nextStage = value < 0.35
        ? 0
        : value < 0.78
            ? 1
            : 2;
    if (nextStage > _statusStage && mounted) {
      setState(() => _statusStage = nextStage);
    }
  }

  String get _statusText {
    switch (_statusStage) {
      case 0:
        return _statusPreparing;
      case 1:
        return _statusLoading;
      default:
        return _statusFinishing;
    }
  }

  void _startLoadingSequence() {
    _creepTimer?.cancel();
    _minPhaseTimer?.cancel();
    _minDisplayTimer?.cancel();

    _targetProgress = 0.0;
    _loadFinished = false;
    _minPhaseReached = false;
    _minDisplayReached = false;
    _finalizing = false;
    _didComplete = false;
    _hasError = false;
    _errorMessage = null;
    _statusStage = 0;
    _progressController.value = 0.0;

    // Timer berbasis clock Flutter agar akurat di perangkat & pengujian.
    const finalBarDurationMs = 420;
    _minPhaseTimer = Timer(
      Duration(
        milliseconds: _minDisplayDuration.inMilliseconds - finalBarDurationMs,
      ),
      () {
        _minPhaseReached = true;
        if (_loadFinished) {
          _beginFinalize();
        }
      },
    );
    _minDisplayTimer = Timer(_minDisplayDuration, () {
      _minDisplayReached = true;
      if (_progressController.value >= 0.999 &&
          _loadFinished &&
          !_hasError &&
          !_didComplete &&
          mounted) {
        _didComplete = true;
        widget.onCompleted();
      }
    });

    // Dorong progres awal halus agar bar langsung bergerak sejak frame pertama.
    _animateTargetTo(0.14);

    // Jika progres asli belum melapor, naik bertahap & berhenti di 90% sampai data selesai.
    _creepTimer = Timer.periodic(const Duration(milliseconds: 220), (_) {
      if (!mounted || _loadFinished || _hasError) return;
      if (_targetProgress < 0.90) {
        final remaining = 0.90 - _targetProgress;
        final step = math.max(0.012, remaining * 0.09);
        _animateTargetTo(math.min(0.90, _targetProgress + step));
      }
    });

    _runLoadTask();
  }

  void _animateTargetTo(double next, {int? minDurationMs}) {
    if (!mounted || _hasError) return;
    final clamped = next.clamp(0.0, 1.0);
    if (clamped <= _targetProgress) return;
    _targetProgress = clamped;

    final delta = (_targetProgress - _progressController.value).abs();
    final computedMs = (delta * 1650).round().clamp(260, 880);
    final durationMs =
        minDurationMs != null ? math.max(minDurationMs, computedMs) : computedMs;

    _progressController.animateTo(
      _targetProgress,
      duration: Duration(milliseconds: durationMs),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _runLoadTask() async {
    try {
      await widget.onLoad((progress, _) {
        if (!mounted || _hasError || _loadFinished) return;
        // Tahan maksimal 90% sampai proses memuat benar-benar selesai.
        final capped = progress.clamp(0.0, 0.90);
        _animateTargetTo(capped);
      });

      if (!mounted || _hasError) return;
      _loadFinished = true;
      _creepTimer?.cancel();

      if (_minPhaseReached) {
        await _beginFinalize();
      } else {
        // Sambil menunggu durasi minimum 2,5 detik, arahkan bar halus ke 90%.
        _animateTargetTo(0.90);
      }
    } catch (e) {
      _creepTimer?.cancel();
      _minPhaseTimer?.cancel();
      _minDisplayTimer?.cancel();
      if (!mounted) return;
      final cleaned = e.toString().replaceFirst('Exception: ', '').trim();
      setState(() {
        _hasError = true;
        _errorMessage = cleaned.isEmpty
            ? 'Gagal memuat data aplikasi. Silakan coba lagi.'
            : cleaned;
      });
    }
  }

  Future<void> _beginFinalize() async {
    if (!mounted || _hasError || _finalizing) return;
    _finalizing = true;
    const finalBarDurationMs = 420;

    // Setelah data selesai, gerakkan bar halus hingga 100%.
    if (_statusStage < 2) {
      setState(() => _statusStage = 2);
    }
    _targetProgress = 1.0;
    await _progressController.animateTo(
      1.0,
      duration: const Duration(milliseconds: finalBarDurationMs),
      curve: Curves.easeOutCubic,
    );

    if (!mounted || _hasError || _didComplete) return;
    if (_minDisplayReached) {
      _didComplete = true;
      widget.onCompleted();
    }
  }

  void _retry() {
    if (!mounted) return;
    setState(() {
      _hasError = false;
      _errorMessage = null;
      _statusStage = 0;
    });
    _startLoadingSequence();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xFF04162B),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF04162B),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final s = math.min(width / 390.0, height / 844.0).clamp(0.68, 1.32);

            final iconSize = 200.0 * s;
            final iconRadius = 52.0 * s;
            final panelWidth = math.min(280.0 * s, width - 36.0);
            final panelBottom = math.max(68.0 * s, bottomInset + 20.0);

            // Jaga agar blok ikon+judul tetap proporsional dan tidak menabrak panel loading.
            final desiredIconTop = height * (216.0 / 844.0);
            final estimatedTitlesHeight = 36.0 * s + 12.0 * s + 18.0 * s;
            final estimatedPanelHeight = _hasError ? 132.0 * s : 84.0 * s;
            final maxIconTop = height -
                panelBottom -
                estimatedPanelHeight -
                24.0 * s -
                estimatedTitlesHeight -
                48.0 * s -
                iconSize;
            final iconTop = math
                .min(desiredIconTop, math.max(24.0, maxIconTop))
                .clamp(24.0, height);
            final iconCenterY = iconTop + iconSize / 2;
            final titlesTop = iconTop + iconSize + 48.0 * s;

            return Stack(
              fit: StackFit.expand,
              children: [
                // 1. Latar gradien biru gelap persis acuan desain.
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.0, 0.48, 1.0],
                      colors: [
                        Color(0xFF04162B),
                        Color(0xFF062A4D),
                        Color(0xFF04213F),
                      ],
                    ),
                  ),
                ),

                // 2. Cahaya radial cyan, dua bola melayang, & 3 gelombang bawah.
                Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _SplashBackgroundPainter(
                        waveAnimation: _waveController,
                        circleAAnimation: _circleAController,
                        circleBAnimation: _circleBController,
                        scale: s,
                        iconCenterY: iconCenterY,
                      ),
                    ),
                  ),
                ),

                // 3. Kotak kaca berisi logo "A" (entrance + bernapas + kilau diagonal).
                Positioned(
                  top: iconTop,
                  left: (width - iconSize) / 2,
                  width: iconSize,
                  height: iconSize,
                  child: RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: Listenable.merge([
                        _iconEntranceController,
                        _breathController,
                      ]),
                      builder: (context, child) {
                        final breath = 1.0 +
                            0.03 *
                                (0.5 -
                                    0.5 *
                                        math.cos(
                                          _breathController.value *
                                              2.0 *
                                              math.pi,
                                        ));
                        final opacity = _iconFadeEntrance.value.clamp(0.0, 1.0);
                        return Opacity(
                          opacity: opacity,
                          child: Transform.scale(
                            scale: _iconScaleEntrance.value * breath,
                            child: child,
                          ),
                        );
                      },
                      child: _GlassLogoCard(
                        radius: iconRadius,
                        scale: s,
                        sheenAnimation: _sheenController,
                      ),
                    ),
                  ),
                ),

                // 4. Judul "ARTHA TECHNO" dan subjudul "CV ARTHA TECHNO".
                Positioned(
                  top: titlesTop,
                  left: 0,
                  right: 0,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedBuilder(
                        animation: _title1Progress,
                        builder: (context, child) {
                          final v = _title1Progress.value;
                          return Opacity(
                            opacity: v.clamp(0.0, 1.0),
                            child: Transform.translate(
                              offset: Offset(0, 20.0 * (1.0 - v)),
                              child: child,
                            ),
                          );
                        },
                        child: Padding(
                          padding: EdgeInsets.only(left: 4.2 * s),
                          child: Text(
                            'ARTHA TECHNO',
                            maxLines: 1,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 30.0 * s,
                              height: 36.0 / 30.0,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 4.2 * s,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 12.0 * s),
                      AnimatedBuilder(
                        animation: _title2Progress,
                        builder: (context, child) {
                          final v = _title2Progress.value;
                          return Opacity(
                            opacity: v.clamp(0.0, 1.0),
                            child: Transform.translate(
                              offset: Offset(0, 20.0 * (1.0 - v)),
                              child: child,
                            ),
                          );
                        },
                        child: Padding(
                          padding: EdgeInsets.only(left: 4.42 * s),
                          child: Text(
                            'CV ARTHA TECHNO',
                            maxLines: 1,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.0 * s,
                              height: 18.0 / 13.0,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 4.42 * s,
                              color: const Color(0xFF7FE3F5),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 5. Panel kaca loading bar / state error + tombol Coba lagi.
                Positioned(
                  left: (width - panelWidth) / 2,
                  bottom: panelBottom,
                  width: panelWidth,
                  child: AnimatedBuilder(
                    animation: _panelProgress,
                    builder: (context, child) {
                      final v = _panelProgress.value;
                      return Opacity(
                        opacity: v.clamp(0.0, 1.0),
                        child: Transform.translate(
                          offset: Offset(0, 24.0 * (1.0 - v)),
                          child: child,
                        ),
                      );
                    },
                    child: _GlassLoadingPanel(
                      scale: s,
                      hasError: _hasError,
                      errorMessage: _errorMessage,
                      statusText: _statusText,
                      progressAnimation: _progressController,
                      shimmerAnimation: _shimmerController,
                      onRetry: _retry,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Kotak kaca logo dengan blur, highlight atas, rim dalam, & sapuan kilau diagonal.
class _GlassLogoCard extends StatelessWidget {
  const _GlassLogoCard({
    required this.radius,
    required this.scale,
    required this.sheenAnimation,
  });

  final double radius;
  final double scale;
  final Animation<double> sheenAnimation;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);

    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: const Color(0x80000818),
            offset: Offset(0, 30.0 * scale),
            blurRadius: 60.0 * scale,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14.0, sigmaY: 14.0),
          child: CustomPaint(
            foregroundPainter: _GlassInnerRimPainter(
              radius: radius,
              topRimColor: const Color(0xA6FFFFFF),
              bottomRimColor: const Color(0x9982E4FF),
              topStrokeWidth: 2.0,
              bottomStrokeWidth: 2.2,
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: borderRadius,
                border: Border.all(
                  color: const Color(0x61FFFFFF),
                  width: 1.0,
                ),
                gradient: const LinearGradient(
                  begin: Alignment(-0.85, -1.0),
                  end: Alignment(0.85, 1.0),
                  stops: [0.0, 0.42, 0.70, 1.0],
                  colors: [
                    Color(0x4DFFFFFF),
                    Color(0x14FFFFFF),
                    Color(0x1A78D7FA),
                    Color(0x3D96E6FF),
                  ],
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Kilap halus pill di bagian atas kotak kaca.
                  Positioned(
                    left: 24.0 * scale,
                    top: 8.0 * scale,
                    width: 112.0 * scale,
                    height: 22.0 * scale,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x57FFFFFF),
                            Color(0x00FFFFFF),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Logo putih "A" sirkuit asli CV Artha Techno.
                  Image.asset(
                    'assets/images/logo_artha_techno.png',
                    width: 122.0 * scale,
                    height: 107.0 * scale,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),

                  // Kilau cahaya diagonal yang menyapu kotak ikon sesekali.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _DiagonalSheenPainter(
                            animation: sheenAnimation,
                          ),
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
}

/// Panel kaca loading bar dengan shimmer berjalan, glow cyan di ujung bar, & teks fade.
class _GlassLoadingPanel extends StatelessWidget {
  const _GlassLoadingPanel({
    required this.scale,
    required this.hasError,
    required this.errorMessage,
    required this.statusText,
    required this.progressAnimation,
    required this.shimmerAnimation,
    required this.onRetry,
  });

  final double scale;
  final bool hasError;
  final String? errorMessage;
  final String statusText;
  final Animation<double> progressAnimation;
  final Animation<double> shimmerAnimation;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final radius = 30.0 * scale;
    final borderRadius = BorderRadius.circular(radius);

    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: const Color(0x66000818),
            offset: Offset(0, 18.0 * scale),
            blurRadius: 36.0 * scale,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18.0, sigmaY: 18.0),
          child: CustomPaint(
            foregroundPainter: _GlassInnerRimPainter(
              radius: radius,
              topRimColor: const Color(0x8CFFFFFF),
              bottomRimColor: const Color(0x6682E4FF),
              topStrokeWidth: 1.2,
              bottomStrokeWidth: 1.3,
            ),
            child: Container(
              padding: EdgeInsets.fromLTRB(
                20.0 * scale,
                18.0 * scale,
                20.0 * scale,
                16.0 * scale,
              ),
              decoration: BoxDecoration(
                borderRadius: borderRadius,
                border: Border.all(
                  color: const Color(0x42FFFFFF),
                  width: 1.0,
                ),
                gradient: const LinearGradient(
                  begin: Alignment(-0.5, -1.0),
                  end: Alignment(0.5, 1.0),
                  stops: [0.0, 0.55, 1.0],
                  colors: [
                    Color(0x2EFFFFFF),
                    Color(0x0DFFFFFF),
                    Color(0x2478D7FA),
                  ],
                ),
              ),
              child: hasError
                  ? _buildErrorContent()
                  : _buildProgressContent(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressContent() {
    final barHeight = 10.0 * scale;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Bar loading dengan shimmer berjalan dan glow cyan di ujung bar.
        SizedBox(
          height: barHeight + 10.0 * scale,
          width: double.infinity,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _GlowingProgressBarPainter(
                progressAnimation: progressAnimation,
                shimmerAnimation: shimmerAnimation,
                barHeight: barHeight,
              ),
            ),
          ),
        ),
        SizedBox(height: 7.0 * scale),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, animation) {
            return FadeTransition(opacity: animation, child: child);
          },
          child: Text(
            statusText,
            key: ValueKey<String>(statusText),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.0 * scale,
              height: 18.0 / 13.0,
              fontWeight: FontWeight.w500,
              color: const Color(0xFFE4F6FF),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          errorMessage ?? 'Gagal memuat data aplikasi.',
          textAlign: TextAlign.center,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5 * scale,
            height: 1.35,
            fontWeight: FontWeight.w500,
            color: const Color(0xFFFFE4E6),
          ),
        ),
        SizedBox(height: 12.0 * scale),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onRetry,
            borderRadius: BorderRadius.circular(999),
            child: Ink(
              padding: EdgeInsets.symmetric(
                horizontal: 20.0 * scale,
                vertical: 9.0 * scale,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: const LinearGradient(
                  colors: [Color(0xFF0677C9), Color(0xFF22C3E6)],
                ),
                border: Border.all(
                  color: const Color(0x88B5F3FF),
                  width: 1.0,
                ),
              ),
              child: Text(
                'Coba lagi',
                style: TextStyle(
                  fontSize: 13.0 * scale,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Painter latar: cahaya radial cyan, dua bola melayang (8 px), & 3 gelombang mulus.
class _SplashBackgroundPainter extends CustomPainter {
  _SplashBackgroundPainter({
    required this.waveAnimation,
    required this.circleAAnimation,
    required this.circleBAnimation,
    required this.scale,
    required this.iconCenterY,
  }) : super(
          repaint: Listenable.merge([
            waveAnimation,
            circleAAnimation,
            circleBAnimation,
          ]),
        );

  final Animation<double> waveAnimation;
  final Animation<double> circleAAnimation;
  final Animation<double> circleBAnimation;
  final double scale;
  final double iconCenterY;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final centerX = w * 0.5;

    // 1. Cahaya radial cyan di belakang kotak ikon.
    final glowCenter = Offset(centerX, iconCenterY - 16.0 * scale);
    final glowRadius = 260.0 * scale;
    final glowPaint = Paint()
      ..shader = const RadialGradient(
        colors: [
          Color(0xB31FB6E8), // 0.70 opacity
          Color(0x001FB6E8), // 0.00 opacity
        ],
      ).createShader(Rect.fromCircle(center: glowCenter, radius: glowRadius));
    canvas.drawCircle(glowCenter, glowRadius, glowPaint);

    // 2. Dua lingkaran melayang naik turun total 8 px dengan tempo berbeda.
    final bob1 = math.sin(circleAAnimation.value * 2.0 * math.pi) * 4.0;
    final bob2 =
        math.sin(circleBAnimation.value * 2.0 * math.pi + math.pi * 0.65) * 4.0;

    _drawFloatingCircle(
      canvas,
      center: Offset(centerX - 111.0 * scale, iconCenterY - 108.0 * scale + bob1),
      radius: 54.0 * scale,
      opacity: 0.85,
    );
    _drawFloatingCircle(
      canvas,
      center: Offset(centerX + 117.0 * scale, iconCenterY + 78.0 * scale + bob2),
      radius: 38.0 * scale,
      opacity: 0.80,
    );

    // 3. Tiga lapisan gelombang bawah bergerak horizontal tanpa sambungan putus.
    final phase = waveAnimation.value;

    // Ombak 1 (belakang) + garis highlight tipis di tepi atas.
    final wave1Path = _buildSeamlessWavePath(
      size: size,
      baseY: h - 204.0 * scale,
      amp1: 20.0 * scale,
      amp2: 11.0 * scale,
      phase: phase * 2.0, // 2 siklus per 24 detik -> mulus saat loop 1.0 -> 0.0
      offset2: 0.85,
      includeBottom: true,
    );
    final wave1Paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFF0A84C6).withValues(alpha: 0.55),
          const Color(0xFF05487F).withValues(alpha: 0.55),
        ],
      ).createShader(Rect.fromLTWH(0, h - 245.0 * scale, w, 245.0 * scale));
    canvas.drawPath(wave1Path, wave1Paint);

    final wave1StrokePath = _buildSeamlessWavePath(
      size: size,
      baseY: h - 204.0 * scale,
      amp1: 20.0 * scale,
      amp2: 11.0 * scale,
      phase: phase * 2.0,
      offset2: 0.85,
      includeBottom: false,
    );
    final wave1StrokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = const Color(0x8C9BE8FA);
    canvas.drawPath(wave1StrokePath, wave1StrokePaint);

    // Ombak 2 (tengah), bergerak ke arah berlawanan.
    final wave2Path = _buildSeamlessWavePath(
      size: size,
      baseY: h - 134.0 * scale,
      amp1: 18.0 * scale,
      amp2: 10.0 * scale,
      phase: -phase * 1.0 + 0.35, // 1 siklus berlawanan arah -> seamless
      offset2: 1.9,
      includeBottom: true,
    );
    final wave2Paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          const Color(0xFF19B5D8).withValues(alpha: 0.42),
          const Color(0xFF065A93).withValues(alpha: 0.42),
        ],
      ).createShader(Rect.fromLTWH(0, h - 170.0 * scale, w, 170.0 * scale));
    canvas.drawPath(wave2Path, wave2Paint);

    // Ombak 3 (depan), warna gelap navy pekat.
    final wave3Path = _buildSeamlessWavePath(
      size: size,
      baseY: h - 76.0 * scale,
      amp1: 15.0 * scale,
      amp2: 8.0 * scale,
      phase: phase * 1.0 + 0.65,
      offset2: 2.7,
      includeBottom: true,
    );
    final wave3Paint = Paint()..color = const Color(0xBF031A33);
    canvas.drawPath(wave3Path, wave3Paint);
  }

  void _drawFloatingCircle(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required double opacity,
  }) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFF7FE3F5).withValues(alpha: opacity),
          const Color(0xFF0569B0).withValues(alpha: opacity),
        ],
      ).createShader(rect);
    canvas.drawCircle(center, radius, paint);
  }

  Path _buildSeamlessWavePath({
    required Size size,
    required double baseY,
    required double amp1,
    required double amp2,
    required double phase,
    required double offset2,
    required bool includeBottom,
  }) {
    final path = Path();
    const segments = 64;
    final w = size.width;
    final h = size.height;

    for (var i = 0; i <= segments; i++) {
      final t = i / segments;
      final x = t * w;
      final y = baseY +
          amp1 * math.sin(2.0 * math.pi * (t + phase)) +
          amp2 * math.sin(2.0 * math.pi * (2.0 * t + phase) + offset2);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    if (includeBottom) {
      path
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
    }

    return path;
  }

  @override
  bool shouldRepaint(covariant _SplashBackgroundPainter oldDelegate) {
    return oldDelegate.scale != scale ||
        oldDelegate.iconCenterY != iconCenterY;
  }
}

/// Painter rim dalam kaca untuk meniru efek inner box-shadow atas putih & bawah cyan.
class _GlassInnerRimPainter extends CustomPainter {
  const _GlassInnerRimPainter({
    required this.radius,
    required this.topRimColor,
    required this.bottomRimColor,
    required this.topStrokeWidth,
    required this.bottomStrokeWidth,
  });

  final double radius;
  final Color topRimColor;
  final Color bottomRimColor;
  final double topStrokeWidth;
  final double bottomStrokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.8),
      Radius.circular(radius),
    );

    canvas.save();
    canvas.clipRRect(rrect);

    final topPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = topStrokeWidth
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.center,
        colors: [topRimColor, const Color(0x00FFFFFF)],
      ).createShader(rect);
    canvas.drawRRect(rrect.shift(const Offset(0, 1.0)), topPaint);

    final bottomPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = bottomStrokeWidth
      ..shader = LinearGradient(
        begin: Alignment.center,
        end: Alignment.bottomCenter,
        colors: [const Color(0x0082E4FF), bottomRimColor],
      ).createShader(rect);
    canvas.drawRRect(rrect.shift(const Offset(0, -1.0)), bottomPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GlassInnerRimPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.topRimColor != topRimColor ||
        oldDelegate.bottomRimColor != bottomRimColor;
  }
}

/// Kilau cahaya diagonal yang menyapu permukaan kotak ikon kaca sesekali.
class _DiagonalSheenPainter extends CustomPainter {
  _DiagonalSheenPainter({required this.animation}) : super(repaint: animation);

  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    // Hanya menyapu pada 32% pertama siklus, sisanya jeda tenang.
    if (t > 0.32) return;

    final sweep = Curves.easeInOut.transform(t / 0.32);
    final travel = size.width * 2.2;
    final bandWidth = size.width * 0.48;
    final centerX = -size.width * 0.6 + sweep * travel;

    canvas.save();
    canvas.translate(centerX, size.height * 0.5);
    canvas.rotate(-0.46);

    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: bandWidth,
      height: size.height * 2.2,
    );
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        stops: [0.0, 0.48, 0.62, 1.0],
        colors: [
          Color(0x00FFFFFF),
          Color(0x38FFFFFF),
          Color(0x52C9F4FF),
          Color(0x00FFFFFF),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DiagonalSheenPainter oldDelegate) => false;
}

/// Painter loading bar pill dengan shimmer berjalan & glow cyan di ujung bar terisi.
class _GlowingProgressBarPainter extends CustomPainter {
  _GlowingProgressBarPainter({
    required this.progressAnimation,
    required this.shimmerAnimation,
    required this.barHeight,
  }) : super(repaint: Listenable.merge([progressAnimation, shimmerAnimation]));

  final Animation<double> progressAnimation;
  final Animation<double> shimmerAnimation;
  final double barHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final progress = progressAnimation.value.clamp(0.0, 1.0);
    final trackTop = (size.height - barHeight) / 2.0;
    final trackRect = Rect.fromLTWH(0, trackTop, size.width, barHeight);
    final pillRadius = Radius.circular(barHeight / 2.0);
    final trackRRect = RRect.fromRectAndRadius(trackRect, pillRadius);

    // 1. Track gelap transparan.
    canvas.drawRRect(
      trackRRect,
      Paint()..color = const Color(0x8C021226),
    );

    // Bayangan tipis bagian dalam atas track.
    canvas.save();
    canvas.clipRRect(trackRRect);
    canvas.drawRRect(
      trackRRect.shift(const Offset(0, 1.2)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = const Color(0x80000000),
    );

    if (progress > 0.002) {
      final fillWidth = math.max(barHeight, size.width * progress)
          .clamp(0.0, size.width);
      final fillRect = Rect.fromLTWH(0, trackTop, fillWidth, barHeight);
      final fillRRect = RRect.fromRectAndRadius(fillRect, pillRadius);

      // 2. Isi bar dengan gradien persis referensi (#0677C9 -> #22C3E6 -> #B5F3FF).
      final fillPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          stops: [0.0, 0.70, 1.0],
          colors: [
            Color(0xFF0677C9),
            Color(0xFF22C3E6),
            Color(0xFFB5F3FF),
          ],
        ).createShader(fillRect);
      canvas.drawRRect(fillRRect, fillPaint);

      // 3. Efek shimmer berjalan pada bagian bar yang terisi.
      canvas.save();
      canvas.clipRRect(fillRRect);
      final shimmerWidth = math.max(36.0, fillWidth * 0.45);
      final shimmerX =
          -shimmerWidth + shimmerAnimation.value * (fillWidth + shimmerWidth * 2);
      final shimmerRect =
          Rect.fromLTWH(shimmerX, trackTop, shimmerWidth, barHeight);
      canvas.drawRect(
        shimmerRect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0x00FFFFFF),
              Color(0x73FFFFFF),
              Color(0x00FFFFFF),
            ],
          ).createShader(shimmerRect),
      );
      canvas.restore();

      // Highlight tipis di bagian atas isi bar.
      canvas.drawLine(
        Offset(barHeight * 0.35, trackTop + 1.0),
        Offset(math.max(barHeight * 0.35, fillWidth - barHeight * 0.35),
            trackTop + 1.0),
        Paint()
          ..strokeWidth = 1.1
          ..color = const Color(0xBFFFFFFF),
      );
    }

    canvas.restore();

    // 4. Glow cyan di ujung bagian bar yang terisi (di luar clip agar berpendar lembut).
    if (progress > 0.002) {
      final fillWidth = math.max(barHeight, size.width * progress)
          .clamp(0.0, size.width);
      final tipCenter = Offset(fillWidth - 2.0, trackTop + barHeight / 2.0);
      final glowRadius = barHeight * 1.45;
      canvas.drawCircle(
        tipCenter,
        glowRadius,
        Paint()
          ..shader = const RadialGradient(
            colors: [
              Color(0xCCB5F3FF),
              Color(0x6622C3E6),
              Color(0x0022C3E6),
            ],
          ).createShader(
            Rect.fromCircle(center: tipCenter, radius: glowRadius),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GlowingProgressBarPainter oldDelegate) {
    return oldDelegate.barHeight != barHeight;
  }
}
