part of 'main.dart';

class AdminPanel extends StatelessWidget {
  const AdminPanel({
    super.key,
    required this.places,
    required this.favoritesCount,
    required this.reviews,
    required this.onPlacesChanged,
  });

  final List<Place> places;
  final int favoritesCount;
  final List<UserReview> reviews;
  final VoidCallback onPlacesChanged;

  Future<void> _openAddPlace(BuildContext context) async {
    final token = AppSession.token;
    if (token == null) {
      _showAdminSnack(context, 'Mekan eklemek için giriş gerekli.');
      return;
    }

    final created = await showDialog<bool>(
      context: context,
      builder: (_) => AddPlaceDialog(
        token: token,
        categories: places.map((place) => place.category).toSet().toList()
          ..sort(),
      ),
    );
    if (created == true && context.mounted) {
      onPlacesChanged();
      _showAdminSnack(context, 'Mekan eklendi, liste yenileniyor.');
    }
  }

  void _openReports(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => ReportsDialog(
        places: places,
        favoritesCount: favoritesCount,
        reviews: reviews,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: panelDecoration(context),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 620;
          final actions = [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _openAddPlace(context),
                icon: const Icon(Icons.add_business),
                label: const Text('Mekan Ekle'),
              ),
            ),
            SizedBox(width: narrow ? 0 : 10, height: narrow ? 10 : 0),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _openReports(context),
                icon: const Icon(Icons.analytics_outlined),
                label: const Text('Raporlar'),
              ),
            ),
          ];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: palette.accent.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.admin_panel_settings,
                      color: palette.accent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Yönetici Araçları',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          '${places.length} mekan · $favoritesCount favori · ${reviews.length} yorum',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: palette.muted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              narrow ? Column(children: actions) : Row(children: actions),
            ],
          );
        },
      ),
    );
  }
}

class AddPlaceDialog extends StatefulWidget {
  const AddPlaceDialog({
    super.key,
    required this.token,
    required this.categories,
  });

  final String token;
  final List<String> categories;

  @override
  State<AddPlaceDialog> createState() => _AddPlaceDialogState();
}

