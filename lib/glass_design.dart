part of 'main.dart';

enum GlassLevel { low, medium, high }

abstract final class AppSpacing {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 28.0;
  static const xxl = 36.0;
}

abstract final class AppRadius {
  static const small = 12.0;
  static const medium = 18.0;
  static const large = 24.0;
  static const modal = 30.0;
  static const pill = 999.0;
}

abstract final class AppMotion {
  static const fast = Duration(milliseconds: 180);
  static const standard = Duration(milliseconds: 260);
  static const slow = Duration(milliseconds: 420);
  static const curve = Curves.easeOutCubic;
}

class GlassTokens extends ThemeExtension<GlassTokens> {
  const GlassTokens({
    required this.backgroundStart,
    required this.backgroundEnd,
    required this.glowA,
    required this.glowB,
    required this.low,
    required this.medium,
    required this.high,
    required this.border,
    required this.highlight,
    required this.shadow,
    required this.placeholder,
    required this.warning,
    required this.error,
    required this.blurLow,
    required this.blurMedium,
    required this.blurHigh,
  });

  final Color backgroundStart;
  final Color backgroundEnd;
  final Color glowA;
  final Color glowB;
  final Color low;
  final Color medium;
  final Color high;
  final Color border;
  final Color highlight;
  final Color shadow;
  final Color placeholder;
  final Color warning;
  final Color error;
  final double blurLow;
  final double blurMedium;
  final double blurHigh;

  static const light = GlassTokens(
    backgroundStart: Color(0xFFF8FAFF),
    backgroundEnd: Color(0xFFF2F5FB),
    glowA: Color(0x33FFB66D),
    glowB: Color(0x2B7DD3FC),
    low: Color(0xA8FFFFFF),
    medium: Color(0xC4FFFFFF),
    high: Color(0xE0FFFFFF),
    border: Color(0xB8FFFFFF),
    highlight: Color(0xE6FFFFFF),
    shadow: Color(0x1A24324A),
    placeholder: Color(0xFFE8EDF5),
    warning: Color(0xFFF59E0B),
    error: Color(0xFFDC4C4C),
    blurLow: 6,
    blurMedium: 14,
    blurHigh: 24,
  );

  static const dark = GlassTokens(
    backgroundStart: Color(0xFF0B1220),
    backgroundEnd: Color(0xFF151B29),
    glowA: Color(0x2BFF8A36),
    glowB: Color(0x24338DCE),
    low: Color(0x70232D3D),
    medium: Color(0x99202A3A),
    high: Color(0xC21D2635),
    border: Color(0x26FFFFFF),
    highlight: Color(0x24FFFFFF),
    shadow: Color(0x66000000),
    placeholder: Color(0xFF222D3D),
    warning: Color(0xFFF0B44D),
    error: Color(0xFFE47A72),
    blurLow: 7,
    blurMedium: 16,
    blurHigh: 26,
  );

  Color surface(GlassLevel level) => switch (level) {
    GlassLevel.low => low,
    GlassLevel.medium => medium,
    GlassLevel.high => high,
  };

  double blur(GlassLevel level) => switch (level) {
    GlassLevel.low => blurLow,
    GlassLevel.medium => blurMedium,
    GlassLevel.high => blurHigh,
  };

  @override
  GlassTokens copyWith({
    Color? backgroundStart,
    Color? backgroundEnd,
    Color? glowA,
    Color? glowB,
    Color? low,
    Color? medium,
    Color? high,
    Color? border,
    Color? highlight,
    Color? shadow,
    Color? placeholder,
    Color? warning,
    Color? error,
    double? blurLow,
    double? blurMedium,
    double? blurHigh,
  }) {
    return GlassTokens(
      backgroundStart: backgroundStart ?? this.backgroundStart,
      backgroundEnd: backgroundEnd ?? this.backgroundEnd,
      glowA: glowA ?? this.glowA,
      glowB: glowB ?? this.glowB,
      low: low ?? this.low,
      medium: medium ?? this.medium,
      high: high ?? this.high,
      border: border ?? this.border,
      highlight: highlight ?? this.highlight,
      shadow: shadow ?? this.shadow,
      placeholder: placeholder ?? this.placeholder,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      blurLow: blurLow ?? this.blurLow,
      blurMedium: blurMedium ?? this.blurMedium,
      blurHigh: blurHigh ?? this.blurHigh,
    );
  }

