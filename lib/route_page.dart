part of 'main.dart';

class RoutePage extends StatefulWidget {
  const RoutePage({
    super.key,
    required this.places,
    required this.isLoading,
    required this.error,
    required this.onReload,
  });

  final List<Place> places;
  final bool isLoading;
  final String? error;
  final VoidCallback onReload;

  @override
  State<RoutePage> createState() => _RoutePageState();
}

class _RoutePageState extends State<RoutePage> {
  String _hours = '2_4';
  String _style = 'klasik';
  int _routeSeed = nextRouteSeed();
  int _routeVersion = 0;
  List<RouteStop> _route = [];
  UserLocation? _location;
  bool _locating = true;
  String? _locationError;

  @override
  void initState() {
    super.initState();
    _route = buildRoute(widget.places, _style, hours: _hours, seed: _routeSeed);
    _loadLocation();
  }

  @override
  void didUpdateWidget(covariant RoutePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.places != widget.places) {
      _refreshRoute();
    }
  }

  void _createRoute() {
    if (widget.places.isEmpty) {
      widget.onReload();
      return;
    }
    _refreshRoute(reshuffle: true);
  }

  void _refreshRoute({bool reshuffle = false}) {
    setState(() {
      if (reshuffle) {
        _routeSeed = nextRouteSeed();
      }
      _routeVersion++;
      _route = buildRoute(
        widget.places,
        _style,
        hours: _hours,
        origin: _location,
        seed: _routeSeed,
      );
    });
  }

  Future<void> _loadLocation() async {
    setState(() {
      _locating = true;
      _locationError = null;
    });
    try {
      final location = await getCurrentUserLocation();
      if (!mounted) return;
      setState(() {
        _location = location;
        _routeVersion++;
        _route = buildRoute(
          widget.places,
          _style,
          hours: _hours,
          origin: location,
          seed: _routeSeed,
        );
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _locationError = error.toString();
        _routeVersion++;
        _route = buildRoute(
          widget.places,
          _style,
          hours: _hours,
          seed: _routeSeed,
        );
      });
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _setHours(String value) {
    setState(() {
      _hours = value;
      _routeVersion++;
      _route = buildRoute(
        widget.places,
        _style,
        hours: value,
        origin: _location,
        seed: _routeSeed,
      );
    });
  }

  void _setStyle(String value) {
    setState(() {
      _style = value;
      _routeVersion++;
      _route = buildRoute(
        widget.places,
        value,
        hours: _hours,
        origin: _location,
        seed: _routeSeed,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: panelDecoration(context),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rotam',
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(
                              color: palette.text,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Vaktine ve lezzet tarzına göre seçilmiş duraklarla akıcı bir keşif planı.',
                        style: TextStyle(
                          color: palette.muted,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          RouteStatusPill(
                            icon: _location == null
                                ? Icons.location_searching
                                : Icons.my_location,
                            text: _locating
                                ? 'Konum aranıyor'
                                : _location == null
                                ? 'Merkez bazlı'
                                : 'Konum aktif',
                          ),
                          RouteStatusPill(
                            icon: Icons.restaurant_menu,
                            text: routeStyleLabel(_style),
                          ),
                          RouteStatusPill(
                            icon: Icons.timer_outlined,
                            text: '${routeHourLabel(_hours)} saat',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                CircleAvatar(
                  radius: 40,
                  backgroundColor: palette.accent.withValues(alpha: .18),
                  child: Icon(Icons.signpost, color: palette.accent, size: 42),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: RouteMetric(
                  label: 'Durak',
                  value: '${_route.length}',
                  caption: 'Planlanan nokta',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: RouteMetric(
                  label: 'Mesafe',
                  value: routeDistance(_route).toStringAsFixed(1),
                  caption: 'Yaklaşık km',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: RouteMetric(
                  label: 'Tarz',
                  value: routeStyleLabel(_style),
                  caption: routeHourLabel(_hours),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          RouteStyleSelector(value: _style, onChanged: _setStyle),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: panelDecoration(context),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: FilterDropdown<String>(
                        label: 'Vakit',
                        value: _hours,
                        icon: Icons.schedule_rounded,
                        items: const {
                          '1_2': '1-2 saat',
                          '2_4': '2-4 saat',
                          '4_plus': '4+ saat',
                        },
                        onChanged: _setHours,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilterDropdown<String>(
                        label: 'Lezzet Tarzı',
                        value: _style,
                        icon: Icons.restaurant_menu_rounded,
                        items: const {
                          'klasik': 'Klasik Gurme',
                          'kahvalti': 'Kahvaltı',
                          'tatli': 'Tatlı',
                          'kahve': 'Kahve',
                          'sokak': 'Sokak Lezzeti',
                        },
                        onChanged: _setStyle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _createRoute,
                  icon: TweenAnimationBuilder<double>(
                    key: ValueKey(_routeVersion),
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 520),
                    curve: Curves.easeOutBack,
                    builder: (context, value, child) {
                      return Transform.rotate(
                        angle: value * math.pi * 1.6,
                        child: child,
                      );
                    },
                    child: const Icon(Icons.auto_awesome),
                  ),
                  label: const Text('Rotayı Yenile'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
                if (_locationError != null) ...[
                  const SizedBox(height: 8),
                  RouteNotice(
                    icon: Icons.info_outline,
                    text:
                        'Konum alınamadı, rota şehir merkezinden hesaplandı. $_locationError',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          RoutePlan(
            route: _route,
            isLoading: widget.isLoading,
            error: widget.error,
            hasPlaces: widget.places.isNotEmpty,
            origin: _location,
            animationKey: _routeVersion,
            onReload: widget.onReload,
            onCreateRoute: _createRoute,
          ),
        ],
      ),
    );
  }
}

class RouteStatusPill extends StatelessWidget {
  const RouteStatusPill({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: palette.surfaceSoft,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: palette.accent),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: palette.text,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class RouteNotice extends StatelessWidget {
  const RouteNotice({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.accent.withValues(alpha: context.isDark ? .16 : .08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.accent.withValues(alpha: .24)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: palette.accent, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: palette.text,
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RouteMetric extends StatelessWidget {
  const RouteMetric({
    super.key,
    required this.label,
    required this.value,
    required this.caption,
  });

  final String label;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: panelDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: palette.muted,
              fontWeight: FontWeight.w900,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: palette.text,
              fontWeight: FontWeight.w900,
              fontSize: 25,
            ),
          ),
          const SizedBox(height: 4),
          Text(caption, style: TextStyle(color: palette.muted)),
        ],
      ),
    );
  }
}

class RouteStyleSelector extends StatelessWidget {
  const RouteStyleSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final options = const [
      RouteStyleOption(
        value: 'klasik',
        icon: Icons.restaurant_menu,
        title: 'Klasik',
        subtitle: 'Fırın, restoran, tatlı',
      ),
      RouteStyleOption(
        value: 'kahvalti',
        icon: Icons.free_breakfast,
        title: 'Kahvaltı',
        subtitle: 'Fırın, kahvaltı, kafe',
      ),
      RouteStyleOption(
        value: 'tatli',
        icon: Icons.cake,
        title: 'Tatlı',
        subtitle: 'Tatlıcı, dondurma, kahve',
      ),
      RouteStyleOption(
        value: 'kahve',
        icon: Icons.coffee,
        title: 'Kahve',
        subtitle: 'Kafe ve sakin mola',
      ),
      RouteStyleOption(
        value: 'sokak',
        icon: Icons.local_fire_department,
        title: 'Sokak',
        subtitle: 'Döner, kebap, hızlı durak',
      ),
    ];
    return SizedBox(
      height: 108,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final option = options[index];
          return SizedBox(
            width: 180,
            child: RouteStyleCard(
              option: option,
              selected: option.value == value,
              onTap: () => onChanged(option.value),
            ),
          );
        },
      ),
    );
  }
}

class RouteStyleOption {
  const RouteStyleOption({
    required this.value,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final String value;
  final IconData icon;
  final String title;
  final String subtitle;
}

class RouteStyleCard extends StatelessWidget {
  const RouteStyleCard({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final RouteStyleOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: selected
          ? palette.accent.withValues(alpha: context.isDark ? .18 : .1)
          : palette.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? palette.accent : palette.border,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: palette.accent.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(option.icon, color: palette.accent, size: 21),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.text,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      option.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.muted,
                        fontSize: 12,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RoutePresetGrid extends StatelessWidget {
  const RoutePresetGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final presets = const [
      (
        Icons.free_breakfast,
        'Kahvaltı Rotası',
        'Fırından başlayıp sakin kafe durağıyla tamamlanan sabah akışı.',
      ),
      (
        Icons.cake,
        'Tatlı Rotası',
        'Tatlıcı, dondurma ve kahve odaklı keyifli bir lezzet turu.',
      ),
      (
        Icons.coffee,
        'Kahve Rotası',
        'Kafe ağırlıklı, kısa molalarla yenilenen şehir keşfi.',
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 760;
        final cards = presets
            .map((p) => RoutePreset(icon: p.$1, title: p.$2, text: p.$3))
            .toList();
        if (narrow) {
          return Column(
            children: [
              for (final card in cards)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: card,
                ),
            ],
          );
        }
        return Row(
          children: [
            for (final card in cards)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: card,
                ),
              ),
          ],
        );
      },
    );
  }
}

class RoutePreset extends StatelessWidget {
  const RoutePreset({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: panelDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: palette.accent),
          const SizedBox(height: 10),
          Text(
            title,
            style: TextStyle(
              color: palette.text,
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(text, style: TextStyle(color: palette.muted, height: 1.35)),
        ],
      ),
    );
  }
}

class RoutePlan extends StatelessWidget {
  const RoutePlan({
    super.key,
    required this.route,
    required this.isLoading,
    required this.error,
    required this.hasPlaces,
    required this.origin,
    required this.animationKey,
    required this.onReload,
    required this.onCreateRoute,
  });

  final List<RouteStop> route;
  final bool isLoading;
  final String? error;
  final bool hasPlaces;
  final UserLocation? origin;
  final int animationKey;
  final VoidCallback onReload;
  final VoidCallback onCreateRoute;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: panelDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Durak Planı',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: palette.text,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (route.isNotEmpty) ...[
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: () =>
                  launchExternal(routeDirectionsUrl(route, origin: origin)),
              icon: const Icon(Icons.map),
              label: const Text('Haritada Rotayı Aç'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(46),
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (isLoading)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: palette.surfaceSoft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: palette.border),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: palette.accent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Mekanlar yükleniyor, rota birazdan hazırlanacak.',
                      style: TextStyle(color: palette.muted),
                    ),
                  ),
                ],
              ),
            )
          else if (error != null)
            RouteEmptyState(
              icon: Icons.cloud_off_outlined,
              text: 'Mekanlar alınamadı: $error',
              actionLabel: 'Tekrar dene',
              onAction: onReload,
            )
          else if (!hasPlaces)
            RouteEmptyState(
              icon: Icons.storefront_outlined,
              text: 'Rota oluşturmak için önce mekan listesi gerekiyor.',
              actionLabel: 'Mekanları yükle',
              onAction: onReload,
            )
          else if (route.isEmpty)
            RouteEmptyState(
              icon: Icons.route_outlined,
              text:
                  'Rota oluşturulamadı. Vakit veya tarz seçimini değiştirip tekrar dene.',
              actionLabel: 'Rotayı oluştur',
              onAction: onCreateRoute,
            )
          else
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 360),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final offset = Tween(
                  begin: const Offset(0, .04),
                  end: Offset.zero,
                ).animate(animation);
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(position: offset, child: child),
                );
              },
              child: Column(
                key: ValueKey(routeAnimationSignature(route, animationKey)),
                children: [
                  ...route.asMap().entries.map(
                    (entry) => RouteStopTile(
                      index: entry.key,
                      stop: entry.value,
                      animationKey: animationKey,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class RouteStopTile extends StatelessWidget {
  const RouteStopTile({
    super.key,
    required this.index,
    required this.stop,
    required this.animationKey,
  });

  final int index;
  final RouteStop stop;
  final int animationKey;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return TweenAnimationBuilder<double>(
      key: ValueKey('$animationKey-${stop.place.id}-$index'),
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 360 + index * 90),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 18),
            child: child,
          ),
        );
      },
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(
          backgroundColor: palette.accent.withValues(alpha: .16),
          child: Text(
            '${index + 1}',
            style: TextStyle(
              color: palette.accent,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        title: Text(
          stop.stage,
          style: TextStyle(color: palette.text, fontWeight: FontWeight.w900),
        ),
        subtitle: Text(
          '${stop.place.name} · '
          '${stop.distanceFromPrevious.toStringAsFixed(1)} km\n'
          '${stop.place.address}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: true,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '+${formatRouteMinutes(stop.arrivalMinutes)}',
              style: TextStyle(
                color: palette.accent,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${stop.travelMinutes} dk yol',
              style: TextStyle(color: palette.muted, fontSize: 12),
            ),
          ],
        ),
        onTap: () => openDetail(context, stop.place),
      ),
    );
  }
}

class RouteEmptyState extends StatelessWidget {
  const RouteEmptyState({
    super.key,
    required this.icon,
    required this.text,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String text;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surfaceSoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: palette.accent),
              const SizedBox(width: 10),
              Expanded(
                child: Text(text, style: TextStyle(color: palette.muted)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(actionLabel),
            ),
          ),
        ],
      ),
    );
  }
}

