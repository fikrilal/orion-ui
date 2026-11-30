import 'package:flutter/material.dart';

import 'package:orion_ui/src/components/avatar/orion_avatar_presets.dart';
import 'package:orion_ui/src/components/avatar/orion_avatar_style.dart';
import 'package:orion_ui/src/components/avatar/orion_avatar_theme.dart';
import 'package:orion_ui/src/core/orion_pressable.dart';
import 'package:orion_ui/src/theme/orion_theme.dart';
import 'package:orion_ui/src/theme/orion_theme_data.dart';
import 'package:orion_ui/src/theme/orion_tokens.dart';

/// Standard size presets for [OrionAvatar] and [OrionAvatarGroup].
enum OrionAvatarSize {
  /// 24 pt compact avatar for inline chips, dense tables, and callouts.
  extraSmall,

  /// 32 pt avatar for list tiles, comments, and compact headers.
  small,

  /// 40 pt default avatar for rows and menus.
  medium,

  /// 48 pt avatar for profile cards and sheets.
  large,

  /// 64 pt hero avatar for account headers.
  extraLarge,
}

/// Silhouette shape for [OrionAvatar].
enum OrionAvatarShape {
  /// Fully circular avatar.
  circle,

  /// Softly rounded square avatar scaled to [OrionAvatarSize].
  rounded,
}

/// Semantic presence state rendered as a bottom-end status dot on [OrionAvatar].
enum OrionAvatarStatus {
  /// Available / active.
  online,

  /// Idle / away.
  away,

  /// Busy / do not disturb.
  busy,

  /// Offline / inactive.
  offline,
}

/// A tactile user or entity avatar with image loading fallback, derived
/// initials, optional presence indicator, keyboard focus/activation when
/// interactive, and 3-layer Orion styling.
///
/// When [image] is provided, the fallback layer (custom [fallback], [initials],
/// derived [name] initials, or [fallbackIcon]) displays while the image
/// decodes or fails, then unmounts once the image renders so transparent
/// images composite cleanly over `backgroundColor`.
///
/// Look and feel resolve in three layers: [OrionAvatarPresets], ambient
/// [OrionAvatarTheme], and instance [style].
class OrionAvatar extends StatefulWidget {
  /// Creates an avatar.
  const OrionAvatar({
    super.key,
    this.image,
    this.name,
    this.initials,
    this.fallback,
    this.fallbackIcon = Icons.person_outline_rounded,
    this.size = OrionAvatarSize.medium,
    this.shape = OrionAvatarShape.circle,
    this.status,
    this.statusColor,
    this.onTap,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  });

  /// Optional image provider rendered with [BoxFit.cover].
  final ImageProvider? image;

  /// Full display name used to derive up to two uppercase initials (via
  /// [initialsFromName]) and as a default semantic label when [semanticLabel]
  /// is omitted.
  final String? name;

  /// Explicit initials string (e.g. `'JD'` or `'+4'`). Takes precedence over
  /// [name] when non-empty.
  final String? initials;

  /// Custom fallback widget shown when [image] is null, loading, or errored.
  final Widget? fallback;

  /// Icon shown when no [image], [fallback], [initials], or [name] is supplied.
  final IconData fallbackIcon;

  /// Standard size preset. Overridden by `OrionAvatarStyle.size`.
  final OrionAvatarSize size;

  /// Silhouette shape. Overridden by `OrionAvatarStyle.borderRadius`.
  final OrionAvatarShape shape;

  /// Optional presence state rendered as a cutout-ring dot at bottom-end.
  final OrionAvatarStatus? status;

  /// Custom presence dot color. Overrides [status] color and displays the dot
  /// even when [status] is null.
  final Color? statusColor;

  /// Optional tap handler. When provided, enables keyboard focus/activation
  /// (`Enter`/`Space`) and wraps the avatar in [OrionPressable] with tactile
  /// spring feedback.
  final VoidCallback? onTap;

  /// Optional focus node used when [onTap] is non-null.
  final FocusNode? focusNode;

  /// Whether an interactive avatar requests focus on first build.
  final bool autofocus;

  /// Spoken label for assistive technologies. Falls back to [name] or
  /// [initials].
  final String? semanticLabel;

  /// Instance-level style overrides merged above presets and [OrionAvatarTheme].
  final OrionAvatarStyle? style;

