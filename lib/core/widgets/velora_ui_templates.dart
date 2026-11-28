import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../design/tokens.dart';
import '../utils/audio_helper.dart';

/// Reusable airy editorial page header shared across Velora tabs & subpages.
///
/// Example:
/// ```dart
/// VeloraPageHeader(
///   title: 'Denah Meja',
///   subtitle: 'Outlet Utama',
///   badge: const VeloraStatusPill(label: 'LIVE'),
///   actions: [
///     VeloraCircleButton(
///       icon: Icons.refresh_rounded,
///       tooltip: 'Muat ulang',
///       isLoading: isRefreshing,
///       onTap: onRefresh,
///     ),
///   ],
/// )
/// ```
class VeloraPageHeader extends StatelessWidget {
  const VeloraPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.badge,
    this.showBackButton = false,
    this.onBack,
    this.actions = const [],
    this.padding = EdgeInsets.zero,
  });

  final String title;
  final String? subtitle;
  final Widget? badge;
  final bool showBackButton;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Padding(
      padding: padding,
      child: Row(
        children: [
          if (showBackButton) ...[
            VeloraCircleButton(
              icon: Icons.chevron_left_rounded,
              iconSize: 22,
              tooltip: 'Kembali',
              onTap: onBack ?? () => Navigator.of(context).pop(),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                          letterSpacing: -0.6,
                          height: 1.1,
                        ),
                      ),
                    ),
                    if (badge != null) ...[
                      const SizedBox(width: 8),
                      badge!,
                    ],
                  ],
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: p.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          for (var i = 0; i < actions.length; i++) ...[
            SizedBox(width: i == 0 ? 8 : 8),
            actions[i],
          ],
        ],
      ),
    );
  }
}

/// Floating circular icon button with adaptive Light/Dark hairline border,
/// tactile feedback, and built-in [VeloraOrbitLoader.inline] loading state.
class VeloraCircleButton extends StatelessWidget {
  const VeloraCircleButton({
    super.key,
    this.icon,
    this.child,
    this.tooltip,
    this.onTap,
    this.size = 40,
    this.iconSize = 19,
    this.fillColor,
    this.iconColor,
    this.isLoading = false,
  });

  final IconData? icon;
  final Widget? child;
  final String? tooltip;
  final VoidCallback? onTap;
  final double size;
  final double iconSize;
  final Color? fillColor;
  final Color? iconColor;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final fg = iconColor ?? (fillColor != null ? Colors.white : p.textPrimary);

    final button = Material(
      color: fillColor ?? p.surface,
      shape: CircleBorder(
        side: fillColor != null
            ? BorderSide.none
            : BorderSide(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : p.line.withValues(alpha: 0.55),
              ),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: (isLoading || onTap == null)
            ? null
            : () {
                AudioHelper.tapFeedback();
                onTap!();
              },
        child: SizedBox(
          width: size,
          height: size,
          child: Center(
            child: isLoading
                ? VeloraOrbitLoader.inline(
                    size: 18,
                    color: fillColor != null ? Colors.white : primary,
                  )
                : (child ?? Icon(icon, size: iconSize, color: fg)),
          ),
        ),
      ),
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

/// Compact rounded status pill (`● LIVE`, `● Online`, `● Kosong`, etc.)
/// with adaptive Light/Dark alpha tint.
class VeloraStatusPill extends StatelessWidget {
  const VeloraStatusPill({
    super.key,
    required this.label,
    this.color,
    this.showDot = true,
  });

  final String label;
  final Color? color;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = color ?? p.success;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isDark ? 0.20 : 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: accent,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: accent,
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Flagship airy surface card with soft diffused shadow, adaptive hairline
/// border, [RepaintBoundary] isolation, and optional press handler.
class VeloraSurfaceCard extends StatelessWidget {
  const VeloraSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.onTap,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final card = Container(
      decoration: BoxDecoration(
        color: color ?? p.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ??
              (isDark
                  ? Colors.white.withValues(alpha: 0.07)
                  : p.line.withValues(alpha: 0.50)),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.26 : 0.04),
            blurRadius: 18,
            spreadRadius: -3,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: onTap != null
          ? Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(radius),
                onTap: () {
                  AudioHelper.tapFeedback();
                  onTap!();
                },
                child: Padding(padding: padding, child: child),
              ),
            )
          : Padding(padding: padding, child: child),
    );

    return RepaintBoundary(child: card);
  }
}

/// Reusable tactile press-scale animation wrapper.
///
/// - When [onTap] is provided, handles tap gestures directly (with optional
///   haptic feedback when [haptic] is `true`).
/// - When [onTap] is `null`, listens passively via [Listener] so child widgets
///   such as [InkWell] or [ElevatedButton] keep receiving taps cleanly.
class VeloraPressScale extends StatefulWidget {
  const VeloraPressScale({
    super.key,
    required this.child,
    this.onTap,
    this.enabled = true,
    this.scaleOnPress = 0.96,
    this.duration = const Duration(milliseconds: 100),
    this.haptic = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool enabled;
  final double scaleOnPress;
  final Duration duration;
  final bool haptic;

  @override
  State<VeloraPressScale> createState() => _VeloraPressScaleState();
}

class _VeloraPressScaleState extends State<VeloraPressScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!widget.enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final scaled = AnimatedScale(
      scale: _pressed ? widget.scaleOnPress : 1.0,
      duration: widget.duration,
      curve: Curves.easeOutCubic,
      child: widget.child,
    );

    if (widget.onTap != null) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.enabled ? (_) => _setPressed(true) : null,
        onTapUp: widget.enabled ? (_) => _setPressed(false) : null,
        onTapCancel: widget.enabled ? () => _setPressed(false) : null,
        onTap: widget.enabled
            ? () {
                if (widget.haptic) AudioHelper.tapFeedback();
                widget.onTap!();
              }
            : null,
        child: scaled,
      );
    }

    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: scaled,
    );
  }
}