  @override
  GlassTokens lerp(ThemeExtension<GlassTokens>? other, double t) {
    if (other is! GlassTokens) return this;
    return GlassTokens(
      backgroundStart: Color.lerp(backgroundStart, other.backgroundStart, t)!,
      backgroundEnd: Color.lerp(backgroundEnd, other.backgroundEnd, t)!,
      glowA: Color.lerp(glowA, other.glowA, t)!,
      glowB: Color.lerp(glowB, other.glowB, t)!,
      low: Color.lerp(low, other.low, t)!,
      medium: Color.lerp(medium, other.medium, t)!,
      high: Color.lerp(high, other.high, t)!,
      border: Color.lerp(border, other.border, t)!,
      highlight: Color.lerp(highlight, other.highlight, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      placeholder: Color.lerp(placeholder, other.placeholder, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      blurLow: ui.lerpDouble(blurLow, other.blurLow, t)!,
      blurMedium: ui.lerpDouble(blurMedium, other.blurMedium, t)!,
      blurHigh: ui.lerpDouble(blurHigh, other.blurHigh, t)!,
    );
  }
}

extension GlassContextX on BuildContext {
  GlassTokens get glass =>
      Theme.of(this).extension<GlassTokens>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? GlassTokens.dark
          : GlassTokens.light);
  bool get reduceMotion => MediaQuery.maybeOf(this)?.disableAnimations ?? false;
}

class GlassBackdrop extends StatelessWidget {
  const GlassBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [glass.backgroundStart, glass.backgroundEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -120,
            right: -90,
            child: _BackgroundGlow(color: glass.glowA, size: 330),
          ),
          Positioned(
            bottom: 80,
            left: -130,
            child: _BackgroundGlow(color: glass.glowB, size: 360),
          ),
          child,
        ],
      ),
    );
  }
}

class _BackgroundGlow extends StatelessWidget {
  const _BackgroundGlow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: 58, sigmaY: 58),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ),
    );
  }
}

class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.level = GlassLevel.medium,
    this.padding,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(AppRadius.medium),
    ),
    this.blur = true,
    this.color,
  });

  final Widget child;
  final GlassLevel level;
  final EdgeInsetsGeometry? padding;
  final BorderRadius borderRadius;
  final bool blur;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? glass.surface(level),
        borderRadius: borderRadius,
        border: Border.all(color: glass.border),
        boxShadow: [
          BoxShadow(
            color: glass.shadow,
            blurRadius: level == GlassLevel.high ? 34 : 22,
            offset: Offset(0, level == GlassLevel.high ? 16 : 10),
          ),
          BoxShadow(
            color: glass.highlight,
            blurRadius: 0,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: child,
    );
    return ClipRRect(
      borderRadius: borderRadius,
      child: blur
          ? BackdropFilter(
              filter: ui.ImageFilter.blur(
                sigmaX: glass.blur(level),
                sigmaY: glass.blur(level),
              ),
              child: content,
            )
          : content,
    );
  }
}

class GlassInput extends StatelessWidget {
  const GlassInput({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      level: GlassLevel.low,
      blur: false,
      borderRadius: BorderRadius.circular(AppRadius.small),
      child: child,
    );
  }
}

class GlassModal extends StatelessWidget {
  const GlassModal({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.vertical(
      top: Radius.circular(AppRadius.modal),
    ),
  });

  final Widget child;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      level: GlassLevel.high,
      borderRadius: borderRadius,
      child: child,
    );
  }
}

class GlassFilterPanel extends StatelessWidget {
  const GlassFilterPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      level: GlassLevel.medium,
      blur: true,
      padding: const EdgeInsets.all(AppSpacing.lg),
      borderRadius: BorderRadius.circular(AppRadius.large),
      child: child,
    );
  }
}

class GlassBottomNavigation extends StatelessWidget {
  const GlassBottomNavigation({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      level: GlassLevel.high,
      borderRadius: BorderRadius.circular(AppRadius.modal),
      child: child,
    );
  }
}