class _AddPlaceDialogState extends State<AddPlaceDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _category = TextEditingController();
  final _address = TextEditingController(text: 'Kahramanmaraş');
  final _description = TextEditingController();
  final _phone = TextEditingController();
  final _website = TextEditingController();
  final _mapsUrl = TextEditingController();
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();
  bool _saving = false;
  bool _isOpen = true;

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    _address.dispose();
    _description.dispose();
    _phone.dispose();
    _website.dispose();
    _mapsUrl.dispose();
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ApiClient().createPlace(
        widget.token,
        CreatePlaceInput(
          name: _name.text.trim(),
          category: _category.text.trim(),
          address: _address.text.trim(),
          description: _description.text.trim(),
          phone: _phone.text.trim(),
          website: _website.text.trim(),
          mapsUrl: _mapsUrl.text.trim(),
          latitude: double.tryParse(_latitude.text.trim().replaceAll(',', '.')),
          longitude: double.tryParse(
            _longitude.text.trim().replaceAll(',', '.'),
          ),
          isOpen: _isOpen,
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) _showAdminSnack(context, error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Dialog(
      insetPadding: const EdgeInsets.all(18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DialogHeader(
                  icon: Icons.add_business,
                  title: 'Mekan Ekle',
                  subtitle: ApiClient.baseUrl,
                ),
                const SizedBox(height: 18),
                _ResponsiveFields(
                  children: [
                    _AdminTextField(
                      controller: _name,
                      label: 'Mekan adı',
                      icon: Icons.storefront,
                      required: true,
                    ),
                    _AdminTextField(
                      controller: _category,
                      label: 'Kategori',
                      icon: Icons.category,
                      required: true,
                      suggestions: widget.categories,
                    ),
                    _AdminTextField(
                      controller: _address,
                      label: 'Adres',
                      icon: Icons.place,
                      required: true,
                      maxLines: 2,
                    ),
                    _AdminTextField(
                      controller: _phone,
                      label: 'Telefon',
                      icon: Icons.phone,
                    ),
                    _AdminTextField(
                      controller: _website,
                      label: 'Web sitesi',
                      icon: Icons.language,
                    ),
                    _AdminTextField(
                      controller: _mapsUrl,
                      label: 'Google Maps URL',
                      icon: Icons.map,
                    ),
                    _AdminTextField(
                      controller: _latitude,
                      label: 'Latitude',
                      icon: Icons.my_location,
                      keyboardType: TextInputType.number,
                    ),
                    _AdminTextField(
                      controller: _longitude,
                      label: 'Longitude',
                      icon: Icons.explore,
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Açıklama',
                    prefixIcon: Icon(Icons.notes),
                  ),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  value: _isOpen,
                  onChanged: (value) => setState(() => _isOpen = value),
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Şu an açık',
                    style: TextStyle(
                      color: palette.text,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  activeThumbColor: palette.success,
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _saving
                            ? null
                            : () => Navigator.pop(context),
                        child: const Text('Vazgeç'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _saving ? null : _save,
                        icon: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save),
                        label: Text(_saving ? 'Kaydediliyor' : 'Kaydet'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ReportsDialog extends StatelessWidget {
  const ReportsDialog({
    super.key,
    required this.places,
    required this.favoritesCount,
    required this.reviews,
  });

  final List<Place> places;
  final int favoritesCount;
  final List<UserReview> reviews;

  @override
  Widget build(BuildContext context) {
    final rated = places.where((place) => place.rating > 0).toList();
    final avgRating = rated.isEmpty
        ? 0.0
        : rated.map((place) => place.rating).reduce((a, b) => a + b) /
              rated.length;
    final categories = <String, int>{};
    for (final place in places) {
      categories.update(
        place.category,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    final categoryRows = categories.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topPlaces = [...rated]..sort((a, b) => b.rating.compareTo(a.rating));
    final openPlaces = places.where((place) => place.isOpen).length;
    final photoPlaces = places.where((place) => place.hasPhoto).length;

    return Dialog(
      insetPadding: const EdgeInsets.all(18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _DialogHeader(
                icon: Icons.analytics_outlined,
                title: 'Raporlar',
                subtitle: 'Mekan performansı ve içerik dağılımı',
              ),
              const SizedBox(height: 18),
              _ReportMetricGrid(
                metrics: [
                  _ReportMetric('Mekan', '${places.length}', Icons.storefront),
                  _ReportMetric(
                    'Ortalama',
                    avgRating == 0 ? '-' : avgRating.toStringAsFixed(1),
                    Icons.star,
                  ),
                  _ReportMetric('Açık', '$openPlaces', Icons.schedule),
                  _ReportMetric('Fotoğraflı', '$photoPlaces', Icons.photo),
                  _ReportMetric('Favori', '$favoritesCount', Icons.favorite),
                  _ReportMetric('Yorum', '${reviews.length}', Icons.comment),
                ],
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final narrow = constraints.maxWidth < 760;
                  final panels = [
                    _ReportPanel(
                      title: 'Kategori Dağılımı',
                      child: Column(
                        children: [
                          for (final entry in categoryRows.take(7))
                            _ReportBar(
                              label: entry.key,
                              value: entry.value,
                              maxValue: categoryRows.first.value,
                            ),
                        ],
                      ),
                    ),
                    _ReportPanel(
                      title: 'En Yüksek Puan',
                      child: Column(
                        children: [
                          for (final place in topPlaces.take(5))
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                place.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              subtitle: Text(place.category),
                              trailing: SmallBadge(
                                icon: Icons.star,
                                text: place.ratingText,
                              ),
                              onTap: () => openDetail(context, place),
                            ),
                        ],
                      ),
                    ),
                  ];
                  if (narrow) {
                    return Column(
                      children: [
                        panels[0],
                        const SizedBox(height: 12),
                        panels[1],
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: panels[0]),
                      const SizedBox(width: 12),
                      Expanded(child: panels[1]),
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.done),
                  label: const Text('Tamam'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CreatePlaceInput {
  const CreatePlaceInput({
    required this.name,
    required this.category,
    required this.address,
    required this.description,
    required this.phone,
    required this.website,
    required this.mapsUrl,
    required this.latitude,
    required this.longitude,
    required this.isOpen,
  });

  final String name;
  final String category;
  final String address;
  final String description;
  final String phone;
  final String website;
  final String mapsUrl;
  final double? latitude;
  final double? longitude;
  final bool isOpen;

  List<Map<String, Object?>> get payloads {
    final base = <String, Object?>{
      'isim': name,
      'kategori': category,
      'adres': address,
      'aciklama': description,
      'telefon': phone,
      'web_sitesi': website,
      'google_maps_url': mapsUrl,
    };
    if (latitude != null) base['latitude'] = latitude;
    if (longitude != null) base['longitude'] = longitude;

    final extended = Map<String, Object?>.from(base)..['simdi_acik'] = isOpen;
    final english = <String, Object?>{
      'name': name,
      'category': category,
      'address': address,
      'description': description,
      'phone': phone,
      'website': website,
      'google_maps_url': mapsUrl,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      'is_open': isOpen,
    };

    return [
      _compactPayload(base),
      _compactPayload(extended),
      _compactPayload(english),
    ];
  }

  Map<String, Object?> _compactPayload(Map<String, Object?> payload) {
    final next = Map<String, Object?>.from(payload);
    next.removeWhere(
      (_, value) => value == null || (value is String && value.trim().isEmpty),
    );
    return next;
  }
}

class _DialogHeader extends StatelessWidget {
  const _DialogHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: palette.accent.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: palette.accent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: palette.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ResponsiveFields extends StatelessWidget {
  const _ResponsiveFields({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth < 680
            ? constraints.maxWidth
            : (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

class _AdminTextField extends StatelessWidget {
  const _AdminTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.required = false,
    this.maxLines = 1,
    this.keyboardType,
    this.suggestions = const [],
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool required;
  final int maxLines;
  final TextInputType? keyboardType;
  final List<String> suggestions;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
          validator: required
              ? (value) => value == null || value.trim().isEmpty
                    ? 'Zorunlu alan'
                    : null
              : null,
        ),
        if (suggestions.isNotEmpty) ...[
          const SizedBox(height: 6),
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: suggestions.take(6).length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final item = suggestions[index];
                return ActionChip(
                  label: Text(item),
                  onPressed: () => controller.text = item,
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _ReportMetric {
  const _ReportMetric(this.label, this.value, this.icon);

  final String label;
  final String value;
  final IconData icon;
}

class _ReportMetricGrid extends StatelessWidget {
  const _ReportMetricGrid({required this.metrics});

  final List<_ReportMetric> metrics;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 820
            ? 3
            : constraints.maxWidth >= 520
            ? 2
            : 1;
        final width = (constraints.maxWidth - ((columns - 1) * 10)) / columns;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final metric in metrics)
              SizedBox(
                width: width,
                child: _ReportMetricCard(metric: metric),
              ),
          ],
        );
      },
    );
  }
}

class _ReportMetricCard extends StatelessWidget {
  const _ReportMetricCard({required this.metric});

  final _ReportMetric metric;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surfaceSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          Icon(metric.icon, color: palette.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  metric.label,
                  style: TextStyle(
                    color: palette.muted,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
                Text(
                  metric.value,
                  style: TextStyle(
                    color: palette.text,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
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

class _ReportPanel extends StatelessWidget {
  const _ReportPanel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _ReportBar extends StatelessWidget {
  const _ReportBar({
    required this.label,
    required this.value,
    required this.maxValue,
  });

  final String label;
  final int value;
  final int maxValue;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final ratio = maxValue == 0 ? 0.0 : value / maxValue;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.text,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '$value',
                style: TextStyle(
                  color: palette.accent,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              minHeight: 9,
              value: ratio,
              backgroundColor: palette.surfaceSoft,
              color: palette.accent,
            ),
          ),
        ],
      ),
    );
  }
}

void _showAdminSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