class RouteStop {
  const RouteStop({
    required this.stage,
    required this.place,
    required this.distanceFromPrevious,
    required this.travelMinutes,
    required this.arrivalMinutes,
    required this.stayMinutes,
  });

  final String stage;
  final Place place;
  final double distanceFromPrevious;
  final int travelMinutes;
  final int arrivalMinutes;
  final int stayMinutes;
}

List<RouteStop> buildRoute(
  List<Place> places,
  String style, {
  required String hours,
  UserLocation? origin,
  int seed = 0,
}) {
  final categoryFlow = routeCategoryFlow(style);
  final stages = ['Başlangıç', 'Ana Durak', 'Tatlı / Kahve'];
  final indexedPlaces = places.indexed.toList();
  final used = <int>{};
  final route = <RouteStop>[];
  var currentLatitude = origin?.latitude ?? 37.5753;
  var currentLongitude = origin?.longitude ?? 36.9228;
  var elapsedMinutes = 0;
  for (var index = 0; index < stages.length; index++) {
    final stage = stages[index];
    final stageCategories = categoryFlow[index];
    final preferred =
        indexedPlaces
            .where(
              (candidate) =>
                  !used.contains(candidate.$1) &&
                  routeCategoryMatches(candidate.$2.category, stageCategories),
            )
            .toList()
          ..sort(
            (a, b) => compareRoutePlaces(
              a.$2,
              b.$2,
              currentLatitude,
              currentLongitude,
            ),
          );
    final fallback =
        indexedPlaces
            .where((candidate) => !used.contains(candidate.$1))
            .toList()
          ..sort(
            (a, b) => compareRoutePlaces(
              a.$2,
              b.$2,
              currentLatitude,
              currentLongitude,
            ),
          );
    final candidate = pickRouteCandidate(
      preferred.isNotEmpty ? preferred : fallback,
      stageIndex: index,
      seed: seed,
    );
    if (candidate == null) continue;
    final place = candidate.$2;
    final distance = distanceKm(
      currentLatitude,
      currentLongitude,
      place.latitude,
      place.longitude,
    );
    final travelMinutes = estimateTravelMinutes(distance);
    final arrivalMinutes = elapsedMinutes + travelMinutes;
    final stayMinutes = routeStayMinutes(hours, route.length);
    used.add(candidate.$1);
    route.add(
      RouteStop(
        stage: stage,
        place: place,
        distanceFromPrevious: distance,
        travelMinutes: travelMinutes,
        arrivalMinutes: arrivalMinutes,
        stayMinutes: stayMinutes,
      ),
    );
    elapsedMinutes = arrivalMinutes + stayMinutes;
    if (place.latitude != 0 && place.longitude != 0) {
      currentLatitude = place.latitude;
      currentLongitude = place.longitude;
    }
  }
  return route;
}

