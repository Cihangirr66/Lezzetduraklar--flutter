part of 'main.dart';

class FavoriteScreenColors {
  static Color background(BuildContext context) => context.palette.page;
  static Color card(BuildContext context) => context.palette.surface;
  static Color header(BuildContext context) => context.palette.surface;
  static Color primary(BuildContext context) => context.palette.accent;
  static Color secondary(BuildContext context) => context.palette.teal;
  static Color tag(BuildContext context) => context.palette.surfaceSoft;
  static Color text(BuildContext context) => context.palette.text;
  static Color muted(BuildContext context) => context.palette.muted;
  static Color border(BuildContext context) => context.palette.border;
  static Color openGreen(BuildContext context) => context.palette.success;
}

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({
    super.key,
    required this.places,
    required this.onFavorite,
  });

  final List<Place> places;
  final ValueChanged<Place> onFavorite;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: DelayedFadeSlide(
              delay: const Duration(milliseconds: 120),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Favoriler',
                      style: TextStyle(
                        color: FavoriteScreenColors.text(context),
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        height: 1.12,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Kaydettiğin mekanlar.',
                      style: TextStyle(
                        color: FavoriteScreenColors.muted(context),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (places.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: FavoriteEmptyState(),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
              sliver: SliverList.separated(
                itemCount: places.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final place = places[index];
                  return DelayedFadeSlide(
                    delay: Duration(milliseconds: 260 + index * 150),
                    child: FavoriteVenueCard(
                      place: place,
                      onFavorite: () => onFavorite(place),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class FavoriteEmptyState extends StatelessWidget {
  const FavoriteEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return DelayedFadeSlide(
      delay: const Duration(milliseconds: 260),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: FavoriteScreenColors.card(context),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: FavoriteScreenColors.border(context)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.favorite_border,
                color: FavoriteScreenColors.primary(context),
                size: 42,
              ),
              const SizedBox(height: 12),
              Text(
                'Favori listen boş',
                style: TextStyle(
                  color: FavoriteScreenColors.text(context),
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Mekan kartlarındaki kalp ikonuyla favori ekleyebilirsin.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: FavoriteScreenColors.muted(context),
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FavoriteVenueCard extends StatefulWidget {
  const FavoriteVenueCard({
    super.key,
    required this.place,
    required this.onFavorite,
  });

  final Place place;
  final VoidCallback onFavorite;

  @override
  State<FavoriteVenueCard> createState() => _FavoriteVenueCardState();
}

class _FavoriteVenueCardState extends State<FavoriteVenueCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _hovered ? -3 : 0, 0),
        decoration: BoxDecoration(
          color: FavoriteScreenColors.card(context),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _hovered
                ? FavoriteScreenColors.primary(context)
                : FavoriteScreenColors.border(context),
          ),
          boxShadow: [
            BoxShadow(
              color: FavoriteScreenColors.primary(
                context,
              ).withValues(alpha: _hovered ? .16 : .05),
              blurRadius: _hovered ? 22 : 12,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            splashColor: FavoriteScreenColors.secondary(
              context,
            ).withValues(alpha: .14),
            highlightColor: FavoriteScreenColors.primary(
              context,
            ).withValues(alpha: .08),
            onTap: () => openDetail(context, widget.place),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    const SizedBox(
                      height: 180,
                      width: double.infinity,
                      child: FavoriteMapPreview(),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: FavoriteHeartButton(onPressed: widget.onFavorite),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.place.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: FavoriteScreenColors.text(context),
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: FavoriteScreenColors.muted(context),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              widget.place.address,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: FavoriteScreenColors.muted(context),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FavoriteTag(
                            icon: Icons.groups_rounded,
                            text: widget.place.category,
                          ),
                          FavoriteTag(
                            icon: Icons.star_rounded,
                            text: widget.place.ratingText,
                          ),
                          FavoriteTag(
                            icon: Icons.schedule_rounded,
                            text: widget.place.openStatus,
                            showPulse: widget.place.isOpen,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      FavoriteActionButton(
                        icon: Icons.arrow_forward,
                        label: 'Detayı Gör',
                        onPressed: () => openDetail(context, widget.place),
                      ),
                      const SizedBox(height: 10),
                      FavoriteActionButton(
                        icon: Icons.favorite,
                        label: 'Favoride',
                        onPressed: widget.onFavorite,
                      ),
                    ],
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

class FavoriteMapPreview extends StatefulWidget {
  const FavoriteMapPreview({super.key});

  @override
  State<FavoriteMapPreview> createState() => _FavoriteMapPreviewState();
}

class _FavoriteMapPreviewState extends State<FavoriteMapPreview>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final wave = math.sin(_controller.value * math.pi * 2);
        final lift = -10 * (wave + 1) / 2;
        final shadowScale = 1.18 - (.22 * (wave + 1) / 2);
        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: FavoriteMapGridPainter(
                _controller.value,
                background: FavoriteScreenColors.card(context),
                primary: FavoriteScreenColors.primary(context),
                secondary: FavoriteScreenColors.secondary(context),
              ),
            ),
            Center(
              child: Transform.scale(
                scaleX: shadowScale,
                scaleY: .38 * shadowScale,
                child: Container(
                  width: 42,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: .34),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
            Center(
              child: Transform.translate(
                offset: Offset(0, lift - 14),
                child: Icon(
                  Icons.location_on,
                  color: FavoriteScreenColors.primary(context),
                  size: 48,
                  shadows: const [
                    Shadow(
                      color: Color(0x66FF8C2A),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class FavoriteMapGridPainter extends CustomPainter {
  const FavoriteMapGridPainter(
    this.progress, {
    required this.background,
    required this.primary,
    required this.secondary,
  });

  final double progress;
  final Color background;
  final Color primary;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);

    final linePaint = Paint()
      ..color = primary.withValues(alpha: .13)
      ..strokeWidth = 1;
    final glowPaint = Paint()
      ..color = secondary.withValues(alpha: .08)
      ..strokeWidth = 2;
    final offset = progress * 28;

    for (var x = -28.0 + offset; x < size.width + 28; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x + 34, size.height), linePaint);
    }
    for (var y = -28.0 + offset; y < size.height + 28; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y - 24), linePaint);
    }
    for (var x = -80.0 + progress * 120; x < size.width + 80; x += 120) {
      canvas.drawLine(Offset(x, 0), Offset(x + 54, size.height), glowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant FavoriteMapGridPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class FavoriteHeartButton extends StatefulWidget {
  const FavoriteHeartButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<FavoriteHeartButton> createState() => _FavoriteHeartButtonState();
}

class _FavoriteHeartButtonState extends State<FavoriteHeartButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1, end: 1.28), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 1.28, end: .92), weight: 25),
      TweenSequenceItem(tween: Tween(begin: .92, end: 1), weight: 40),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    await _controller.forward(from: 0);
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Material(
        color: FavoriteScreenColors.primary(context),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          splashColor: Colors.white.withValues(alpha: .22),
          onTap: _handleTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              Icons.favorite,
              color: FavoriteScreenColors.text(context),
            ),
          ),
        ),
      ),
    );
  }
}

class FavoriteTag extends StatelessWidget {
  const FavoriteTag({
    super.key,
    required this.icon,
    required this.text,
    this.showPulse = false,
  });

  final IconData icon;
  final String text;
  final bool showPulse;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: FavoriteScreenColors.tag(context),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: FavoriteScreenColors.primary(context).withValues(alpha: .18),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showPulse) ...[const PulsingOpenDot(), const SizedBox(width: 6)],
          Icon(icon, size: 14, color: FavoriteScreenColors.primary(context)),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              color: FavoriteScreenColors.primary(context),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class PulsingOpenDot extends StatefulWidget {
  const PulsingOpenDot({super.key});

  @override
  State<PulsingOpenDot> createState() => _PulsingOpenDotState();
}

class _PulsingOpenDotState extends State<PulsingOpenDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final value = Curves.easeInOut.transform(_controller.value);
        return Opacity(
          opacity: .45 + value * .55,
          child: Transform.scale(scale: .78 + value * .38, child: child),
        );
      },
      child: Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          color: FavoriteScreenColors.openGreen(context),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class FavoriteActionButton extends StatelessWidget {
  const FavoriteActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: FavoriteScreenColors.card(context),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        splashColor: FavoriteScreenColors.secondary(
          context,
        ).withValues(alpha: .18),
        highlightColor: FavoriteScreenColors.primary(
          context,
        ).withValues(alpha: .08),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: FavoriteScreenColors.border(context)),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: FavoriteScreenColors.text(context)),
              const SizedBox(width: 9),
              Text(
                label,
                style: TextStyle(
                  color: FavoriteScreenColors.text(context),
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
