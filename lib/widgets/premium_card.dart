import 'package:flutter/material.dart';
import 'dart:ui';

enum PremiumCardVariant { elevated, outlined, glass }

class PremiumCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final PremiumCardVariant variant;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final bool enableHoverEffect;

  const PremiumCard({
    super.key,
    required this.child,
    this.onTap,
    this.variant = PremiumCardVariant.elevated,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.enableHoverEffect = true,
  });

  @override
  State<PremiumCard> createState() => _PremiumCardState();
}

class _PremiumCardState extends State<PremiumCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _elevationAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _elevationAnimation = Tween<double>(begin: 0, end: 8).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onHoverChanged(bool isHovered) {
    if (!widget.enableHoverEffect) return;
    setState(() => _isHovered = isHovered);
    if (isHovered) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  BoxDecoration _getDecoration() {
    switch (widget.variant) {
      case PremiumCardVariant.elevated:
        return BoxDecoration(
          color: widget.backgroundColor ?? const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(0.05),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: _isHovered ? 20 : 10,
              offset: Offset(0, _isHovered ? 8 : 4),
            ),
          ],
        );
      case PremiumCardVariant.outlined:
        return BoxDecoration(
          color: widget.backgroundColor ?? const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isHovered
                ? const Color(0xFFD4AF37).withOpacity(0.5)
                : Colors.white.withOpacity(0.1),
            width: _isHovered ? 2 : 1,
          ),
        );
      case PremiumCardVariant.glass:
        return BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget content = AnimatedBuilder(
      animation: _elevationAnimation,
      builder: (context, child) {
        return Container(
          margin: widget.margin,
          decoration: _getDecoration(),
          child: widget.variant == PremiumCardVariant.glass
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Padding(
                      padding: widget.padding ?? const EdgeInsets.all(16),
                      child: widget.child,
                    ),
                  ),
                )
              : Padding(
                  padding: widget.padding ?? const EdgeInsets.all(16),
                  child: widget.child,
                ),
        );
      },
    );

    if (widget.onTap != null) {
      content = MouseRegion(
        onEnter: (_) => _onHoverChanged(true),
        onExit: (_) => _onHoverChanged(false),
        cursor: SystemMouseCursors.click,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(16),
            child: content,
          ),
        ),
      );
    } else if (widget.enableHoverEffect) {
      content = MouseRegion(
        onEnter: (_) => _onHoverChanged(true),
        onExit: (_) => _onHoverChanged(false),
        child: content,
      );
    }

    return content;
  }
}