(int, Place)? pickRouteCandidate(
  List<(int, Place)> candidates, {
  required int stageIndex,
  required int seed,
}) {
  if (candidates.isEmpty) return null;
  final windowSize = math.min(candidates.length, stageIndex == 0 ? 8 : 6);
  final random = math.Random(seed + stageIndex * 9973 + candidates.length * 37);
  final index = random.nextInt(windowSize);
  return candidates[index];
}

List<List<String>> routeCategoryFlow(String style) {
  return switch (style) {
    'kahvalti' => [
      ['Fırın', 'Kahvaltı'],
      ['Kahvaltı', 'Kafe'],
      ['Kafe', 'Tatlıcı'],
    ],
    'tatli' => [
      ['Restoran', 'Kafe'],
      ['Tatlıcı', 'Dondurma'],
      ['Kafe', 'Tatlıcı'],
    ],
    'kahve' => [
      ['Kafe', 'Kahve'],
      ['Tatlıcı', 'Kafe'],
      ['Kafe', 'Restoran'],
    ],
    'sokak' => [
      ['Sokak Lezzeti', 'Döner', 'Kebap'],
      ['Döner', 'Kebap', 'Restoran'],
      ['Tatlıcı', 'Kafe'],
    ],
    _ => [
      ['Fırın', 'Kahvaltı', 'Kafe'],
      ['Restoran', 'Kebap', 'Döner'],
      ['Tatlıcı', 'Kafe'],
    ],
  };
}