class GlassCard extends StatefulWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.level = GlassLevel.medium,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(AppRadius.medium),
    ),
    this.blur = false,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final GlassLevel level;
  final BorderRadius borderRadius;
  final bool blur;
  final String? semanticLabel;

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final animate = !context.reduceMotion;
    final scale = _pressed ? .985 : (_hovered ? 1.008 : 1.0);
    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTapDown: widget.onTap == null
              ? null
              : (_) => setState(() => _pressed = true),
          onTapCancel: widget.onTap == null
              ? null
              : () => setState(() => _pressed = false),
          onTapUp: widget.onTap == null
              ? null
              : (_) => setState(() => _pressed = false),
          child: AnimatedScale(
            scale: scale,
            duration: animate ? AppMotion.fast : Duration.zero,
            curve: AppMotion.curve,
            child: GlassSurface(
              level: widget.level,
              padding: widget.padding,
              borderRadius: widget.borderRadius,
              blur: widget.blur,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: widget.borderRadius,
                  onTap: widget.onTap,
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GlassButton extends StatelessWidget {
  const GlassButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.filled = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: filled ? palette.accent : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.small),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppRadius.small),
          child: Container(
            constraints: const BoxConstraints(minHeight: 46),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: filled ? palette.accent : context.glass.low,
              borderRadius: BorderRadius.circular(AppRadius.small),
              border: Border.all(
                color: filled ? palette.accent : context.glass.border,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 17,
                  color: filled ? Colors.white : palette.text,
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: filled ? Colors.white : palette.text,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GlassBadge extends StatelessWidget {
  const GlassBadge({
    super.key,
    required this.label,
    required this.icon,
    this.tint,
  });

  final String label;
  final IconData icon;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final color = tint ?? context.palette.accent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: context.isDark ? .17 : .10),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: color.withValues(alpha: .24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: context.palette.text,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class PlaceStatusBadge extends StatelessWidget {
  const PlaceStatusBadge({super.key, required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final unknown = place.workingHours.isEmpty;
    final color = unknown
        ? context.palette.muted
        : place.isOpen
        ? context.palette.success
        : context.glass.error;
    final text = unknown
        ? 'Çalışma saati bilinmiyor'
        : place.isOpen
        ? 'Şu an açık'
        : 'Kapalı';
    return Semantics(
      label: text,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: context.isDark ? .17 : .10),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: color.withValues(alpha: .28)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: place.isOpen && !context.reduceMotion
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: .45),
                          blurRadius: 7,
                        ),
                      ]
                    : null,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              text,
              style: TextStyle(
                color: context.palette.text,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RatingGlassBadge extends StatelessWidget {
  const RatingGlassBadge({super.key, required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      level: GlassLevel.low,
      blur: true,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            rating > 0 ? Icons.star_rounded : Icons.auto_awesome_rounded,
            size: 14,
            color: rating > 0
                ? const Color(0xFFFFB020)
                : context.palette.accent,
          ),
          const SizedBox(width: 4),
          Text(
            rating > 0 ? rating.toStringAsFixed(1) : 'Yeni',
            style: TextStyle(
              color: context.palette.text,
              fontSize: 11,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class PlaceCategoryPlaceholder extends StatelessWidget {
  const PlaceCategoryPlaceholder({
    super.key,
    required this.category,
    this.width,
    this.height,
  });

  final String category;
  final double? width;
  final double? height;

  IconData get _icon {
    final value = normalizeRouteText(category);
    if (value.contains('kebap') || value.contains('doner')) {
      return Icons.local_fire_department_rounded;
    }
    if (value.contains('tatli') || value.contains('dondurma')) {
      return Icons.cake_rounded;
    }
    if (value.contains('kahvalti')) return Icons.free_breakfast_rounded;
    if (value.contains('kafe') || value.contains('kahve')) {
      return Icons.coffee_rounded;
    }
    if (value.contains('firin')) return Icons.bakery_dining_rounded;
    if (value.contains('icecek')) return Icons.local_cafe_rounded;
    if (value.contains('fast') || value.contains('sokak')) {
      return Icons.lunch_dining_rounded;
    }
    return Icons.restaurant_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.palette.accent;
    return Semantics(
      image: true,
      label: '$category için görsel bulunamadı',
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              accent.withValues(alpha: context.isDark ? .24 : .16),
              context.glass.placeholder,
              context.palette.teal.withValues(
                alpha: context.isDark ? .13 : .10,
              ),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: -34,
              right: -22,
              child: _PlaceholderOrb(
                color: accent.withValues(alpha: .12),
                size: 120,
              ),
            ),
            Positioned(
              bottom: -45,
              left: -20,
              child: _PlaceholderOrb(
                color: context.palette.teal.withValues(alpha: .10),
                size: 135,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_icon, size: 42, color: accent.withValues(alpha: .78)),
                const SizedBox(height: 8),
                Text(
                  category.isEmpty ? 'Lezzet Durağı' : category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.palette.muted,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderOrb extends StatelessWidget {
  const _PlaceholderOrb({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: context.glass.border),
      ),
    );
  }
}

class GlassSkeletonCard extends StatefulWidget {
  const GlassSkeletonCard({super.key});

  @override
  State<GlassSkeletonCard> createState() => _GlassSkeletonCardState();
}

class _GlassSkeletonCardState extends State<GlassSkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = context.glass.placeholder;
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final alpha = context.reduceMotion
              ? .55
              : .38 + _controller.value * .24;
          final color = base.withValues(alpha: alpha);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 150,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(AppRadius.small),
                ),
              ),
              const SizedBox(height: 12),
              _SkeletonLine(color: color, widthFactor: .72),
              const SizedBox(height: 8),
              _SkeletonLine(color: color, widthFactor: .92),
              const SizedBox(height: 14),
              _SkeletonLine(color: color, widthFactor: .48),
            ],
          );
        },
      ),
    );
  }
}

class _SkeletonLine extends StatelessWidget {
  const _SkeletonLine({required this.color, required this.widthFactor});

  final Color color;
  final double widthFactor;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: 12,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
    );
  }
}

