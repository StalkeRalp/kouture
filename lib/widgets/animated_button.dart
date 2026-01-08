import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum AnimatedButtonVariant { primary, secondary, outline, text }

class AnimatedButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final AnimatedButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;
  final double? width;

  const AnimatedButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AnimatedButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
    this.width,
  });

  @override
  State<AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<AnimatedButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onHoverChanged(bool isHovered) {
    setState(() => _isHovered = isHovered);
    if (isHovered) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  Color _getBackgroundColor() {
    switch (widget.variant) {
      case AnimatedButtonVariant.primary:
        return const Color(0xFFD4AF37);
      case AnimatedButtonVariant.secondary:
        return const Color(0xFF1A1A1A);
      case AnimatedButtonVariant.outline:
      case AnimatedButtonVariant.text:
        return Colors.transparent;
    }
  }

  Color _getForegroundColor() {
    switch (widget.variant) {
      case AnimatedButtonVariant.primary:
        return Colors.black;
      case AnimatedButtonVariant.secondary:
        return const Color(0xFFD4AF37);
      case AnimatedButtonVariant.outline:
      case AnimatedButtonVariant.text:
        return const Color(0xFFD4AF37);
    }
  }

  BoxBorder? _getBorder() {
    if (widget.variant == AnimatedButtonVariant.outline) {
      return Border.all(
        color: const Color(0xFFD4AF37),
        width: 2,
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null || widget.isLoading;

    return MouseRegion(
      onEnter: (_) => !isDisabled ? _onHoverChanged(true) : null,
      onExit: (_) => !isDisabled ? _onHoverChanged(false) : null,
      cursor: isDisabled ? SystemMouseCursors.forbidden : SystemMouseCursors.click,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: widget.fullWidth ? double.infinity : widget.width,
          decoration: BoxDecoration(
            color: isDisabled
                ? _getBackgroundColor().withOpacity(0.5)
                : _getBackgroundColor(),
            border: _getBorder(),
            borderRadius: BorderRadius.circular(12),
            boxShadow: _isHovered && !isDisabled
                ? [
                    BoxShadow(
                      color: const Color(0xFFD4AF37).withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : [],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: isDisabled ? null : widget.onPressed,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: widget.isLoading
                    ? Center(
                        child: SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _getForegroundColor(),
                            ),
                          ),
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (widget.icon != null) ...[
                            Icon(
                              widget.icon,
                              color: _getForegroundColor(),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            widget.label,
                            style: GoogleFonts.lato(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: _getForegroundColor(),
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
}
