import 'package:flutter/material.dart';

class MagicBall extends StatefulWidget {
  const MagicBall({
    super.key,
    this.isLoading = false,
    this.fortune = '',
    this.textDirection = TextDirection.ltr,
  });

  final bool isLoading;
  final String fortune;
  final TextDirection textDirection;

  @override
  State<MagicBall> createState() => _MagicBallState();
}

class _MagicBallState extends State<MagicBall>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _zoom;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _zoom = Tween<double>(
      begin: 0.9,
      end: 1.08,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: _zoom,
    child: Container(
      width: 280,
      height: 280,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.35, -0.4),
          colors: [Color(0xFFB99AE6), Color(0xFF68479A), Color(0xFF211638)],
        ),
        border: Border.all(color: const Color(0x99E4CFFF), width: 2),
        boxShadow: const [
          BoxShadow(color: Color(0x668F5FC5), blurRadius: 28, spreadRadius: 4),
        ],
      ),
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(scale: animation, child: child),
          ),
          child: widget.isLoading
              ? const CircularProgressIndicator(
                  key: ValueKey('loading'),
                  color: Colors.white70,
                )
              : widget.fortune.isNotEmpty
              ? ClipOval(
                  key: ValueKey(widget.fortune),
                  child: SizedBox(
                    width: 252,
                    height: 252,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(22),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 208),
                        child: Center(
                          child: Text(
                            widget.fortune,
                            textAlign: TextAlign.center,
                            textDirection: widget.textDirection,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.35,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              : const Icon(
                  Icons.auto_awesome,
                  key: ValueKey('sparkle'),
                  size: 70,
                  color: Colors.white,
                ),
        ),
      ),
    ),
  );
}