  /// Extracts up to two uppercase grapheme clusters from a display [name].
  ///
  /// Uses Unicode extended grapheme clusters so accented combining marks,
  /// regional flags, and ZWJ emoji stay intact (`'E\u0301mile Zola'` → `'E\u0301Z'`,
  /// `'Ada'` → `'A'`, `'Mary Jane Watson'` → `'MW'`). Returns an empty string
  /// when [name] has no non-whitespace characters.
  static String initialsFromName(String name) {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) {
      return '';
    }
    final String first = parts.first.characters.first;
    if (parts.length == 1) {
      return first.toUpperCase();
    }
    final String last = parts.last.characters.first;
    return '$first$last'.toUpperCase();
  }

  @override
  State<OrionAvatar> createState() => _OrionAvatarState();
}

class _OrionAvatarState extends State<OrionAvatar> {
  bool _focused = false;

  @override
  void didUpdateWidget(OrionAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onTap == null && _focused) {
      _focused = false;
    }
  }

  OrionAvatarStyle _resolveStyle(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final OrionAvatarTheme? avatarTheme = theme.extension<OrionAvatarTheme>();
    return OrionAvatarPresets.resolve(
          size: widget.size,
          shape: widget.shape,
          scheme: theme.colorScheme,
          textTheme: theme.textTheme,
        )
        .merge(avatarTheme?.defaultStyle)
        .merge(avatarTheme?.sizeStyles?[widget.size])
        .merge(widget.style);
  }

  String _effectiveInitials() {
    final String? explicit = widget.initials?.trim();
    if (explicit != null && explicit.isNotEmpty) {
      return explicit;
    }
    final String? displayName = widget.name;
    if (displayName != null && displayName.trim().isNotEmpty) {
      return OrionAvatar.initialsFromName(displayName);
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final OrionThemeData orion = OrionTheme.of(context);
    final OrionAvatarStyle resolved = _resolveStyle(context);
    final bool disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final bool isInteractive = widget.onTap != null;

    final double dimension = resolved.size ?? 40.0;
    final Color background =
        resolved.backgroundColor ?? scheme.surfaceContainerHighest;
    final Color foreground = resolved.foregroundColor ?? scheme.onSurface;
    final BorderRadius borderRadius =
        resolved.borderRadius ?? BorderRadius.circular(OrionRadii.radiusPill);
    final BorderSide? border = resolved.border;
    final bool hasBorder =
        border != null && border.style != BorderStyle.none && border.width > 0;

    final String text = _effectiveInitials();
    final TextStyle textStyle = (resolved.textStyle ?? const TextStyle())
        .copyWith(color: foreground);

    final Widget fallbackLayer = Center(
      child:
          widget.fallback ??
          (text.isNotEmpty
              ? Padding(
                  padding: EdgeInsets.symmetric(horizontal: dimension * 0.10),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      text,
                      maxLines: 1,
                      softWrap: false,
                      style: textStyle,
                    ),
                  ),
                )
              : Icon(
                  widget.fallbackIcon,
                  size: resolved.iconSize ?? dimension * 0.5,
                  color: foreground,
                )),
    );

    final Widget content = widget.image == null
        ? fallbackLayer
        : Image(
            image: widget.image!,
            fit: BoxFit.cover,
            gaplessPlayback: false,
            excludeFromSemantics: true,
            frameBuilder:
                (
                  BuildContext context,
                  Widget child,
                  int? frame,
                  bool wasSynchronouslyLoaded,
                ) {
                  final bool loaded = frame != null;
                  if (wasSynchronouslyLoaded || disableAnimations) {
                    return loaded ? child : fallbackLayer;
                  }
                  return AnimatedSwitcher(
                    duration: const Duration(milliseconds: 160),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    layoutBuilder:
                        (Widget? currentChild, List<Widget> previousChildren) {
                          return Stack(
                            fit: StackFit.expand,
                            children: <Widget>[
                              ...previousChildren,
                              ?currentChild,
                            ],
                          );
                        },
                    child: loaded
                        ? KeyedSubtree(
                            key: const ValueKey<bool>(true),
                            child: child,
                          )
                        : KeyedSubtree(
                            key: const ValueKey<bool>(false),
                            child: fallbackLayer,
                          ),
                  );
                },
            errorBuilder:
                (BuildContext context, Object error, StackTrace? stackTrace) =>
                    fallbackLayer,
          );

    Widget surface = SizedBox(
      width: dimension,
      height: dimension,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: borderRadius,
        ),
        child: ClipRRect(borderRadius: borderRadius, child: content),
      ),
    );

    final Border? foregroundBorder = _focused && isInteractive
        ? Border.all(color: scheme.onSurface, width: 2.0)
        : (hasBorder ? Border.fromBorderSide(border) : null);

    if (foregroundBorder != null) {
      surface = DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          border: foregroundBorder,
        ),
        child: surface,
      );
    }

    final Color? effectiveStatusColor =
        widget.statusColor ??
        (widget.status != null
            ? OrionAvatarPresets.resolveStatusColor(widget.status!, scheme)
            : null);

    if (effectiveStatusColor != null) {
      final double dotSize = resolved.statusSize ?? 10.0;
      final double ringWidth = resolved.statusBorderWidth ?? 2.0;
      final Color ringColor = resolved.statusBorderColor ?? scheme.surface;
      surface = SizedBox(
        width: dimension,
        height: dimension,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            surface,
            Align(
              alignment: AlignmentDirectional.bottomEnd,
              child: Container(
                width: dotSize + ringWidth * 2,
                height: dotSize + ringWidth * 2,
                decoration: BoxDecoration(
                  color: effectiveStatusColor,
                  shape: BoxShape.circle,
                  border: ringWidth > 0
                      ? Border.all(color: ringColor, width: ringWidth)
                      : null,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final String? effectiveLabel =
        widget.semanticLabel ??
        (widget.name != null && widget.name!.trim().isNotEmpty
            ? widget.name!.trim()
            : (text.isNotEmpty ? text : null));
    final String? statusValue = widget.semanticLabel == null
        ? widget.status?.name
        : null;
    final bool preserveFallbackSemantics =
        widget.fallback != null && effectiveLabel == null;

    // Exclude raw decorative initials/icon semantics only on the inner visual
    // surface so FocusableActionDetector's focusable/focused flags and
    // OrionPressable's tap action merge cleanly into one semantics node.
    Widget contentWidget = preserveFallbackSemantics
        ? surface
        : ExcludeSemantics(child: surface);

    if (isInteractive) {
      contentWidget = FocusableActionDetector(
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (bool focused) {
          if (_focused != focused) {
            setState(() => _focused = focused);
          }
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent intent) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: OrionPressable(
          onTap: widget.onTap,
          pressedScale: resolved.pressedScale ?? orion.pressScale,
          springSpec: resolved.pressSpring ?? orion.pressSpring,
          releaseSpringSpec: orion.releaseSpring,
          hapticType: orion.selectionHaptic,
          child: contentWidget,
        ),
      );
    }

    return MergeSemantics(
      child: Semantics(
        image: widget.image != null,
        button: isInteractive,
        label: effectiveLabel,
        value: statusValue,
        child: contentWidget,
      ),
    );
  }
}

/// An overlapping horizontal stack of [OrionAvatar]s with surface cutout rings,
/// RTL-aware layout, and an automatic `+N` overflow badge.
class OrionAvatarGroup extends StatelessWidget {
  /// Creates an avatar group.
  const OrionAvatarGroup({
    super.key,
    required this.avatars,
    this.maxVisible,
    this.size = OrionAvatarSize.medium,
    this.shape = OrionAvatarShape.circle,
    this.overlapFactor = 0.28,
    this.ringWidth = 2.0,
    this.ringColor,
    this.onOverflowTap,
    this.overflowStyle,
    this.semanticLabel,
  }) : assert(
         maxVisible == null || maxVisible > 0,
         'maxVisible must be greater than zero when provided.',
       ),
       assert(
         overlapFactor >= 0.0 && overlapFactor < 0.85,
         'overlapFactor must be in [0.0, 0.85).',
       ),
       assert(ringWidth >= 0.0, 'ringWidth must not be negative.');

  /// Avatars to stack in reading order.
  final List<OrionAvatar> avatars;

  /// Maximum number of individual avatars displayed before collapsing the
  /// remainder into a `+N` counter avatar.
  final int? maxVisible;

  /// Uniform size applied to the group layout and the `+N` overflow avatar.
  final OrionAvatarSize size;

  /// Uniform shape applied to cutout rings and the `+N` overflow avatar.
  final OrionAvatarShape shape;

  /// Fraction of each avatar's width overlapped by its neighbor (`0.0`–`0.85`).
  final double overlapFactor;

  /// Thickness of the surface cutout ring separating stacked avatars.
  final double ringWidth;

  /// Cutout ring color. Defaults to [ColorScheme.surface].
  final Color? ringColor;

  /// Optional tap callback for the `+N` overflow badge.
  final VoidCallback? onOverflowTap;

  /// Optional style override for the `+N` overflow avatar.
  final OrionAvatarStyle? overflowStyle;

  /// Optional semantic summary for the group.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    if (avatars.isEmpty) {
      return const SizedBox.shrink();
    }

    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final OrionAvatarTheme? avatarTheme = theme.extension<OrionAvatarTheme>();
    final OrionAvatarStyle preset = OrionAvatarPresets.resolve(
      size: size,
      shape: shape,
      scheme: scheme,
      textTheme: theme.textTheme,
    ).merge(avatarTheme?.defaultStyle).merge(avatarTheme?.sizeStyles?[size]);

    final double innerSize = preset.size ?? 40.0;
    final double outerSize = innerSize + ringWidth * 2;
    final double step = outerSize * (1.0 - overlapFactor);
    final Color effectiveRing = ringColor ?? scheme.surface;
    final BorderRadius baseRadius =
        preset.borderRadius ?? BorderRadius.circular(OrionRadii.radiusPill);
    final bool isPillRadius =
        baseRadius.topLeft.x >= innerSize / 2 &&
        baseRadius.topLeft.y >= innerSize / 2 &&
        baseRadius.topRight.x >= innerSize / 2 &&
        baseRadius.bottomLeft.x >= innerSize / 2 &&
        baseRadius.bottomRight.x >= innerSize / 2;
    final BorderRadius outerRadius = isPillRadius
        ? BorderRadius.circular(OrionRadii.radiusPill)
        : baseRadius + BorderRadius.circular(ringWidth);

    final int visibleCount = maxVisible != null && avatars.length > maxVisible!
        ? maxVisible!
        : avatars.length;
    final int overflowCount = avatars.length - visibleCount;

    // Respect OrionAvatarTheme colors on the overflow badge; only quiet the
    // default neutral foreground when neither theme nor caller overrides it.
    final bool hasThemedForeground =
        avatarTheme?.sizeStyles?[size]?.foregroundColor != null ||
        avatarTheme?.defaultStyle?.foregroundColor != null;
    final OrionAvatarStyle? effectiveOverflowStyle =
        hasThemedForeground || overflowStyle?.foregroundColor != null
        ? overflowStyle
        : OrionAvatarStyle.from(
            foregroundColor: scheme.onSurfaceVariant,
          ).merge(overflowStyle);

    final List<Widget> items = <Widget>[
      for (int i = 0; i < visibleCount; i++)
        _sizedCopy(avatars[i], size: size, shape: shape),
      if (overflowCount > 0)
        OrionAvatar(
          initials: '+$overflowCount',
          size: size,
          shape: shape,
          onTap: onOverflowTap,
          semanticLabel: '$overflowCount more',
          style: effectiveOverflowStyle,
        ),
    ];

    final double totalWidth = outerSize + (items.length - 1) * step;
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    final Widget stack = SizedBox(
      width: totalWidth,
      height: outerSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          for (int i = 0; i < items.length; i++)
            Positioned(
              left: isRtl ? null : i * step,
              right: isRtl ? i * step : null,
              top: 0,
              child: Container(
                width: outerSize,
                height: outerSize,
                padding: EdgeInsets.all(ringWidth),
                decoration: BoxDecoration(
                  color: effectiveRing,
                  borderRadius: outerRadius,
                ),
                child: items[i],
              ),
            ),
        ],
      ),
    );

    if (semanticLabel == null) {
      return stack;
    }

    return Semantics(container: true, label: semanticLabel, child: stack);
  }

  OrionAvatar _sizedCopy(
    OrionAvatar avatar, {
    required OrionAvatarSize size,
    required OrionAvatarShape shape,
  }) {
    if (avatar.size == size && avatar.shape == shape) {
      return avatar;
    }
    return OrionAvatar(
      key: avatar.key,
      image: avatar.image,
      name: avatar.name,
      initials: avatar.initials,
      fallback: avatar.fallback,
      fallbackIcon: avatar.fallbackIcon,
      size: size,
      shape: shape,
      status: avatar.status,
      statusColor: avatar.statusColor,
      onTap: avatar.onTap,
      focusNode: avatar.focusNode,
      autofocus: avatar.autofocus,
      semanticLabel: avatar.semanticLabel,
      style: avatar.style,
    );
  }
}
