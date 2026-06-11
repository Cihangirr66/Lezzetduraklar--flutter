part of 'main.dart';

class FamousFlavorColors {
  static Color bgPage(BuildContext context) => context.palette.page;
  static Color bgCard(BuildContext context) => context.palette.surface;
  static Color bgHeader(BuildContext context) => context.palette.surface;
  static Color borderCard(BuildContext context) => context.palette.border;
  static Color accentOrange(BuildContext context) => context.palette.accent;
  static Color textPrimary(BuildContext context) => context.palette.text;
  static Color textMuted(BuildContext context) => context.palette.muted;
}

class FamousFlavor {
  const FamousFlavor({required this.name, required this.description});

  final String name;
  final String description;
}

class FamousFoodsPage extends StatelessWidget {
  const FamousFoodsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final foods = const [
      FamousFlavor(
        name: 'Maraş Dondurması',
        description: 'Keçi sütü ve salep dokusuyla şehrin imza tatlısı.',
      ),
      FamousFlavor(
        name: 'Maraş Tarhanası',
        description: 'Çerez, çorba ve kızartma olarak sevilen yöresel lezzet.',
      ),
      FamousFlavor(
        name: 'Eli Böğründe',
        description: 'Kuzu eti, domates, biber ve soğanın tepside buluşması.',
      ),
      FamousFlavor(
        name: 'Sömelek Köfte',
        description: 'İnce bulgur ve baharatla hazırlanan geleneksel köfte.',
      ),
      FamousFlavor(
        name: 'Acem Pilavı',
        description: 'Et, pirinç, havuç ve baharat dengesiyle özel gün pilavı.',
      ),
      FamousFlavor(
        name: 'Maraş Çöreği',
        description: 'Baharatlı kokusu ve çayla uyumuyla klasik hamur işi.',
      ),
    ];

    return SafeArea(
      top: false,
      child: ColoredBox(
        color: FamousFlavorColors.bgPage(context),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            const SliverToBoxAdapter(child: FamousFlavorTitle()),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              sliver: SliverList.builder(
                itemCount: foods.length,
                itemBuilder: (context, index) {
                  return DelayedFadeSlide(
                    delay: Duration(milliseconds: index * 100 + 200),
                    child: FamousFlavorCard(item: foods[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FamousFlavorTitle extends StatelessWidget {
  const FamousFlavorTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return DelayedFadeSlide(
      delay: const Duration(milliseconds: 100),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: FamousFlavorColors.accentOrange(context),
                    borderRadius: const BorderRadius.all(Radius.circular(2)),
                  ),
                  child: const SizedBox(width: 4, height: 24),
                ),
                const SizedBox(width: 10),
                Text(
                  'Meşhur Lezzetler',
                  style: TextStyle(
                    color: FamousFlavorColors.textPrimary(context),
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(left: 14),
              child: Text(
                'Kahramanmaraş mutfağından öne çıkan tatlar.',
                style: TextStyle(
                  color: FamousFlavorColors.textMuted(context),
                  fontSize: 13,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FamousFlavorCard extends StatefulWidget {
  const FamousFlavorCard({super.key, required this.item});

  final FamousFlavor item;

  @override
  State<FamousFlavorCard> createState() => _FamousFlavorCardState();
}

class _FamousFlavorCardState extends State<FamousFlavorCard> {
  bool _pressed = false;
  bool _expanded = false;

  void _release({bool toggle = false}) {
    setState(() {
      _pressed = false;
      if (toggle) _expanded = !_expanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: _release,
      onTapUp: (_) => _release(toggle: true),
      child: AnimatedScale(
        scale: _pressed ? .97 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _expanded
                ? FamousFlavorColors.accentOrange(
                    context,
                  ).withValues(alpha: .08)
                : FamousFlavorColors.bgCard(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _expanded
                  ? FamousFlavorColors.accentOrange(
                      context,
                    ).withValues(alpha: .4)
                  : FamousFlavorColors.borderCard(context),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: FamousFlavorColors.accentOrange(
                    context,
                  ).withValues(alpha: _expanded ? .2 : .1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: FamousFlavorColors.accentOrange(
                      context,
                    ).withValues(alpha: _expanded ? .5 : .2),
                  ),
                ),
                child: Icon(
                  Icons.restaurant_menu,
                  size: 20,
                  color: FamousFlavorColors.accentOrange(context),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.item.name,
                      style: TextStyle(
                        color: FamousFlavorColors.textPrimary(context),
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedCrossFade(
                      duration: const Duration(milliseconds: 250),
                      crossFadeState: _expanded
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      firstChild: Text(
                        widget.item.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: FamousFlavorColors.textMuted(context),
                          fontSize: 12,
                          height: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      secondChild: Text(
                        widget.item.description,
                        style: TextStyle(
                          color: FamousFlavorColors.textMuted(
                            context,
                          ).withValues(alpha: .9),
                          fontSize: 12,
                          height: 1.6,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AnimatedRotation(
                turns: _expanded ? .5 : 0,
                duration: const Duration(milliseconds: 250),
                child: Icon(
                  Icons.keyboard_arrow_down,
                  size: 18,
                  color: FamousFlavorColors.accentOrange(
                    context,
                  ).withValues(alpha: .65),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
