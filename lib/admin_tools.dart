part of 'main.dart';

bool _hasAdminAccess() => AppSession.user?.isAdmin == true;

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
    if (!_hasAdminAccess()) {
      _showAdminSnack(
        context,
        'Bu işlem sadece cihangir kullanıcısı için açık.',
      );
      return;
    }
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

  Future<void> _openManagePlaces(BuildContext context) async {
    if (!_hasAdminAccess()) {
      _showAdminSnack(
        context,
        'Bu işlem sadece cihangir kullanıcısı için açık.',
      );
      return;
    }
    final token = AppSession.token;
    if (token == null) {
      _showAdminSnack(context, 'Mekanları yönetmek için giriş gerekli.');
      return;
    }

    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => ManagePlacesDialog(
        token: token,
        places: places,
        categories: places.map((place) => place.category).toSet().toList()
          ..sort(),
      ),
    );
    if (changed == true && context.mounted) {
      onPlacesChanged();
      _showAdminSnack(context, 'Mekan listesi güncellendi.');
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
              narrow
                  ? Column(
                      children: [
                        FilledButton.icon(
                          onPressed: () => _openAddPlace(context),
                          icon: const Icon(Icons.add_business),
                          label: const Text('Mekan Ekle'),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () => _openManagePlaces(context),
                          icon: const Icon(Icons.edit_location_alt_outlined),
                          label: const Text('Düzenle / Sil'),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () => _openReports(context),
                          icon: const Icon(Icons.analytics_outlined),
                          label: const Text('Raporlar'),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => _openAddPlace(context),
                            icon: const Icon(Icons.add_business),
                            label: const Text('Mekan Ekle'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _openManagePlaces(context),
                            icon: const Icon(Icons.edit_location_alt_outlined),
                            label: const Text('Düzenle / Sil'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _openReports(context),
                            icon: const Icon(Icons.analytics_outlined),
                            label: const Text('Raporlar'),
                          ),
                        ),
                      ],
                    ),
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
    this.initialPlace,
  });

  final String token;
  final List<String> categories;
  final Place? initialPlace;

  @override
  State<AddPlaceDialog> createState() => _AddPlaceDialogState();
}