class PremiumPlaceCard extends StatelessWidget {
  const PremiumPlaceCard({
    super.key,
    required this.place,
    required this.isFavorite,
    required this.onFavorite,
  });

  final Place place;
  final bool isFavorite;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth >= 560;
        final image = Stack(
          fit: StackFit.expand,
          children: [
            PlaceImage(
              url: place.imageUrl,
              category: place.category,
              width: double.infinity,
              height: double.infinity,
              borderRadius: horizontal
                  ? const BorderRadius.horizontal(
                      left: Radius.circular(AppRadius.medium),
                    )
                  : const BorderRadius.vertical(
                      top: Radius.circular(AppRadius.medium),
                    ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: context.isDark ? .38 : .24),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: RatingGlassBadge(rating: place.rating),
            ),
          ],
        );

        final details = Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      place.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: context.palette.text,
                        fontWeight: FontWeight.w900,
                        height: 1.12,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: isFavorite
                        ? 'Favorilerden çıkar'
                        : 'Favorilere ekle',
                    child: IconButton.filledTonal(
                      tooltip: isFavorite
                          ? 'Favorilerden çıkar'
                          : 'Favorilere ekle',
                      onPressed: onFavorite,
                      icon: Icon(
                        isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isFavorite
                            ? context.palette.accent
                            : context.palette.muted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 15,
                    color: context.palette.muted,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      place.address,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.palette.muted,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  GlassBadge(
                    label: place.category,
                    icon: Icons.restaurant_menu_rounded,
                  ),
                  GlassBadge(
                    label: place.distanceFromCenter >= 9999
                        ? 'Mesafe bilinmiyor'
                        : '${place.distanceFromCenter.toStringAsFixed(1)} km',
                    icon: Icons.near_me_outlined,
                    tint: context.palette.teal,
                  ),
                  PlaceStatusBadge(place: place),
                ],
              ),
              const Spacer(),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: GlassButton(
                      filled: true,
                      icon: Icons.arrow_forward_rounded,
                      label: 'Detayı Gör',
                      onPressed: () => openDetail(context, place),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GlassButton(
                      icon: isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      label: isFavorite ? 'Favoride' : 'Favori',
                      onPressed: onFavorite,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );

        return GlassCard(
          semanticLabel: '${place.name}, ${place.category}',
          onTap: () => openDetail(context, place),
          borderRadius: BorderRadius.circular(AppRadius.medium),
          child: horizontal
              ? SizedBox(
                  height: 250,
                  child: Row(
                    children: [
                      SizedBox(width: 190, child: image),
                      Expanded(child: details),
                    ],
                  ),
                )
              : SizedBox(
                  height: 430,
                  child: Column(
                    children: [
                      SizedBox(height: 165, child: image),
                      Expanded(child: details),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
