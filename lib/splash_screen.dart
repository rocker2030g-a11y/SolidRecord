import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'branding.dart';

/// A finite launch animation. The library loads beneath it so startup never
/// blocks on an arbitrary timer or a repeating animation.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.child});
  final Widget child;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _entrance;
  late final CurvedAnimation _text;
  late final CurvedAnimation _exitCurve;
  late final Animation<double> _exit;
  bool _finished = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 2200),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed && mounted) {
            setState(() => _finished = true);
          }
        });
    _entrance = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, .48, curve: Curves.easeOutBack),
    );
    _text = CurvedAnimation(
      parent: _controller,
      curve: const Interval(.15, .5, curve: Curves.easeOutCubic),
    );
    _exitCurve = CurvedAnimation(
      parent: _controller,
      curve: const Interval(.8, 1, curve: Curves.easeInOut),
    );
    _exit = Tween<double>(begin: 1, end: 0).animate(_exitCurve);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1;
      } else {
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    _text.dispose();
    _exitCurve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      ExcludeSemantics(
        excluding: !_finished,
        child: IgnorePointer(ignoring: !_finished, child: widget.child),
      ),
      if (!_finished)
        Positioned.fill(
          child: BlockSemantics(
            child: FadeTransition(
              opacity: _exit,
              child: Scaffold(
                backgroundColor: const Color(0xFFF9F9F3),
                body: SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedBuilder(
                            animation: _controller,
                            builder: (context, child) => Transform.scale(
                              scale: .72 + .28 * _entrance.value,
                              child: Transform.rotate(
                                angle: -.06 * (1 - _entrance.value),
                                child: Container(
                                  width: 172,
                                  height: 172,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF0EDDF),
                                    borderRadius: BorderRadius.circular(44),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFC65D3B)
                                            .withValues(alpha: .07),
                                        blurRadius: 36,
                                        offset: const Offset(0, 14),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.all(32),
                                  child: child,
                                ),
                              ),
                            ),
                            child: const AppLogo(size: 108),
                          ),
                          const SizedBox(height: 32),
                          FadeTransition(
                            opacity: _text,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, .3),
                                end: Offset.zero,
                              ).animate(_text),
                              child: const Column(
                                children: [
                                  Text(
                                    'SolidRecord',
                                    style: TextStyle(
                                      color: Color(0xFF292C26),
                                      fontSize: 34,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -1.2,
                                    ),
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    'THINK. WRITE. KEEP.',
                                    style: TextStyle(
                                      color: Color(0xFF777C70),
                                      fontSize: 10,
                                      letterSpacing: 3,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  SizedBox(height: 24),
                                  Text(
                                    'A little space for big ideas.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Color(0xFF777C70),
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 44),
                          AnimatedBuilder(
                            animation: _controller,
                            builder: (context, _) => SizedBox(
                              width: 96,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: math.min(1, _controller.value / .8),
                                  minHeight: 3,
                                  backgroundColor: const Color(0xFFE7E6DA),
                                  color: const Color(0xFFC65D3B),
                                  semanticsLabel: 'Opening SolidRecord',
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
            ),
          ),
        ),
    ],
  );
}