class _AddPlaceDialogState extends State<AddPlaceDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _category;
  late final TextEditingController _address;
  late final TextEditingController _description;
  late final TextEditingController _phone;
  late final TextEditingController _website;
  late final TextEditingController _mapsUrl;
  late final TextEditingController _latitude;
  late final TextEditingController _longitude;
  bool _saving = false;
  bool _isOpen = true;

  bool get _editing => widget.initialPlace != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialPlace;
    _name = TextEditingController(text: initial?.name ?? '');
    _category = TextEditingController(text: initial?.category ?? '');
    _address = TextEditingController(
      text: initial?.address.isNotEmpty == true
          ? initial!.address
          : 'Kahramanmaraş',
    );
    _description = TextEditingController(text: initial?.description ?? '');
    _phone = TextEditingController(text: initial?.phone ?? '');
    _website = TextEditingController(text: initial?.website ?? '');
    _mapsUrl = TextEditingController(text: initial?.mapsUrl ?? '');
    _latitude = TextEditingController(
      text: initial == null || initial.latitude == 0
          ? ''
          : initial.latitude.toString(),
    );
    _longitude = TextEditingController(
      text: initial == null || initial.longitude == 0
          ? ''
          : initial.longitude.toString(),
    );
    _isOpen = initial?.isOpen ?? true;
  }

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
    if (!_hasAdminAccess()) {
      _showAdminSnack(
        context,
        'Mekan ekleme ve düzenleme sadece cihangir kullanıcısına açık.',
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final input = CreatePlaceInput(
        name: _name.text.trim(),
        category: _category.text.trim(),
        address: _address.text.trim(),
        description: _description.text.trim(),
        phone: _phone.text.trim(),
        website: _website.text.trim(),
        mapsUrl: _mapsUrl.text.trim(),
        latitude: double.tryParse(_latitude.text.trim().replaceAll(',', '.')),
        longitude: double.tryParse(_longitude.text.trim().replaceAll(',', '.')),
        isOpen: _isOpen,
      );
      if (_editing) {
        await ApiClient().updatePlace(
          widget.token,
          widget.initialPlace!.id,
          input,
        );
      } else {
        await ApiClient().createPlace(widget.token, input);
      }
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
                  icon: _editing ? Icons.edit_location_alt : Icons.add_business,
                  title: _editing ? 'Mekân Düzenle' : 'Mekân Ekle',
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
                            : Icon(_editing ? Icons.save_as : Icons.save),
                        label: Text(
                          _saving
                              ? 'Kaydediliyor'
                              : _editing
                              ? 'Güncelle'
                              : 'Kaydet',
                        ),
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

class ManagePlacesDialog extends StatefulWidget {
  const ManagePlacesDialog({
    super.key,
    required this.token,
    required this.places,
    required this.categories,
  });

  final String token;
  final List<Place> places;
  final List<String> categories;

  @override
  State<ManagePlacesDialog> createState() => _ManagePlacesDialogState();
}

class _ManagePlacesDialogState extends State<ManagePlacesDialog> {
  late List<Place> _places;
  bool _busy = false;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _places = [...widget.places]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  Future<void> _editPlace(Place place) async {
    if (!_hasAdminAccess()) {
      _showAdminSnack(
        context,
        'Mekân düzenleme sadece cihangir kullanıcısına açık.',
      );
      return;
    }
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AddPlaceDialog(
        token: widget.token,
        categories: widget.categories,
        initialPlace: place,
      ),
    );
    if (result == true && mounted) {
      final fresh = await ApiClient().fetchPlaces(forceRefresh: true);
      setState(() {
        _changed = true;
        _places = [
          ...fresh,
        ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      });
    }
  }

  Future<void> _deletePlace(Place place) async {
    if (!_hasAdminAccess()) {
      _showAdminSnack(
        context,
        'Mekân silme sadece cihangir kullanıcısına açık.',
      );
      return;
    }
    final approved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mekânı sil'),
        content: Text('${place.name} kalıcı olarak silinsin mi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (approved != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await ApiClient().deletePlace(widget.token, place.id);
      setState(() {
        _busy = false;
        _changed = true;
        _places.removeWhere((item) => item.id == place.id);
      });
      if (mounted) {
        _showAdminSnack(context, '${place.name} silindi.');
      }
    } catch (error) {
      if (mounted) {
        setState(() => _busy = false);
        _showAdminSnack(context, error.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920, maxHeight: 720),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _DialogHeader(
                icon: Icons.edit_location_alt_outlined,
                title: 'Mekân Yönetimi',
                subtitle: 'CRUD: ekle, güncelle ve sil',
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _places.isEmpty
                    ? const Center(child: Text('Listelenecek mekan yok.'))
                    : ListView.separated(
                        itemCount: _places.length,
                        separatorBuilder: (_, _) => const Divider(height: 18),
                        itemBuilder: (context, index) {
                          final place = _places[index];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              place.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            subtitle: Text(
                              '${place.category} • ${place.address}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Wrap(
                              spacing: 8,
                              children: [
                                IconButton.outlined(
                                  tooltip: 'Düzenle',
                                  onPressed: _busy
                                      ? null
                                      : () => _editPlace(place),
                                  icon: const Icon(Icons.edit_outlined),
                                ),
                                IconButton.outlined(
                                  tooltip: 'Sil',
                                  onPressed: _busy
                                      ? null
                                      : () => _deletePlace(place),
                                  icon: const Icon(Icons.delete_outline),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed: () => Navigator.of(context).pop(_changed),
                  icon: _busy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.done),
                  label: Text(_changed ? 'Kaydet ve Kapat' : 'Kapat'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ReportsDialog extends StatefulWidget {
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
  State<ReportsDialog> createState() => _ReportsDialogState();
}

class _ReportsDialogState extends State<ReportsDialog> {
  String _selectedCategory = 'Tum Kategoriler';

  List<Place> get _filteredPlaces {
    if (_selectedCategory == 'Tum Kategoriler') return widget.places;
    return widget.places
        .where((place) => place.category == _selectedCategory)
        .toList();
  }

  String _buildReportText({
    required List<Place> places,
    required double avgRating,
    required int openPlaces,
    required int photoPlaces,
    required List<Place> topPlaces,
  }) {
    final buffer = StringBuffer()
      ..writeln('Lezzet Duraklari Raporu')
      ..writeln('Kategori: $_selectedCategory')
      ..writeln('Mekan sayisi: ${places.length}')
      ..writeln(
        'Ortalama puan: ${avgRating == 0 ? '-' : avgRating.toStringAsFixed(1)}',
      )
      ..writeln('Acik mekan: $openPlaces')
      ..writeln('Fotografli mekan: $photoPlaces')
      ..writeln('Favori sayisi: ${widget.favoritesCount}')
      ..writeln('Yorum sayisi: ${widget.reviews.length}')
      ..writeln('')
      ..writeln('En yuksek puanli mekanlar:');

    if (topPlaces.isEmpty) {
      buffer.writeln('- Kayit yok');
    } else {
      for (final place in topPlaces.take(5)) {
        buffer.writeln(
          '- ${place.name} | ${place.category} | Puan: ${place.ratingText}',
        );
      }
    }

    buffer
      ..writeln('')
      ..writeln('Kategori dagilimi:');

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
    if (categoryRows.isEmpty) {
      buffer.writeln('- Kayit yok');
    } else {
      for (final entry in categoryRows) {
        buffer.writeln('- ${entry.key}: ${entry.value}');
      }
    }

    return buffer.toString();
  }

  Future<void> _showExportDialog(BuildContext context, String reportText) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rapor Ciktisi'),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(child: SelectableText(reportText)),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: reportText));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Rapor panoya kopyalandi.')),
                );
              }
            },
            child: const Text('Kopyala'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final allCategories = widget.places
        .map((place) => place.category)
        .toSet()
        .toList()
      ..sort();
    final categoryOptions = ['Tum Kategoriler', ...allCategories];
    final places = _filteredPlaces;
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
    final closedPlaces = places.length - openPlaces;
    final photoPlaces = places.where((place) => place.hasPhoto).length;
    final phonePlaces = places.where((place) => place.hasPhone).length;
    final openRatio = places.isEmpty ? 0.0 : openPlaces / places.length;
    final photoRatio = places.isEmpty ? 0.0 : photoPlaces / places.length;
    final reviewRatio = places.isEmpty ? 0.0 : widget.reviews.length / places.length;
    final strongestCategory = categoryRows.isEmpty
        ? '-'
        : '${categoryRows.first.key} (${categoryRows.first.value})';
    final heroInsight = places.isEmpty
        ? 'Secili kategoride henuz raporlanacak mekan bulunmuyor.'
        : avgRating >= 4.5
        ? 'Bu kategori kalite algisi acisindan cok guclu. One cikan mekanlari vitrinde tutmak mantikli.'
        : openRatio < .45
        ? 'Acik mekan orani dusuk. Saat verileri ve operasyon bilgileri gozden gecirilmeli.'
        : photoRatio < .35
        ? 'Fotograf kapsami zayif. Gorsel kaliteyi artirmak kesif deneyimini belirgin guclendirir.'
        : 'Kategori dengeli gorunuyor. Simdi odak, en iyi mekanlari daha net konumlandirmak olabilir.';
    final reportText = _buildReportText(
      places: places,
      avgRating: avgRating,
      openPlaces: openPlaces,
      photoPlaces: photoPlaces,
      topPlaces: topPlaces,
    );

    return Dialog(
      insetPadding: const EdgeInsets.all(18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1060),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _DialogHeader(
                icon: Icons.analytics_outlined,
                title: 'Raporlar',
                subtitle: 'Mekan performansi ve icerik dagilimi',
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      palette.accentStrong.withValues(alpha: .96),
                      palette.accent.withValues(alpha: .96),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: palette.accent.withValues(alpha: .24),
                      blurRadius: 30,
                      offset: const Offset(0, 18),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .14),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: Colors.white24),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.auto_graph_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Yonetici Ozeti',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SmallBadge(
                            icon: Icons.category,
                            text: _selectedCategory,
                            dark: true,
                          ),
                          SmallBadge(
                            icon: Icons.workspace_premium_outlined,
                            text: 'Guclu kategori: $strongestCategory',
                            dark: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        _selectedCategory == 'Tum Kategoriler'
                            ? 'Tum Mekanlar Icin Operasyon Raporu'
                            : '$_selectedCategory Kategorisi Icin Operasyon Raporu',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          height: 1.05,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        heroInsight,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: .84),
                          fontSize: 14,
                          height: 1.45,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          _HeroStat(
                            label: 'Ortalama Puan',
                            value: avgRating == 0
                                ? '-'
                                : avgRating.toStringAsFixed(1),
                            icon: Icons.star_rounded,
                          ),
                          _HeroStat(
                            label: 'Acik Oran',
                            value: '%${(openRatio * 100).round()}',
                            icon: Icons.schedule_rounded,
                          ),
                          _HeroStat(
                            label: 'Gorsel Kapsam',
                            value: '%${(photoRatio * 100).round()}',
                            icon: Icons.image_outlined,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: panelDecoration(context).copyWith(
                  color: palette.surface.withValues(alpha: .96),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 760;
                    final categoryField = DropdownButtonFormField<String>(
                      initialValue: _selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Rapor Kategorisi',
                        prefixIcon: Icon(Icons.category_outlined),
                        border: OutlineInputBorder(),
                      ),
                      items: categoryOptions
                          .map(
                            (category) => DropdownMenuItem<String>(
                              value: category,
                              child: Text(category),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _selectedCategory = value);
                      },
                    );
                    final actions = Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.end,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => setState(
                            () => _selectedCategory = 'Tum Kategoriler',
                          ),
                          icon: const Icon(Icons.restart_alt),
                          label: const Text('Sifirla'),
                        ),
                        FilledButton.icon(
                          onPressed: () => _showExportDialog(context, reportText),
                          icon: const Icon(Icons.print_outlined),
                          label: const Text('Cikti Al'),
                        ),
                      ],
                    );
                    if (compact) {
                      return Column(
                        children: [
                          categoryField,
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: actions,
                          ),
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: categoryField),
                        const SizedBox(width: 12),
                        actions,
                      ],
                    );
                  },
                ),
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
                  _ReportMetric('Acik', '$openPlaces', Icons.schedule),
                  _ReportMetric('Kapali', '$closedPlaces', Icons.bedtime),
                  _ReportMetric('Fotografli', '$photoPlaces', Icons.photo),
                  _ReportMetric('Telefonlu', '$phonePlaces', Icons.call),
                  _ReportMetric(
                    'Favori',
                    '${widget.favoritesCount}',
                    Icons.favorite,
                  ),
                  _ReportMetric(
                    'Yorum',
                    '${widget.reviews.length}',
                    Icons.comment,
                  ),
                  _ReportMetric(
                    'Yorum Yogunlugu',
                    reviewRatio == 0 ? '-' : reviewRatio.toStringAsFixed(1),
                    Icons.insights,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final narrow = constraints.maxWidth < 860;
                  final categoryPanel = _ReportPanel(
                    title: 'Kategori Dağılımı',
                    subtitle:
                        'Secili alan icinde en fazla temsil edilen turleri gosterir.',
                    action: categoryRows.isEmpty
                        ? null
                        : Text(
                            '${categoryRows.length} kategori',
                            style: TextStyle(
                              color: palette.muted,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                    child: Column(
                      children: [
                        if (categoryRows.isEmpty)
                          const _ReportEmptyState(
                            icon: Icons.layers_clear_outlined,
                            message: 'Secilen kategoride kayit yok.',
                          )
                        else
                          for (final entry in categoryRows.take(7))
                            _ReportBar(
                              label: entry.key,
                              value: entry.value,
                              maxValue: categoryRows.first.value,
                            ),
                      ],
                    ),
                  );
                  final topRatedPanel = _ReportPanel(
                    title: 'En Yüksek Puan',
                    subtitle:
                        'Puan bazli en guclu mekanlar, detay sayfasina gecisle birlikte.',
                    action: topPlaces.isEmpty
                        ? null
                        : Text(
                            '${topPlaces.take(5).length} onerilen',
                            style: TextStyle(
                              color: palette.muted,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                    child: Column(
                      children: [
                        if (topPlaces.isEmpty)
                          const _ReportEmptyState(
                            icon: Icons.star_border_rounded,
                            message: 'Secilen kategoride puanli mekan yok.',
                          )
                        else
                          for (final place in topPlaces.take(5))
                            _TopPlaceTile(place: place),
                      ],
                    ),
                  );
                  final notesPanel = _ReportPanel(
                    title: 'Odak Notlari',
                    subtitle:
                        'Sunumda kullanabilecegin hizli yorumlar ve operasyon sinyalleri.',
                    child: Column(
                      children: [
                        _InsightTile(
                          icon: Icons.schedule_send_outlined,
                          title: 'Aciklik Durumu',
                          body:
                              '$openPlaces acik, $closedPlaces kapali mekan gorunuyor. Saat verisi bu alanin operasyon kalitesini belirliyor.',
                        ),
                        const SizedBox(height: 10),
                        _InsightTile(
                          icon: Icons.collections_outlined,
                          title: 'Gorsel Kalite',
                          body:
                              '$photoPlaces mekan fotograflı. Gorsel kapsam su an %${(photoRatio * 100).round()} seviyesinde.',
                        ),
                        const SizedBox(height: 10),
                        _InsightTile(
                          icon: Icons.forum_outlined,
                          title: 'Kullanici Etkilesimi',
                          body:
                              '${widget.reviews.length} yorum ve ${widget.favoritesCount} favori, kullanici ilgisinin temel gostergesi olarak okunabilir.',
                        ),
                      ],
                    ),
                  );
                  if (narrow) {
                    return Column(
                      children: [
                        categoryPanel,
                        const SizedBox(height: 12),
                        topRatedPanel,
                        const SizedBox(height: 12),
                        notesPanel,
                      ],
                    );
                  }
                  return Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: categoryPanel),
                          const SizedBox(width: 12),
                          Expanded(child: topRatedPanel),
                        ],
                      ),
                      const SizedBox(height: 12),
                      notesPanel,
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),
              _ReportPanel(
                title: 'Hizli Ozet',
                subtitle:
                    'Bu alan sunum veya proje demosunda tek bakista durumu anlatir.',
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    SmallBadge(
                      icon: Icons.category_outlined,
                      text: 'Filtre: $_selectedCategory',
                    ),
                    SmallBadge(
                      icon: Icons.verified_outlined,
                      text: 'Acik oran %${(openRatio * 100).round()}',
                    ),
                    SmallBadge(
                      icon: Icons.photo_library_outlined,
                      text: 'Gorsel oran %${(photoRatio * 100).round()}',
                    ),
                    SmallBadge(
                      icon: Icons.stacked_bar_chart_outlined,
                      text: 'Lider kategori $strongestCategory',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Align(
                alignment: Alignment.centerRight,
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _showExportDialog(context, reportText),
                      icon: const Icon(Icons.copy_all_outlined),
                      label: const Text('Metni Ac'),
                    ),
                    FilledButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.done),
                      label: const Text('Tamam'),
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

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 156),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .72),
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 22,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopPlaceTile extends StatelessWidget {
  const _TopPlaceTile({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => openDetail(context, place),
      child: Ink(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: palette.surfaceSoft,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: palette.border),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: palette.accent.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.restaurant_menu, color: palette.accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    place.category,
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
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SmallBadge(icon: Icons.star, text: place.ratingText),
                const SizedBox(height: 6),
                Text(
                  place.openStatus,
                  style: TextStyle(
                    color: palette.muted,
                    fontWeight: FontWeight.w700,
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

class _InsightTile extends StatelessWidget {
  const _InsightTile({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surfaceSoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: palette.accent.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: palette.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: palette.text,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: TextStyle(
                    color: palette.muted,
                    height: 1.45,
                    fontWeight: FontWeight.w600,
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

class _ReportEmptyState extends StatelessWidget {
  const _ReportEmptyState({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surfaceSoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: palette.accent, size: 24),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: palette.muted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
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
        final columns = constraints.maxWidth >= 980
            ? 4
            : constraints.maxWidth >= 700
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surfaceSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDark ? .18 : .05),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: palette.accent.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(metric.icon, color: palette.accent),
          ),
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
  const _ReportPanel({
    required this.title,
    required this.child,
    this.subtitle,
    this.action,
  });

  final String title;
  final Widget child;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDark ? .16 : .04),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          color: palette.muted,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (action != null) ...[
                const SizedBox(width: 12),
                action!,
              ],
            ],
          ),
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