bool routeCategoryMatches(String category, List<String> targets) {
  final normalizedCategory = normalizeRouteText(category);
  return targets.any(
    (target) => normalizedCategory.contains(normalizeRouteText(target)),
  );
}

String normalizeRouteText(String value) {
  return value
      .replaceAll('İ', 'i')
      .toLowerCase()
      .replaceAll('ı', 'i')
      .replaceAll('ğ', 'g')
      .replaceAll('ü', 'u')
      .replaceAll('ş', 's')
      .replaceAll('ö', 'o')
      .replaceAll('ç', 'c')
      .replaceAll('â', 'a')
      .replaceAll('î', 'i')
      .replaceAll('û', 'u');
}

double routeDistance(List<RouteStop> route) {
  return route.fold(0, (total, stop) => total + stop.distanceFromPrevious);
}

int nextRouteSeed() => DateTime.now().microsecondsSinceEpoch & 0x3fffffff;

String routeDirectionsUrl(List<RouteStop> route, {UserLocation? origin}) {
  if (route.isEmpty) return 'https://www.google.com/maps';

  final firstStop = route.first.place;
  final lastStop = route.last.place;
  final waypoints = route.length > 2
      ? route.sublist(1, route.length - 1).map((stop) {
          return routePlaceQuery(stop.place);
        }).toList()
      : <String>[];

  final queryParameters = <String, String>{
    'api': '1',
    'travelmode': 'driving',
    'origin': origin == null
        ? routePlaceQuery(firstStop)
        : '${origin.latitude},${origin.longitude}',
    'destination': routePlaceQuery(lastStop),
    if (waypoints.isNotEmpty) 'waypoints': waypoints.join('|'),
  };

  return Uri.https('www.google.com', '/maps/dir/', queryParameters).toString();
}

