import 'package:flutter/widgets.dart';

/// Vùng bấm kiểu iOS: mờ đi khi nhấn thay vì hiệu ứng gợn sóng.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.pressedOpacity = 0.5,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedOpacity;
  final String? semanticLabel;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;

  void _set(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapUp: enabled ? (_) => _set(false) : null,
        onTapCancel: enabled ? () => _set(false) : null,
        child: AnimatedOpacity(
          opacity: _pressed ? widget.pressedOpacity : 1,
          duration: Duration(milliseconds: _pressed ? 10 : 150),
          child: widget.child,
        ),
      ),
    );
  }
}