/// Standardized rounded modal bottom sheet with keyboard inset handling,
/// adaptive Light/Dark surface, tablet max-width constraint, and optional drag handle.
class VeloraBottomSheet {
  const VeloraBottomSheet._();

  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    double maxWidth = 540,
    double maxHeightFactor = 0.92,
    bool showDragHandle = true,
    bool isDismissible = true,
    bool enableDrag = true,
    EdgeInsetsGeometry? padding,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final p = ctx.palette;
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final screenHeight = MediaQuery.sizeOf(ctx).height;
        final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;

        return Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxWidth,
              maxHeight: screenHeight * maxHeightFactor,
            ),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(26),
                ),
                border: Border(
                  top: BorderSide(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : p.line.withValues(alpha: 0.55),
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.42 : 0.12),
                    blurRadius: 28,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
              child: Padding(
                padding: padding ??
                    EdgeInsets.fromLTRB(
                      22,
                      showDragHandle ? 12 : 20,
                      22,
                      bottomInset + 24,
                    ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (showDragHandle)
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: p.line,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    Flexible(child: builder(ctx)),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

enum _VeloraAlertType { error, warning, info }

/// Standardized inline alert banner (`error`, `warning`, `info`) with adaptive
/// Light/Dark alpha tint, optional title, and optional trailing action button.
class VeloraAlertBanner extends StatelessWidget {
  const VeloraAlertBanner.error({
    super.key,
    required this.message,
    this.title,
    this.icon,
    this.actionLabel,
    this.onAction,
  }) : _type = _VeloraAlertType.error;

  const VeloraAlertBanner.warning({
    super.key,
    required this.message,
    this.title,
    this.icon,
    this.actionLabel,
    this.onAction,
  }) : _type = _VeloraAlertType.warning;

  const VeloraAlertBanner.info({
    super.key,
    required this.message,
    this.title,
    this.icon,
    this.actionLabel,
    this.onAction,
  }) : _type = _VeloraAlertType.info;

  final String message;
  final String? title;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final _VeloraAlertType _type;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;

    final (Color accent, IconData defaultIcon) = switch (_type) {
      _VeloraAlertType.error => (p.danger, Icons.error_outline_rounded),
      _VeloraAlertType.warning => (p.warning, Icons.warning_amber_rounded),
      _VeloraAlertType.info => (primary, Icons.info_outline_rounded),
    };

    final messageColor =
        _type == _VeloraAlertType.error ? accent : p.textPrimary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isDark ? 0.16 : 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accent.withValues(alpha: isDark ? 0.34 : 0.28),
        ),
      ),
      child: Row(
        crossAxisAlignment: title != null
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Icon(icon ?? defaultIcon, size: 19, color: accent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null && title!.isNotEmpty) ...[
                  Text(
                    title!,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                ],
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight:
                        title != null ? FontWeight.w500 : FontWeight.w600,
                    color: title != null ? p.textSecondary : messageColor,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: accent,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                actionLabel!,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Debounced search input with clear button, adaptive Light/Dark surface,
/// and 120ms default debounce to keep catalog & list filtering 60fps smooth.
class VeloraSearchField extends StatefulWidget {
  const VeloraSearchField({
    super.key,
    required this.onChanged,
    this.onSubmitted,
    this.controller,
    this.hintText = 'Cari...',
    this.debounceDuration = const Duration(milliseconds: 120),
    this.autofocus = false,
  });

  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextEditingController? controller;
  final String hintText;
  final Duration debounceDuration;
  final bool autofocus;

  @override
  State<VeloraSearchField> createState() => _VeloraSearchFieldState();
}

class _VeloraSearchFieldState extends State<VeloraSearchField> {
  late final TextEditingController _controller;
  late final bool _ownsController;
  Timer? _debounce;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
    _hasText = _controller.text.isNotEmpty;
    _controller.addListener(_syncHasText);
  }

  void _syncHasText() {
    final nonEmpty = _controller.text.isNotEmpty;
    if (nonEmpty != _hasText && mounted) {
      setState(() => _hasText = nonEmpty);
    }
  }

  void _handleChanged(String value) {
    _debounce?.cancel();
    if (widget.debounceDuration == Duration.zero) {
      widget.onChanged(value);
      return;
    }
    _debounce = Timer(widget.debounceDuration, () {
      if (mounted) widget.onChanged(value);
    });
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    widget.onChanged('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.removeListener(_syncHasText);
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : p.line.withValues(alpha: 0.65),
        ),
      ),
      child: TextField(
        controller: _controller,
        autofocus: widget.autofocus,
        onChanged: _handleChanged,
        onSubmitted: widget.onSubmitted,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: p.textPrimary,
        ),
        decoration: InputDecoration(
          filled: false,
          hintText: widget.hintText,
          hintStyle: TextStyle(
            fontSize: 13.5,
            color: p.textTertiary,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 20,
            color: p.textTertiary,
          ),
          suffixIcon: _hasText
              ? IconButton(
                  tooltip: 'Hapus pencarian',
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: p.textSecondary,
                  ),
                  onPressed: _clear,
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
      ),
    );
  }
}