String routePlaceQuery(Place place) {
  if (place.latitude != 0 && place.longitude != 0) {
    return '${place.latitude},${place.longitude}';
  }
  return [
    place.name,
    place.address,
  ].where((item) => item.isNotEmpty).join(', ');
}

String routeAnimationSignature(List<RouteStop> route, int animationKey) {
  final stops = route.map((stop) => '${stop.stage}:${stop.place.id}').join('|');
  return '$animationKey:$stops';
}

int compareRoutePlaces(Place a, Place b, double latitude, double longitude) {
  final distanceCompare = distanceKm(
    latitude,
    longitude,
    a.latitude,
    a.longitude,
  ).compareTo(distanceKm(latitude, longitude, b.latitude, b.longitude));
  if (distanceCompare != 0) return distanceCompare;
  return b.rating.compareTo(a.rating);
}

int estimateTravelMinutes(double distanceKm) {
  if (distanceKm >= 9999) return 0;
  return math.max(5, (distanceKm / 24 * 60).round() + 4);
}

int routeStayMinutes(String hours, int index) {
  final base = switch (hours) {
    '1_2' => 22,
    '4_plus' => 58,
    _ => 38,
  };
  if (index == 1) return base + 12;
  return base;
}

String formatRouteMinutes(int minutes) {
  if (minutes < 60) return '$minutes dk';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (rest == 0) return '$hours sa';
  return '$hours sa $rest dk';
}

String routeStyleLabel(String style) {
  return switch (style) {
    'kahvalti' => 'Kahvaltı',
    'tatli' => 'Tatlı',
    'kahve' => 'Kahve',
    'sokak' => 'Sokak',
    _ => 'Klasik',
  };
}

String routeHourLabel(String hours) {
  return switch (hours) {
    '1_2' => '1-2',
    '4_plus' => '4+',
    _ => '2-4',
  };
}
