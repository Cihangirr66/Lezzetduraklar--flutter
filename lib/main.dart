import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import 'user_location.dart';
import 'web_map_stub.dart' if (dart.library.html) 'web_map_web.dart';

part 'admin_tools.dart';

void main() {
  runApp(const LezzetDuraklariApp());
}

class LezzetDuraklariApp extends StatefulWidget {
  const LezzetDuraklariApp({super.key});

  @override
  State<LezzetDuraklariApp> createState() => _LezzetDuraklariAppState();
}

class _LezzetDuraklariAppState extends State<LezzetDuraklariApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _setThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lezzet Durakları',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: AppShell(themeMode: _themeMode, onThemeModeChanged: _setThemeMode),
    );
  }
}

class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.page,
    required this.surface,
    required this.surfaceSoft,
    required this.text,
    required this.muted,
    required this.border,
    required this.accent,
    required this.accentStrong,
    required this.teal,
    required this.success,
    required this.hero,
  });

  final Color page;
  final Color surface;
  final Color surfaceSoft;
  final Color text;
  final Color muted;
  final Color border;
  final Color accent;
  final Color accentStrong;
  final Color teal;
  final Color success;
  final Color hero;

  @override
  AppPalette copyWith({
    Color? page,
    Color? surface,
    Color? surfaceSoft,
    Color? text,
    Color? muted,
    Color? border,
    Color? accent,
    Color? accentStrong,
    Color? teal,
    Color? success,
    Color? hero,
  }) {
    return AppPalette(
      page: page ?? this.page,
      surface: surface ?? this.surface,
      surfaceSoft: surfaceSoft ?? this.surfaceSoft,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      border: border ?? this.border,
      accent: accent ?? this.accent,
      accentStrong: accentStrong ?? this.accentStrong,
      teal: teal ?? this.teal,
      success: success ?? this.success,
      hero: hero ?? this.hero,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      page: Color.lerp(page, other.page, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSoft: Color.lerp(surfaceSoft, other.surfaceSoft, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      border: Color.lerp(border, other.border, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentStrong: Color.lerp(accentStrong, other.accentStrong, t)!,
      teal: Color.lerp(teal, other.teal, t)!,
      success: Color.lerp(success, other.success, t)!,
      hero: Color.lerp(hero, other.hero, t)!,
    );
  }
}

class AppTheme {
  static const _lightPalette = AppPalette(
    page: Color(0xFFF0F2F5),
    surface: Color(0xFFFFFFFF),
    surfaceSoft: Color(0xFFF8F9FA),
    text: Color(0xFF1A1A2E),
    muted: Color(0xFF6B7280),
    border: Color(0xFFE2E4E8),
    accent: Color(0xFFE8720C),
    accentStrong: Color(0xFF1A1A2E),
    teal: Color(0xFF00BCD4),
    success: Color(0xFF16A34A),
    hero: Color(0xFFFFFFFF),
  );

  static const _darkPalette = AppPalette(
    page: Color(0xFF0F0F12),
    surface: Color(0xFF1A1A22),
    surfaceSoft: Color(0xFF1E1E28),
    text: Color(0xFFFFFFFF),
    muted: Color(0xFF8A8A9A),
    border: Color(0xFF2A2A38),
    accent: Color(0xFFE8720C),
    accentStrong: Color(0xFFCCCCD8),
    teal: Color(0xFF00BCD4),
    success: Color(0xFF22C55E),
    hero: Color(0xFF111116),
  );

  static ThemeData light() => _build(Brightness.light, _lightPalette);

  static ThemeData dark() => _build(Brightness.dark, _darkPalette);

  static ThemeData _build(Brightness brightness, AppPalette palette) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: brightness,
      primary: palette.accent,
      secondary: palette.teal,
      surface: palette.surface,
      onSurface: palette.text,
      onPrimary: palette.text,
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.page,
      extensions: [palette],
      dividerColor: palette.border,
      visualDensity: VisualDensity.standard,
      textTheme: Typography.material2021(platform: defaultTargetPlatform).black
          .apply(
            bodyColor: palette.text,
            displayColor: palette.text,
            fontFamily: 'Roboto',
          )
          .copyWith(
            displaySmall: TextStyle(
              color: palette.text,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
              height: 1.05,
            ),
            headlineSmall: TextStyle(
              color: palette.text,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
              height: 1.12,
            ),
            titleLarge: TextStyle(
              color: palette.text,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
              height: 1.16,
            ),
            titleMedium: TextStyle(
              color: palette.text,
              fontWeight: FontWeight.w800,
              letterSpacing: 0,
              height: 1.18,
            ),
            bodyMedium: TextStyle(
              color: palette.text,
              fontWeight: FontWeight.w500,
              letterSpacing: 0,
              height: 1.42,
            ),
          ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        toolbarHeight: 68,
        centerTitle: false,
        backgroundColor: isDark ? palette.hero : palette.surface,
        foregroundColor: palette.text,
        surfaceTintColor: Colors.transparent,
        shape: Border(bottom: BorderSide(color: palette.border)),
        titleTextStyle: TextStyle(
          color: palette.text,
          fontSize: 17,
          fontWeight: FontWeight.w900,
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        width: 330,
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: palette.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surfaceSoft,
        hintStyle: TextStyle(color: palette.muted),
        labelStyle: TextStyle(
          color: palette.muted,
          fontWeight: FontWeight.w700,
        ),
        prefixIconColor: palette.muted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.accent, width: 1.4),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? palette.hero : palette.surface,
        height: 72,
        surfaceTintColor: Colors.transparent,
        indicatorColor: palette.accent,
        labelTextStyle: WidgetStateProperty.all(
          TextStyle(
            color: palette.text,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.accent,
          foregroundColor: Colors.white,
          minimumSize: const Size(44, 46),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.text,
          minimumSize: const Size(44, 46),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          side: BorderSide(color: palette.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: palette.text,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        side: BorderSide(color: palette.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        backgroundColor: palette.surfaceSoft,
        selectedColor: palette.accent,
        labelStyle: TextStyle(color: palette.text, fontWeight: FontWeight.w800),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: palette.accent,
        textColor: palette.text,
        subtitleTextStyle: TextStyle(
          color: palette.muted,
          fontWeight: FontWeight.w600,
          height: 1.35,
        ),
      ),
    );
  }
}

extension PaletteX on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

class AppSession {
  static String? token;
  static UserAccount? user;
}

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const int _pageSize = 5;

  final ApiClient _api = ApiClient();
  late Future<List<Place>> _future;
  final Set<int> _favoriteIds = {};
  UserAccount? _user;
  String? _token;
  List<UserReview> _userReviews = [];
  String? _authError;
  bool _authBusy = false;
  int _tab = 0;
  int _placePage = 0;
  String _query = '';
  String _category = '';
  double _minRating = 0;
  PlaceSort _sort = PlaceSort.recommended;
  bool _onlyPhoto = false;
  bool _onlyPhone = false;
  bool _onlyOpen = false;

  @override
  void initState() {
    super.initState();
    _future = _api.fetchPlaces();
  }

  void _reload() {
    setState(() {
      _future = _api.fetchPlaces(forceRefresh: true);
      _placePage = 0;
    });
    _refreshAccountData();
  }

  Future<void> _toggleFavorite(Place place) async {
    if (_token != null) {
      final result = await _api.toggleFavorite(_token!, place.id);
      setState(() {
        if (result) {
          _favoriteIds.add(place.id);
        } else {
          _favoriteIds.remove(place.id);
        }
      });
      return;
    }
    setState(() {
      if (!_favoriteIds.add(place.id)) {
        _favoriteIds.remove(place.id);
      }
    });
  }

  void _selectTab(int index) {
    setState(() => _tab = index);
  }

  void _setQuery(String value) {
    setState(() {
      _query = value;
      _placePage = 0;
    });
  }

  void _setCategory(String value) {
    setState(() {
      _category = value;
      _placePage = 0;
    });
  }

  void _setFilters({
    double? minRating,
    PlaceSort? sort,
    bool? onlyPhoto,
    bool? onlyPhone,
    bool? onlyOpen,
  }) {
    setState(() {
      _minRating = minRating ?? _minRating;
      _sort = sort ?? _sort;
      _onlyPhoto = onlyPhoto ?? _onlyPhoto;
      _onlyPhone = onlyPhone ?? _onlyPhone;
      _onlyOpen = onlyOpen ?? _onlyOpen;
      _placePage = 0;
    });
  }

  void _clearFilters() {
    setState(() {
      _query = '';
      _category = '';
      _minRating = 0;
      _sort = PlaceSort.recommended;
      _onlyPhoto = false;
      _onlyPhone = false;
      _onlyOpen = false;
      _placePage = 0;
    });
  }

  void _openFilterSheet(BuildContext context, List<String> categories) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final palette = sheetContext.palette;
        return DraggableScrollableSheet(
          initialChildSize: .78,
          minChildSize: .44,
          maxChildSize: .94,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                border: Border(top: BorderSide(color: palette.border)),
              ),
              child: SingleChildScrollView(
                controller: scrollController,
                padding: EdgeInsets.fromLTRB(
                  18,
                  12,
                  18,
                  MediaQuery.viewInsetsOf(context).bottom + 24,
                ),
                child: Column(
                  children: [
                    Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: palette.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilterPanel(
                      categories: categories,
                      query: _query,
                      category: _category,
                      minRating: _minRating,
                      sort: _sort,
                      onlyPhoto: _onlyPhoto,
                      onlyPhone: _onlyPhone,
                      onlyOpen: _onlyOpen,
                      onQueryChanged: _setQuery,
                      onCategoryChanged: _setCategory,
                      onFiltersChanged: _setFilters,
                      onClearFilters: _clearFilters,
                      onApply: () => Navigator.of(sheetContext).pop(),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _login(String username, String password) async {
    setState(() {
      _authBusy = true;
      _authError = null;
    });
    try {
      final session = await _api.login(username, password);
      setState(() {
        _token = session.token;
        _user = session.user;
      });
      await _refreshAccountData();
    } catch (error) {
      setState(() => _authError = error.toString());
    } finally {
      if (mounted) setState(() => _authBusy = false);
    }
  }

  void _logout() {
    setState(() {
      _token = null;
      _user = null;
      _userReviews = [];
      _favoriteIds.clear();
      _authError = null;
    });
  }

  Future<void> _refreshAccountData() async {
    final token = _token;
    if (token == null) return;
    try {
      final results = await Future.wait([
        _api.fetchFavorites(token),
        _api.fetchUserReviews(token),
      ]);
      setState(() {
        _favoriteIds
          ..clear()
          ..addAll(results[0] as List<int>);
        _userReviews = results[1] as List<UserReview>;
      });
    } catch (_) {
      // The profile screen keeps the session visible even if a secondary call fails.
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return FutureBuilder<List<Place>>(
      future: _future,
      builder: (context, snapshot) {
        final places = snapshot.data ?? [];
        final categories =
            places
                .map((place) => place.category)
                .where((item) => item.isNotEmpty)
                .toSet()
                .toList()
              ..sort();
        AppSession.token = _token;
        AppSession.user = _user;
        final navigationItems = const [
          AppNavItem(Icons.explore_outlined, Icons.explore, 'Keşfet'),
          AppNavItem(Icons.signpost_outlined, Icons.signpost, 'Rotam'),
          AppNavItem(Icons.stars_outlined, Icons.stars, 'Lezzetler'),
          AppNavItem(Icons.favorite_border, Icons.favorite, 'Favoriler'),
          AppNavItem(Icons.person_outline, Icons.person, 'Profil'),
        ];
        final pages = [
          DiscoverPage(
            places: places,
            isLoading: snapshot.connectionState == ConnectionState.waiting,
            error: snapshot.hasError ? snapshot.error.toString() : null,
            query: _query,
            category: _category,
            minRating: _minRating,
            sort: _sort,
            onlyPhoto: _onlyPhoto,
            onlyPhone: _onlyPhone,
            onlyOpen: _onlyOpen,
            pageIndex: _placePage,
            pageSize: _pageSize,
            favoriteIds: _favoriteIds,
            onQueryChanged: _setQuery,
            onCategoryChanged: _setCategory,
            onFiltersChanged: _setFilters,
            onClearFilters: _clearFilters,
            onPageChanged: (page) => setState(() => _placePage = page),
            onReload: _reload,
            onFavorite: _toggleFavorite,
          ),
          RoutePage(
            places: places,
            isLoading: snapshot.connectionState == ConnectionState.waiting,
            error: snapshot.hasError ? snapshot.error.toString() : null,
            onReload: _reload,
          ),
          FamousFoodsPage(),
          FavoritesPage(
            places: places
                .where((place) => _favoriteIds.contains(place.id))
                .toList(),
            onFavorite: _toggleFavorite,
          ),
          ProfilePage(
            places: places,
            user: _user,
            authError: _authError,
            authBusy: _authBusy,
            favoritesCount: _favoriteIds.length,
            favoritePlaces: places
                .where((place) => _favoriteIds.contains(place.id))
                .toList(),
            reviews: _userReviews,
            onLogin: _login,
            onLogout: _logout,
            onPlacesChanged: _reload,
            onThemeModeChanged: widget.onThemeModeChanged,
            themeMode: widget.themeMode,
          ),
        ];

        final isWide = MediaQuery.sizeOf(context).width >= 980;
        final railExtended = MediaQuery.sizeOf(context).width >= 1180;

        final favoritesMode = _tab == 3;
        final famousMode = _tab == 2;
        final profileMode = _tab == 4;
        final brandedDarkMode = (famousMode || favoritesMode || profileMode) && context.isDark;

        return Scaffold(
          backgroundColor: brandedDarkMode
              ? FavoriteScreenColors.background(context)
              : palette.page,
          appBar: AppBar(
            backgroundColor: brandedDarkMode
                ? FavoriteScreenColors.header(context)
                : null,
            foregroundColor: brandedDarkMode ? FavoriteScreenColors.text(context) : null,
            surfaceTintColor: Colors.transparent,
            shape: brandedDarkMode
                ? Border(
                    bottom: BorderSide(color: FavoriteScreenColors.border(context)),
                  )
                : null,
            leadingWidth: isWide ? null : 68,
            leading: isWide
                ? null
                : Builder(
                    builder: (context) => Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: brandedDarkMode
                          ? FavoriteHeaderLogoButton(
                              onPressed: () =>
                                  Scaffold.of(context).openDrawer(),
                            )
                          : AppLogoButton(
                              onPressed: () =>
                                  Scaffold.of(context).openDrawer(),
                            ),
                    ),
                  ),
            titleSpacing: isWide ? 0 : 6,
            title: brandedDarkMode
                ? FavoriteHeaderBrand(
                    showLogo: isWide,
                    onTap: () => _selectTab(0),
                  )
                : AppBrand(
                    apiBaseUrl: ApiClient.baseUrl,
                    compact: true,
                    showLogo: isWide,
                    onTap: () => _selectTab(0),
                  ),
            actions: [
              if (brandedDarkMode)
                FavoriteHeaderActions(
                  onReload: _reload,
                  mode: widget.themeMode,
                  onChanged: widget.onThemeModeChanged,
                )
              else
                AppActionStrip(
                  showFilters: _tab == 0,
                  onFilters: () => _openFilterSheet(context, categories),
                  onReload: _reload,
                  mode: widget.themeMode,
                  onChanged: widget.onThemeModeChanged,
                ),
              const SizedBox(width: 6),
            ],
          ),
          drawer: isWide
              ? null
              : AppDrawer(
                  selectedIndex: _tab,
                  apiBaseUrl: ApiClient.baseUrl,
                  placesCount: places.length,
                  favoritesCount: _favoriteIds.length,
                  user: _user,
                  themeMode: widget.themeMode,
                  onThemeModeChanged: widget.onThemeModeChanged,
                  onSelectTab: (index) {
                    Navigator.of(context).pop();
                    _selectTab(index);
                  },
                  onReload: () {
                    Navigator.of(context).pop();
                    _reload();
                  },
                ),
          body: ColoredBox(
            color: brandedDarkMode
                ? FavoriteScreenColors.background(context)
                : palette.page,
            child: isWide
                ? Row(
                    children: [
                      AppSidebar(
                        extended: railExtended,
                        selectedIndex: _tab,
                        items: navigationItems,
                        placesCount: places.length,
                        favoritesCount: _favoriteIds.length,
                        user: _user,
                        onDestinationSelected: _selectTab,
                      ),
                      VerticalDivider(width: 1, color: palette.border),
                      Expanded(
                        child: IndexedStack(index: _tab, children: pages),
                      ),
                    ],
                  )
                : IndexedStack(index: _tab, children: pages),
          ),
          bottomNavigationBar: isWide
              ? null
              : DecoratedBox(
                  decoration: BoxDecoration(
                    border: brandedDarkMode
                        ? Border(
                            top: BorderSide(color: FavoriteScreenColors.border(context)),
                          )
                        : null,
                  ),
                  child: Theme(
                    data: brandedDarkMode
                        ? Theme.of(context).copyWith(
                            navigationBarTheme: NavigationBarThemeData(
                              backgroundColor: FavoriteScreenColors.header(context),
                              height: 72,
                              surfaceTintColor: Colors.transparent,
                              indicatorColor: FavoriteScreenColors.primary(context),
                              labelTextStyle: WidgetStateProperty.resolveWith(
                                (states) => TextStyle(
                                  color: states.contains(WidgetState.selected)
                                      ? FavoriteScreenColors.text(context)
                                      : FavoriteScreenColors.muted(context),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                              iconTheme: WidgetStateProperty.resolveWith(
                                (states) => IconThemeData(
                                  color: states.contains(WidgetState.selected)
                                      ? FavoriteScreenColors.text(context)
                                      : FavoriteScreenColors.muted(context),
                                ),
                              ),
                            ),
                          )
                        : Theme.of(context),
                    child: NavigationBar(
                      selectedIndex: _tab,
                      onDestinationSelected: _selectTab,
                      destinations: [
                        for (final item in navigationItems)
                          NavigationDestination(
                            icon: Icon(item.icon),
                            selectedIcon: Icon(item.selectedIcon),
                            label: item.label,
                          ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class AppBrand extends StatelessWidget {
  const AppBrand({
    super.key,
    required this.apiBaseUrl,
    this.compact = false,
    this.showLogo = true,
    this.onTap,
  });

  final String apiBaseUrl;
  final bool compact;
  final bool showLogo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final logoSize = compact ? 38.0 : 54.0;
    final brand = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLogo) ...[
          ThemeAwareLogo(size: logoSize),
          const SizedBox(width: 10),
        ],
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Lezzeti Keşfet, Rotanı Kur',
                maxLines: compact ? 1 : 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: palette.text,
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                ),
              ),
              if (!compact || MediaQuery.sizeOf(context).width > 390)
                Text(
                  'Lezzet Durakları Keşif Rehberi',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: palette.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
    if (onTap == null) return brand;
    return Tooltip(
      message: 'Ana sayfa',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: brand,
        ),
      ),
    );
  }
}

class FavoriteHeaderBrand extends StatelessWidget {
  const FavoriteHeaderBrand({super.key, required this.showLogo, this.onTap});

  final bool showLogo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final brand = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLogo) ...[
          const FavoriteHeaderLogoBadge(size: 38),
          const SizedBox(width: 10),
        ],
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Lezzeti Keşfet, Rotanı Kur',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: FavoriteScreenColors.text(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Lezzet Durakları Keşif Rehberi',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: FavoriteScreenColors.muted(context),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  height: 1.05,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    if (onTap == null) return brand;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: brand,
      ),
    );
  }
}

class FavoriteHeaderLogoButton extends StatelessWidget {
  const FavoriteHeaderLogoButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onPressed,
        child: const Center(child: FavoriteHeaderLogoBadge(size: 42)),
      ),
    );
  }
}

class FavoriteHeaderLogoBadge extends StatelessWidget {
  const FavoriteHeaderLogoBadge({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: FavoriteScreenColors.card(context),
        shape: BoxShape.circle,
        border: Border.all(color: FavoriteScreenColors.border(context)),
      ),
      child: Icon(
        Icons.explore,
        color: FavoriteScreenColors.primary(context),
        size: 22,
      ),
    );
  }
}

class FavoriteHeaderActions extends StatelessWidget {
  const FavoriteHeaderActions({
    super.key,
    required this.onReload,
    required this.mode,
    required this.onChanged,
  });

  final VoidCallback onReload;
  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDarkNow = switch (mode) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system => Theme.of(context).brightness == Brightness.dark,
    };
    final nextMode = isDarkNow ? ThemeMode.light : ThemeMode.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FavoriteHeaderIconButton(
          icon: Icons.refresh,
          tooltip: 'Yenile',
          onPressed: onReload,
        ),
        const SizedBox(width: 8),
        FavoriteHeaderIconButton(
          icon: isDarkNow ? Icons.light_mode : Icons.dark_mode,
          tooltip: 'Tema',
          onPressed: () => onChanged(nextMode),
        ),
      ],
    );
  }
}

class FavoriteHeaderIconButton extends StatelessWidget {
  const FavoriteHeaderIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: FavoriteScreenColors.card(context),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          splashColor: FavoriteScreenColors.secondary(context).withValues(alpha: .18),
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: FavoriteScreenColors.border(context)),
            ),
            child: Icon(icon, color: FavoriteScreenColors.primary(context), size: 21),
          ),
        ),
      ),
    );
  }
}

class ThemeAwareLogo extends StatelessWidget {
  const ThemeAwareLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = size <= 46 ? 16.0 : 18.0;
    final variant = context.isDark ? 'dark' : 'light';
    final themedAsset = 'assets/images/lezzet-duraklari-logo-$variant.png';
    final fallbackAsset = 'assets/images/lezzet-duraklari-logo.png';

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: palette.surfaceSoft,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: palette.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - 3),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _LogoFallback(size: size),
            Image.asset(
              themedAsset,
              fit: BoxFit.contain,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => Image.asset(
                fallbackAsset,
                fit: BoxFit.contain,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoFallback extends StatelessWidget {
  const _LogoFallback({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _LogoFallbackPainter(isDark: context.isDark),
    );
  }
}

class _LogoFallbackPainter extends CustomPainter {
  const _LogoFallbackPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    final center = Offset(size.width / 2, size.height / 2);
    final gold = isDark ? const Color(0xFFE8C35B) : const Color(0xFFC79B32);
    final orangeTop = isDark
        ? const Color(0xFFFFA12B)
        : const Color(0xFFFF8A00);
    final orangeBottom = isDark
        ? const Color(0xFFE85618)
        : const Color(0xFFE85D04);
    final red = isDark ? const Color(0xFFE84A32) : const Color(0xFFD43824);
    final background = isDark
        ? const Color(0xFF121826)
        : const Color(0xFFFFFBF1);

    canvas.drawRect(Offset.zero & size, Paint()..color = background);

    final outerRing = Paint()
      ..color = gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = side * .055;
    canvas.drawCircle(center, side * .43, outerRing);
    canvas.drawCircle(
      center,
      side * .33,
      Paint()
        ..color = gold.withValues(alpha: .32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = side * .025,
    );

    _paintArcText(
      canvas,
      center: center,
      radius: side * .365,
      value: 'LEZZET DURAKLARI',
      startAngle: -math.pi * .84,
      sweepAngle: math.pi * .68,
      fontSize: side * .075,
      color: isDark ? const Color(0xFFF4E8C4) : const Color(0xFF343837),
    );
    _paintArcText(
      canvas,
      center: center,
      radius: side * .365,
      value: 'LEZZET REHBERI',
      startAngle: math.pi * .16,
      sweepAngle: math.pi * .68,
      fontSize: side * .064,
      color: isDark ? const Color(0xFFF4E8C4) : const Color(0xFF343837),
      bottom: true,
    );

    final pin = Path()
      ..moveTo(center.dx, center.dy + side * .28)
      ..cubicTo(
        center.dx - side * .22,
        center.dy + side * .02,
        center.dx - side * .2,
        center.dy - side * .22,
        center.dx,
        center.dy - side * .22,
      )
      ..cubicTo(
        center.dx + side * .2,
        center.dy - side * .22,
        center.dx + side * .22,
        center.dy + side * .02,
        center.dx,
        center.dy + side * .28,
      )
      ..close();
    canvas.drawPath(
      pin,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [orangeTop, orangeBottom],
        ).createShader(Rect.fromCircle(center: center, radius: side * .34)),
    );
    canvas.drawCircle(
      center.translate(0, -side * .02),
      side * .115,
      Paint()..color = background,
    );

    final tail = Path()
      ..moveTo(center.dx - side * .012, center.dy + side * .21)
      ..quadraticBezierTo(
        center.dx + side * .12,
        center.dy + side * .06,
        center.dx + side * .065,
        center.dy - side * .11,
      )
      ..lineTo(center.dx + side * .11, center.dy - side * .11)
      ..quadraticBezierTo(
        center.dx + side * .145,
        center.dy + side * .07,
        center.dx + side * .018,
        center.dy + side * .265,
      )
      ..close();
    canvas.drawPath(tail, Paint()..color = Colors.white);

    final marker = Path()
      ..moveTo(center.dx - side * .018, center.dy + side * .145)
      ..lineTo(center.dx + side * .08, center.dy + side * .26)
      ..lineTo(center.dx - side * .018, center.dy + side * .335)
      ..lineTo(center.dx - side * .1, center.dy + side * .225)
      ..close();
    canvas.drawPath(marker, Paint()..color = red);

    final utensil = Paint()
      ..color = gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = side * .028
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      center.translate(-side * .08, -side * .06),
      center.translate(-side * .08, side * .13),
      utensil,
    );
    for (final x in [-.115, -.08, -.045]) {
      canvas.drawLine(
        center.translate(side * x, -side * .15),
        center.translate(side * x, -side * .055),
        utensil,
      );
    }
    canvas.drawLine(
      center.translate(side * .085, -side * .15),
      center.translate(side * .085, side * .13),
      utensil,
    );

    final star = _starPath(center.translate(0, -side * .225), side * .043);
    canvas.drawPath(star, Paint()..color = gold);
  }

  Path _starPath(Offset center, double radius) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final angle = -math.pi / 2 + i * math.pi / 5;
      final r = i.isEven ? radius : radius * .42;
      final point = center + Offset(math.cos(angle), math.sin(angle)) * r;
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }

  void _paintArcText(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required String value,
    required double startAngle,
    required double sweepAngle,
    required double fontSize,
    required Color color,
    bool bottom = false,
  }) {
    final chars = value.split('');
    if (chars.isEmpty) return;
    final step = chars.length == 1 ? 0 : sweepAngle / (chars.length - 1);
    for (var i = 0; i < chars.length; i++) {
      final char = chars[i];
      final angle = startAngle + step * i;
      final position =
          center + Offset(math.cos(angle), math.sin(angle)) * radius;
      final painter = TextPainter(
        text: TextSpan(
          text: char,
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      canvas.save();
      canvas.translate(position.dx, position.dy);
      canvas.rotate(angle + (bottom ? -math.pi / 2 : math.pi / 2));
      painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _LogoFallbackPainter oldDelegate) {
    return oldDelegate.isDark != isDark;
  }
}

class AppLogoButton extends StatelessWidget {
  const AppLogoButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Menü',
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onPressed,
        child: const Center(child: ThemeAwareLogo(size: 48)),
      ),
    );
  }
}

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.selectedIndex,
    required this.apiBaseUrl,
    required this.placesCount,
    required this.favoritesCount,
    required this.user,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.onSelectTab,
    required this.onReload,
  });

  final int selectedIndex;
  final String apiBaseUrl;
  final int placesCount;
  final int favoritesCount;
  final UserAccount? user;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 20),
          children: [
            AppBrand(apiBaseUrl: apiBaseUrl),
            const SizedBox(height: 18),
            ProfileSummary(
              user: user,
              placesCount: placesCount,
              favoritesCount: favoritesCount,
            ),
            const SizedBox(height: 14),
            DrawerNavTile(
              selected: selectedIndex == 0,
              icon: Icons.explore,
              title: 'Keşfet',
              subtitle: 'Mekanlar, filtreler ve sayfalama',
              onTap: () => onSelectTab(0),
            ),
            DrawerNavTile(
              selected: selectedIndex == 1,
              icon: Icons.signpost,
              title: 'Rotam',
              subtitle: 'Kahvaltı, tatlı ve kahve rotaları',
              onTap: () => onSelectTab(1),
            ),
            DrawerNavTile(
              selected: selectedIndex == 2,
              icon: Icons.stars,
              title: 'Meşhur Lezzetler',
              subtitle: 'Kahramanmaraş mutfağı',
              onTap: () => onSelectTab(2),
            ),
            DrawerNavTile(
              selected: selectedIndex == 3,
              icon: Icons.favorite,
              title: 'Favoriler',
              subtitle: '$favoritesCount kayıt',
              onTap: () => onSelectTab(3),
            ),
            DrawerNavTile(
              selected: selectedIndex == 4,
              icon: Icons.person,
              title: 'Profil',
              subtitle: 'Hesap ve görünüm ayarları',
              onTap: () => onSelectTab(4),
            ),
            const SizedBox(height: 10),
            Divider(color: palette.border),
            ListTile(
              leading: Icon(Icons.refresh),
              title: const Text('Verileri yenile'),
              subtitle: Text(
                ApiClient.baseUrl,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: onReload,
            ),
            const SizedBox(height: 10),
            Text(
              'Görünüm',
              style: TextStyle(
                color: palette.muted,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            ThemeModeSegmented(mode: themeMode, onChanged: onThemeModeChanged),
          ],
        ),
      ),
    );
  }
}

class AppNavItem {
  const AppNavItem(this.icon, this.selectedIcon, this.label);

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.extended,
    required this.selectedIndex,
    required this.items,
    required this.placesCount,
    required this.favoritesCount,
    required this.user,
    required this.onDestinationSelected,
  });

  final bool extended;
  final int selectedIndex;
  final List<AppNavItem> items;
  final int placesCount;
  final int favoritesCount;
  final UserAccount? user;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final width = extended ? 292.0 : 96.0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: width,
      color: palette.hero,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SidebarBrand(extended: extended),
              const SizedBox(height: 22),
              if (extended)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .07),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .12),
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: palette.accent,
                        child: Text(
                          (user?.username ?? 'M').substring(0, 1).toUpperCase(),
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.username ?? 'Misafir',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              '$placesCount mekan · $favoritesCount favori',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Color(0xFFCBD5E1),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 22),
              for (var i = 0; i < items.length; i++) ...[
                _SidebarDestination(
                  item: items[i],
                  selected: selectedIndex == i,
                  extended: extended,
                  onTap: () => onDestinationSelected(i),
                ),
                const SizedBox(height: 8),
              ],
              const Spacer(),
              if (extended)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: palette.accent.withValues(alpha: .18),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: palette.accent.withValues(alpha: .35),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.bolt, color: Colors.white),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Canlı keşif paneli aktif',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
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

class _SidebarBrand extends StatelessWidget {
  const _SidebarBrand({required this.extended});

  final bool extended;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      mainAxisAlignment: extended
          ? MainAxisAlignment.start
          : MainAxisAlignment.center,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: palette.accent,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: palette.accent.withValues(alpha: .34),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Icon(Icons.restaurant_menu, color: Colors.white),
        ),
        if (extended) ...[
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lezzet',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
                Text(
                  'Durakları',
                  style: TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _SidebarDestination extends StatelessWidget {
  const _SidebarDestination({
    required this.item,
    required this.selected,
    required this.extended,
    required this.onTap,
  });

  final AppNavItem item;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Tooltip(
      message: item.label,
      waitDuration: const Duration(milliseconds: 500),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(
            horizontal: extended ? 14 : 0,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            color: selected
                ? Colors.white.withValues(alpha: .14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? Colors.white.withValues(alpha: .18)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisAlignment: extended
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              Icon(
                selected ? item.selectedIcon : item.icon,
                color: selected
                    ? palette.accentStrong
                    : const Color(0xFFCBD5E1),
              ),
              if (extended) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    style: TextStyle(
                      color: selected ? Colors.white : const Color(0xFFCBD5E1),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (selected)
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: palette.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class DrawerNavTile extends StatelessWidget {
  const DrawerNavTile({
    super.key,
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: selected
            ? palette.accent.withValues(alpha: context.isDark ? .16 : .10)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: selected
              ? palette.accent.withValues(alpha: .45)
              : palette.border,
        ),
      ),
      child: ListTile(
        leading: Icon(icon, color: selected ? palette.accent : palette.muted),
        title: Text(
          title,
          style: TextStyle(color: palette.text, fontWeight: FontWeight.w900),
        ),
        subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        onTap: onTap,
      ),
    );
  }
}

class AppActionStrip extends StatelessWidget {
  const AppActionStrip({
    super.key,
    required this.showFilters,
    required this.onFilters,
    required this.onReload,
    required this.mode,
    required this.onChanged,
  });

  final bool showFilters;
  final VoidCallback onFilters;
  final VoidCallback onReload;
  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final next = context.isDark ? ThemeMode.light : ThemeMode.dark;
    final light = !context.isDark;
    return Container(
      height: light ? 42 : 46,
      padding: EdgeInsets.all(light ? 2 : 3),
      decoration: BoxDecoration(
        color: palette.surfaceSoft,
        borderRadius: BorderRadius.circular(light ? 14 : 15),
        border: Border.all(
          color: light ? const Color(0xFFFFD4A8) : palette.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showFilters) ...[
            _AppActionButton(
              tooltip: 'Filtreler',
              icon: Icons.tune,
              selected: true,
              onPressed: onFilters,
            ),
            const SizedBox(width: 3),
          ],
          _AppActionButton(
            tooltip: 'Yenile',
            icon: Icons.refresh,
            onPressed: onReload,
          ),
          const SizedBox(width: 3),
          _AppActionButton(
            tooltip: context.isDark ? 'Light mod' : 'Dark mod',
            icon: context.isDark ? Icons.light_mode : Icons.dark_mode,
            selected: true,
            onPressed: () => onChanged(next),
          ),
        ],
      ),
    );
  }
}

class _AppActionButton extends StatelessWidget {
  const _AppActionButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.selected = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final light = !context.isDark;
    final fill = selected
        ? palette.accent.withValues(alpha: context.isDark ? .2 : .10)
        : Colors.transparent;
    final foreground = selected ? palette.accent : palette.text;
    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 450),
      child: Material(
        color: fill,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          hoverColor: palette.accent.withValues(alpha: .08),
          splashColor: palette.accent.withValues(alpha: .12),
          highlightColor: palette.accent.withValues(alpha: .08),
          child: SizedBox.square(
            dimension: light ? 36 : 40,
            child: Icon(icon, size: light ? 18 : 22, color: foreground),
          ),
        ),
      ),
    );
  }
}

class ThemeModeSegmented extends StatelessWidget {
  const ThemeModeSegmented({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<ThemeMode>(
      segments: const [
        ButtonSegment(
          value: ThemeMode.light,
          icon: Icon(Icons.light_mode),
          label: Text('Light'),
        ),
        ButtonSegment(
          value: ThemeMode.dark,
          icon: Icon(Icons.dark_mode),
          label: Text('Dark'),
        ),
        ButtonSegment(
          value: ThemeMode.system,
          icon: Icon(Icons.settings_suggest),
          label: Text('Sistem'),
        ),
      ],
      selected: {mode},
      onSelectionChanged: (selected) => onChanged(selected.first),
      showSelectedIcon: false,
    );
  }
}

class ProfileSummary extends StatelessWidget {
  const ProfileSummary({
    super.key,
    required this.user,
    required this.placesCount,
    required this.favoritesCount,
  });

  final UserAccount? user;
  final int placesCount;
  final int favoritesCount;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: panelDecoration(context),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: palette.accent.withValues(alpha: .16),
            child: Icon(Icons.person, color: palette.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user == null
                      ? 'Misafir kullanıcı'
                      : 'Merhabalar, ${user!.username}',
                  style: TextStyle(
                    color: palette.text,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$placesCount mekan • $favoritesCount favori',
                  style: TextStyle(color: palette.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

typedef FilterChanged =
    void Function({
      double? minRating,
      PlaceSort? sort,
      bool? onlyPhoto,
      bool? onlyPhone,
      bool? onlyOpen,
    });

enum PlaceSort {
  recommended('Önerilen (Konum + Puan)'),
  rating('En yüksek puan'),
  newest('En yeni eklenenler'),
  name('İsme göre (A-Z)'),
  nearby('Yakınlığa göre');

  const PlaceSort(this.label);
  final String label;
}

class DiscoverLightColors {
  static const bgPrimary = Color(0xFFF0F2F5);
  static const bgCard = Color(0xFFFFFFFF);
  static const bgTag = Color(0xFFF8F9FA);
  static const accentOrange = Color(0xFFE8720C);
  static const accentLight = Color(0xFF00BCD4);
  static const textPrimary = Color(0xFF1A1A2E);
  static const textMuted = Color(0xFF6B7280);
  static const borderColor = Color(0xFFE2E4E8);
  static const tagBorder = Color(0xFFE2E4E8);
  static const openGreen = Color(0xFF16A34A);
  static const badgeGreenBg = Color(0xFFDCFCE7);
}

int sortPlaces(Place a, Place b, PlaceSort sort) {
  switch (sort) {
    case PlaceSort.rating:
      return b.rating.compareTo(a.rating);
    case PlaceSort.newest:
      return b.createdAt.compareTo(a.createdAt);
    case PlaceSort.name:
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    case PlaceSort.nearby:
      return a.distanceFromCenter.compareTo(b.distanceFromCenter);
    case PlaceSort.recommended:
      final near = a.distanceFromCenter.compareTo(b.distanceFromCenter);
      if (near != 0 &&
          (a.distanceFromCenter - b.distanceFromCenter).abs() > .35) {
        return near;
      }
      return b.rating.compareTo(a.rating);
  }
}

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({
    super.key,
    required this.places,
    required this.isLoading,
    required this.error,
    required this.query,
    required this.category,
    required this.minRating,
    required this.sort,
    required this.onlyPhoto,
    required this.onlyPhone,
    required this.onlyOpen,
    required this.pageIndex,
    required this.pageSize,
    required this.favoriteIds,
    required this.onQueryChanged,
    required this.onCategoryChanged,
    required this.onFiltersChanged,
    required this.onClearFilters,
    required this.onPageChanged,
    required this.onReload,
    required this.onFavorite,
  });

  final List<Place> places;
  final bool isLoading;
  final String? error;
  final String query;
  final String category;
  final double minRating;
  final PlaceSort sort;
  final bool onlyPhoto;
  final bool onlyPhone;
  final bool onlyOpen;
  final int pageIndex;
  final int pageSize;
  final Set<int> favoriteIds;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onCategoryChanged;
  final FilterChanged onFiltersChanged;
  final VoidCallback onClearFilters;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onReload;
  final ValueChanged<Place> onFavorite;

  @override
  Widget build(BuildContext context) {
    final filteredPlaces = places.where((place) {
      final q = query.trim().toLowerCase();
      final queryMatch =
          q.isEmpty ||
          place.name.toLowerCase().contains(q) ||
          place.address.toLowerCase().contains(q) ||
          place.category.toLowerCase().contains(q);
      final categoryMatch = category.isEmpty || place.category == category;
      final ratingMatch = minRating == 0 || place.rating >= minRating;
      final photoMatch = !onlyPhoto || place.hasPhoto;
      final phoneMatch = !onlyPhone || place.hasPhone;
      final openMatch = !onlyOpen || place.isOpen;
      return queryMatch &&
          categoryMatch &&
          ratingMatch &&
          photoMatch &&
          phoneMatch &&
          openMatch;
    }).toList()..sort((a, b) => sortPlaces(a, b, sort));
    final totalPages = filteredPlaces.isEmpty
        ? 1
        : ((filteredPlaces.length - 1) ~/ pageSize) + 1;
    final safePage = pageIndex.clamp(0, totalPages - 1);
    final start = safePage * pageSize;
    final end = (start + pageSize).clamp(0, filteredPlaces.length);
    final pagePlaces = filteredPlaces.isEmpty
        ? <Place>[]
        : filteredPlaces.sublist(start, end);
    final horizontalPadding = math.max(
      18.0,
      (MediaQuery.sizeOf(context).width - 1240) / 2,
    );
    final gridMode = MediaQuery.sizeOf(context).width >= 920;

    if (safePage != pageIndex) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => onPageChanged(safePage),
      );
    }

    return SafeArea(
      top: false,
      child: ColoredBox(
        color: context.isDark
            ? context.palette.page
            : DiscoverLightColors.bgPrimary,
        child: RefreshIndicator(
          color: DiscoverLightColors.accentOrange,
          onRefresh: () async => onReload(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    18,
                    horizontalPadding,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (places.isEmpty && !isLoading && error != null) ...[
                        ApiErrorPanel(error: error!, onReload: onReload),
                        const SizedBox(height: 16),
                      ],
                      if (pagePlaces.isNotEmpty) ...[
                        DelayedFadeSlide(
                          delay: const Duration(milliseconds: 100),
                          child: MapPanel(places: pagePlaces),
                        ),
                        const SizedBox(height: 16),
                      ],
                      DelayedFadeSlide(
                        delay: const Duration(milliseconds: 200),
                        child: SectionTitle(
                          title: 'Yakınındaki Lezzetler',
                          trailing: isLoading
                              ? 'Yükleniyor'
                              : '${filteredPlaces.length} mekan',
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (filteredPlaces.isNotEmpty)
                        Text(
                          '${safePage + 1}. sayfa · ${start + 1}-$end arası gösteriliyor',
                          style: TextStyle(
                            color: context.palette.muted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              if (isLoading && places.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (pagePlaces.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.storefront_outlined,
                    title: 'Mekan bulunamadı',
                    message:
                        'Filtreyi değiştir veya Django API bağlantısını kontrol et.',
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    0,
                    horizontalPadding,
                    10,
                  ),
                  sliver: gridMode
                      ? SliverGrid.builder(
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 390,
                                mainAxisExtent: 388,
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 14,
                              ),
                          itemCount: pagePlaces.length,
                          itemBuilder: (context, index) {
                            final place = pagePlaces[index];
                            return PlaceCard(
                              animationDelay: Duration(
                                milliseconds: 260 + index * 120,
                              ),
                              place: place,
                              isFavorite: favoriteIds.contains(place.id),
                              onFavorite: () => onFavorite(place),
                            );
                          },
                        )
                      : SliverList.separated(
                          itemCount: pagePlaces.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final place = pagePlaces[index];
                            return PlaceCard(
                              animationDelay: Duration(
                                milliseconds: 260 + index * 120,
                              ),
                              place: place,
                              isFavorite: favoriteIds.contains(place.id),
                              onFavorite: () => onFavorite(place),
                            );
                          },
                        ),
                ),
              if (filteredPlaces.length > pageSize)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      2,
                      horizontalPadding,
                      22,
                    ),
                    child: PaginationBar(
                      currentPage: safePage,
                      totalPages: totalPages,
                      onPageChanged: onPageChanged,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class MapPanel extends StatelessWidget {
  const MapPanel({super.key, required this.places});

  final List<Place> places;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final light = !context.isDark;
    final center = places.isEmpty ? null : places.first;
    final query = center == null
        ? 'Kahramanmaras'
        : '${center.latitude},${center.longitude}';
    final url = 'https://maps.google.com/maps?q=$query&z=14&output=embed';
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: light
          ? BoxDecoration(
              color: DiscoverLightColors.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: DiscoverLightColors.borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            )
          : panelDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Keşfet Haritası',
                  style: TextStyle(
                    color: light
                        ? DiscoverLightColors.textPrimary
                        : palette.text,
                    fontSize: light ? 16 : null,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              DiscoverLightPill(
                icon: Icons.location_on_outlined,
                text: '${places.length} durak',
              ),
            ],
          ),
          const SizedBox(height: 12),
          buildEmbeddedMap(
            url: url,
            borderRadius: BorderRadius.circular(12),
            height: light ? 220 : 280,
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final entry in places.take(5).toList().asMap().entries)
                  Padding(
                    padding: const EdgeInsets.only(right: 8, bottom: 2),
                    child: DelayedFadeSlide(
                      delay: Duration(milliseconds: entry.key * 80),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        splashColor: DiscoverLightColors.accentOrange
                            .withValues(alpha: .2),
                        onTap: () => openDetail(context, entry.value),
                        child: DiscoverLightPill(
                          icon: Icons.storefront_outlined,
                          text: entry.value.name,
                        ),
                      ),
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

class DiscoverLightPill extends StatelessWidget {
  const DiscoverLightPill({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final light = !context.isDark;
    if (!light) return SmallBadge(icon: icon, text: text);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: DiscoverLightColors.bgTag,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: DiscoverLightColors.tagBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: DiscoverLightColors.accentOrange),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              color: DiscoverLightColors.accentOrange,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class HeroMetrics extends StatelessWidget {
  const HeroMetrics({
    super.key,
    required this.places,
    required this.favoritesCount,
  });

  final List<Place> places;
  final int favoritesCount;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final topPlace = places.isEmpty ? null : places.first;
    final categories = places.map((p) => p.category).toSet().length;
    final openPlaces = places.where((p) => p.isOpen).length;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 820;

        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            color: palette.hero,
            border: Border.all(color: Colors.white.withValues(alpha: .10)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: context.isDark ? .30 : .12,
                ),
                blurRadius: 28,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: topPlace == null || topPlace.imageUrl.isEmpty
                    ? DecoratedBox(
                        decoration: BoxDecoration(color: palette.hero),
                      )
                    : PlaceImage(
                        url: topPlace.imageUrl,
                        borderRadius: BorderRadius.zero,
                      ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        palette.hero.withValues(alpha: .96),
                        palette.hero.withValues(alpha: .78),
                        palette.accent.withValues(alpha: .38),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(wide ? 24 : 18),
                child: wide
                    ? Row(
                        children: [
                          Expanded(
                            flex: 7,
                            child: _HeroEditorial(
                              topPlace: topPlace,
                              placesCount: places.length,
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            flex: 5,
                            child: _HeroBentoStats(
                              placesCount: places.length,
                              favoritesCount: favoritesCount,
                              categoriesCount: categories,
                              openCount: openPlaces,
                              place: topPlace,
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _HeroEditorial(
                            topPlace: topPlace,
                            placesCount: places.length,
                          ),
                          const SizedBox(height: 16),
                          _HeroBentoStats(
                            placesCount: places.length,
                            favoritesCount: favoritesCount,
                            categoriesCount: categories,
                            openCount: openPlaces,
                            place: topPlace,
                          ),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeroEditorial extends StatelessWidget {
  const _HeroEditorial({required this.topPlace, required this.placesCount});

  final Place? topPlace;
  final int placesCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: const [
            SmallBadge(
              icon: Icons.location_on,
              text: 'Kahramanmaraş',
              dark: true,
            ),
            SmallBadge(
              icon: Icons.verified_outlined,
              text: 'Canlı API',
              dark: true,
            ),
          ],
        ),
        const SizedBox(height: 22),
        Text(
          'Şehrin lezzet haritası tek panelde.',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            height: 1.02,
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Text(
            topPlace == null
                ? '$placesCount mekanlık keşif verisi hazırlanıyor.'
                : '${topPlace!.name} öne çıkan durak; filtrele, favorile ve rotanı kur.',
            style: TextStyle(
              color: Color(0xFFE5E7EB),
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.42,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroBentoStats extends StatelessWidget {
  const _HeroBentoStats({
    required this.placesCount,
    required this.favoritesCount,
    required this.categoriesCount,
    required this.openCount,
    required this.place,
  });

  final int placesCount;
  final int favoritesCount;
  final int categoriesCount;
  final int openCount;
  final Place? place;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth >= 390;
        final cards = [
          MetricBox(label: 'Mekan', value: '$placesCount'),
          MetricBox(label: 'Favori', value: '$favoritesCount'),
          MetricBox(label: 'Kategori', value: '$categoriesCount'),
          MetricBox(label: 'Açık', value: '$openCount'),
        ];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .10),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: .14)),
          ),
          child: Column(
            children: [
              if (place != null) ...[
                HeroFeatureImage(place: place),
                const SizedBox(height: 10),
              ],
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final card in cards)
                    SizedBox(
                      width: twoColumns
                          ? (constraints.maxWidth - 34) / 2
                          : constraints.maxWidth,
                      child: card,
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class HeroFeatureImage extends StatelessWidget {
  const HeroFeatureImage({super.key, required this.place});

  final Place? place;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (place == null || place!.imageUrl.isEmpty)
              Container(
                color: Colors.white.withValues(alpha: .08),
                child: Icon(
                  Icons.restaurant_menu,
                  color: Colors.white.withValues(alpha: .88),
                  size: 56,
                ),
              )
            else
              PlaceImage(url: place!.imageUrl, borderRadius: BorderRadius.zero),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: .62),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      place?.name ?? 'Keşif hazırlanıyor',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  if (place != null)
                    SmallBadge(
                      icon: Icons.star,
                      text: place!.ratingText,
                      dark: true,
                    ),
                ],
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: palette.accent.withValues(alpha: .92),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.arrow_outward,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MetricBox extends StatelessWidget {
  const MetricBox({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: .14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Color(0xFFCBD5E1),
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class FilterPanel extends StatelessWidget {
  const FilterPanel({
    super.key,
    required this.categories,
    required this.query,
    required this.category,
    required this.minRating,
    required this.sort,
    required this.onlyPhoto,
    required this.onlyPhone,
    required this.onlyOpen,
    required this.onQueryChanged,
    required this.onCategoryChanged,
    required this.onFiltersChanged,
    required this.onClearFilters,
    this.onApply,
  });

  final List<String> categories;
  final String query;
  final String category;
  final double minRating;
  final PlaceSort sort;
  final bool onlyPhoto;
  final bool onlyPhone;
  final bool onlyOpen;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onCategoryChanged;
  final FilterChanged onFiltersChanged;
  final VoidCallback onClearFilters;
  final VoidCallback? onApply;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 720;
        final title = Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: palette.surfaceSoft,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.tune, color: palette.accent, size: 18),
              const SizedBox(width: 8),
              Text(
                'Hızlı Keşif',
                style: TextStyle(
                  color: palette.text,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        );
        final search = TextField(
          onChanged: onQueryChanged,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Arama: Mekan, adres...',
            prefixIcon: Icon(Icons.search),
          ),
        );

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: panelDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (narrow) ...[
                title,
                const SizedBox(height: 12),
                search,
              ] else
                Row(
                  children: [
                    title,
                    const SizedBox(width: 12),
                    Expanded(child: search),
                  ],
                ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilterDropdown<String>(
                    label: 'Kategori',
                    value: category,
                    items: {
                      '': 'Tüm Kategoriler',
                      for (final item in categories) item: item,
                    },
                    onChanged: onCategoryChanged,
                  ),
                  FilterDropdown<double>(
                    label: 'Min. Puan',
                    value: minRating,
                    items: {
                      0.0: 'Tüm Puanlar',
                      4.5: '4.5 ve üzeri',
                      4.0: '4.0 ve üzeri',
                      3.0: '3.0 ve üzeri',
                    },
                    onChanged: (value) => onFiltersChanged(minRating: value),
                  ),
                  FilterDropdown<PlaceSort>(
                    label: 'Sıralama',
                    value: sort,
                    items: {
                      for (final item in PlaceSort.values) item: item.label,
                    },
                    onChanged: (value) => onFiltersChanged(sort: value),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    selected: onlyPhoto,
                    avatar: Icon(Icons.photo_camera_outlined, size: 18),
                    label: const Text('Fotoğraflı'),
                    onSelected: (value) => onFiltersChanged(onlyPhoto: value),
                  ),
                  FilterChip(
                    selected: onlyPhone,
                    avatar: Icon(Icons.phone_outlined, size: 18),
                    label: const Text('Telefonu olan'),
                    onSelected: (value) => onFiltersChanged(onlyPhone: value),
                  ),
                  FilterChip(
                    selected: onlyOpen,
                    avatar: Icon(Icons.schedule, size: 18),
                    label: const Text('Şu an açık'),
                    onSelected: (value) => onFiltersChanged(onlyOpen: value),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onApply,
                      icon: Icon(Icons.filter_alt),
                      label: const Text('Filtrele'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onClearFilters,
                      icon: Icon(Icons.cancel_outlined),
                      label: const Text('Temizle'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class FilterDropdown<T> extends StatelessWidget {
  const FilterDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T value;
  final Map<T, String> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final width = math.min(280.0, MediaQuery.sizeOf(context).width - 36);
    final palette = context.palette;
    return SizedBox(
      width: width < 180 ? double.infinity : width,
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
          const SizedBox(height: 6),
          DropdownButtonFormField<T>(
            initialValue: value,
            isExpanded: true,
            items: [
              for (final entry in items.entries)
                DropdownMenuItem(value: entry.key, child: Text(entry.value)),
            ],
            onChanged: (next) {
              if (next != null) onChanged(next);
            },
          ),
        ],
      ),
    );
  }
}

class CategoryRail extends StatelessWidget {
  const CategoryRail({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final List<String> categories;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final items = ['', ...categories];
    final palette = context.palette;
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          final active = item == selected;
          return ChoiceChip(
            selected: active,
            showCheckmark: false,
            label: Text(item.isEmpty ? 'Tüm Kategoriler' : item),
            onSelected: (_) => onSelected(item),
            labelStyle: TextStyle(
              color: active ? Colors.white : palette.text,
              fontWeight: FontWeight.w800,
            ),
          );
        },
      ),
    );
  }
}

class PaginationBar extends StatelessWidget {
  const PaginationBar({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
  });

  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final light = !context.isDark;
    final pages = _visiblePages();
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: light
          ? const BoxDecoration(color: Colors.transparent)
          : panelDecoration(context),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            tooltip: 'Önceki sayfa',
            onPressed: currentPage == 0
                ? null
                : () => onPageChanged(currentPage - 1),
            icon: Icon(Icons.chevron_left),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final page in pages)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => onPageChanged(page),
                        child: Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: page == currentPage
                                ? DiscoverLightColors.accentOrange
                                : light
                                ? DiscoverLightColors.bgTag
                                : palette.surfaceSoft,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: page == currentPage
                                  ? DiscoverLightColors.accentOrange
                                  : light
                                  ? DiscoverLightColors.tagBorder
                                  : palette.border,
                            ),
                          ),
                          child: Text(
                            '${page + 1}',
                            style: TextStyle(
                              color: page == currentPage
                                  ? Colors.white
                                  : light
                                  ? DiscoverLightColors.accentOrange
                                  : palette.text,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Sonraki sayfa',
            onPressed: currentPage >= totalPages - 1
                ? null
                : () => onPageChanged(currentPage + 1),
            icon: Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  List<int> _visiblePages() {
    final start = (currentPage - 2).clamp(
      0,
      (totalPages - 1).clamp(0, totalPages),
    );
    final end = (start + 5).clamp(0, totalPages);
    final adjustedStart = (end - 5).clamp(0, totalPages);
    return [for (var i = adjustedStart; i < end; i++) i];
  }
}

class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.place,
    required this.isFavorite,
    required this.onFavorite,
    this.animationDelay = Duration.zero,
  });

  final Place place;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final Duration animationDelay;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    if (!context.isDark) {
      return DelayedFadeSlide(
        delay: animationDelay,
        child: LightDiscoverVenueCard(
          place: place,
          isFavorite: isFavorite,
          onFavorite: onFavorite,
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 560;
        final image = PlaceImage(
          url: place.imageUrl,
          width: compact ? double.infinity : 124,
          height: compact ? 190 : 136,
          borderRadius: BorderRadius.circular(14),
        );
        final details = Column(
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
                      fontWeight: FontWeight.w900,
                      color: palette.text,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton.filledTonal(
                  onPressed: onFavorite,
                  tooltip: 'Favori',
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? palette.accent : palette.muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              place.address,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: palette.muted, height: 1.35),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SmallBadge(icon: Icons.category, text: place.category),
                SmallBadge(icon: Icons.star, text: place.ratingText),
                SmallBadge(icon: Icons.schedule, text: place.openStatus),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => openDetail(context, place),
                    icon: Icon(Icons.arrow_forward),
                    label: const Text('Detayı Gör'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onFavorite,
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                    ),
                    label: Text(isFavorite ? 'Favoride' : 'Favori'),
                  ),
                ),
              ],
            ),
          ],
        );

        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => openDetail(context, place),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: compact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [image, const SizedBox(height: 12), details],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        image,
                        const SizedBox(width: 14),
                        Expanded(child: details),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}

class LightDiscoverVenueCard extends StatefulWidget {
  const LightDiscoverVenueCard({
    super.key,
    required this.place,
    required this.isFavorite,
    required this.onFavorite,
  });

  final Place place;
  final bool isFavorite;
  final VoidCallback onFavorite;

  @override
  State<LightDiscoverVenueCard> createState() => _LightDiscoverVenueCardState();
}

class _LightDiscoverVenueCardState extends State<LightDiscoverVenueCard> {
  bool _pressed = false;
  int _favoritePulse = 0;

  void _toggleFavorite() {
    setState(() => _favoritePulse++);
    widget.onFavorite();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? .98 : 1,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: Container(
          decoration: BoxDecoration(
            color: DiscoverLightColors.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: DiscoverLightColors.borderColor),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .05),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => openDetail(context, widget.place),
              splashColor: DiscoverLightColors.accentOrange.withValues(
                alpha: .12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      PlaceImage(
                        url: widget.place.imageUrl,
                        height: 160,
                        width: double.infinity,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: TweenAnimationBuilder<double>(
                          key: ValueKey(_favoritePulse),
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: const Duration(milliseconds: 260),
                          builder: (context, value, child) {
                            final pulse = math.sin(value * math.pi);
                            return Transform.scale(
                              scale: 1 + pulse * .25,
                              child: child,
                            );
                          },
                          child: Material(
                            color: widget.isFavorite
                                ? DiscoverLightColors.accentOrange.withValues(
                                    alpha: .15,
                                  )
                                : DiscoverLightColors.bgTag,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: _toggleFavorite,
                              child: SizedBox(
                                width: 36,
                                height: 36,
                                child: Icon(
                                  widget.isFavorite
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  size: 18,
                                  color: DiscoverLightColors.accentOrange,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.place.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: DiscoverLightColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 12,
                              color: DiscoverLightColors.textMuted,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                widget.place.address,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: DiscoverLightColors.textMuted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            DiscoverTagChip(
                              icon: Icons.storefront_outlined,
                              label: widget.place.category,
                            ),
                            DiscoverTagChip(
                              icon: Icons.star,
                              label: widget.place.ratingText,
                            ),
                            DiscoverTagChip(
                              icon: Icons.schedule,
                              label: widget.place.openStatus,
                              isOpen: widget.place.isOpen,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: LightDiscoverButton(
                                filled: true,
                                icon: Icons.arrow_forward,
                                label: 'Detayı Gör',
                                onPressed: () =>
                                    openDetail(context, widget.place),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: LightDiscoverButton(
                                icon: widget.isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                label: widget.isFavorite
                                    ? 'Favoride'
                                    : 'Favori',
                                onPressed: _toggleFavorite,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DiscoverTagChip extends StatelessWidget {
  const DiscoverTagChip({
    super.key,
    required this.icon,
    required this.label,
    this.isOpen = false,
  });

  final IconData icon;
  final String label;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: DiscoverLightColors.bgTag,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: DiscoverLightColors.tagBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isOpen)
            const DiscoverPulsingDot()
          else
            Icon(icon, size: 12, color: DiscoverLightColors.accentOrange),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: DiscoverLightColors.accentOrange,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class DiscoverPulsingDot extends StatefulWidget {
  const DiscoverPulsingDot({super.key});

  @override
  State<DiscoverPulsingDot> createState() => _DiscoverPulsingDotState();
}

class _DiscoverPulsingDotState extends State<DiscoverPulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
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
        final opacity = .4 + .6 * _controller.value;
        return Opacity(opacity: opacity, child: child);
      },
      child: Container(
        width: 7,
        height: 7,
        decoration: const BoxDecoration(
          color: DiscoverLightColors.openGreen,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class LightDiscoverButton extends StatelessWidget {
  const LightDiscoverButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final foreground = filled ? Colors.white : DiscoverLightColors.textPrimary;
    return Material(
      color: filled ? DiscoverLightColors.accentOrange : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(10),
        splashColor: DiscoverLightColors.accentOrange.withValues(alpha: .2),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: filled
                  ? DiscoverLightColors.accentOrange
                  : DiscoverLightColors.borderColor,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: foreground),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ApiErrorPanel extends StatelessWidget {
  const ApiErrorPanel({super.key, required this.error, required this.onReload});

  final String error;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: panelDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.cloud_off, color: palette.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Django API bağlantısı yok',
                  style: TextStyle(
                    color: palette.text,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Gerçek mekanlar için Django server açık olmalı.',
            style: TextStyle(color: palette.muted, height: 1.35),
          ),
          const SizedBox(height: 10),
          SelectableText(
            'python manage.py runserver 0.0.0.0:8000',
            style: TextStyle(color: palette.text, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onReload,
            icon: Icon(Icons.refresh),
            label: const Text('Tekrar dene'),
          ),
        ],
      ),
    );
  }
}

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
                    child: Icon(Icons.auto_awesome),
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
              icon: Icon(Icons.map),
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
              icon: Icon(Icons.refresh, size: 18),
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
        padding: EdgeInsets.fromLTRB(16, 20, 16, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: FamousFlavorColors.accentOrange(context),
                    borderRadius: BorderRadius.all(Radius.circular(2)),
                  ),
                  child: SizedBox(width: 4, height: 24),
                ),
                SizedBox(width: 10),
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
            SizedBox(height: 6),
            Padding(
              padding: EdgeInsets.only(left: 14),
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
                ? FamousFlavorColors.accentOrange(context).withValues(alpha: .08)
                : FamousFlavorColors.bgCard(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _expanded
                  ? FamousFlavorColors.accentOrange(context).withValues(alpha: .4)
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
                  color: FamousFlavorColors.accentOrange(context).withValues(
                    alpha: _expanded ? .2 : .1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: FamousFlavorColors.accentOrange(context).withValues(
                      alpha: _expanded ? .5 : .2,
                    ),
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
                          color: FamousFlavorColors.textMuted(context).withValues(
                            alpha: .9,
                          ),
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
                  color: FamousFlavorColors.accentOrange(context).withValues(alpha: .65),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
                    SizedBox(height: 5),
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
              SizedBox(height: 12),
              Text(
                'Favori listen boş',
                style: TextStyle(
                  color: FavoriteScreenColors.text(context),
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
              SizedBox(height: 6),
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
              color: FavoriteScreenColors.primary(context).withValues(
                alpha: _hovered ? .16 : .05,
              ),
              blurRadius: _hovered ? 22 : 12,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            splashColor: FavoriteScreenColors.secondary(context).withValues(alpha: .14),
            highlightColor: FavoriteScreenColors.primary(context).withValues(alpha: .08),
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
                  shadows: [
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
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = background,
    );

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
            child: Icon(Icons.favorite, color: FavoriteScreenColors.text(context)),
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
        splashColor: FavoriteScreenColors.secondary(context).withValues(alpha: .18),
        highlightColor: FavoriteScreenColors.primary(context).withValues(alpha: .08),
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

class DelayedFadeSlide extends StatefulWidget {
  const DelayedFadeSlide({
    super.key,
    required this.child,
    this.delay = Duration.zero,
  });

  final Widget child;
  final Duration delay;

  @override
  State<DelayedFadeSlide> createState() => _DelayedFadeSlideState();
}

class _DelayedFadeSlideState extends State<DelayedFadeSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    final totalDuration = widget.delay + const Duration(milliseconds: 440);
    final delayFraction =
        widget.delay.inMilliseconds / totalDuration.inMilliseconds;
    _controller = AnimationController(vsync: this, duration: totalDuration)
      ..forward();
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Interval(delayFraction, 1, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Opacity(
          opacity: _animation.value,
          child: Transform.translate(
            offset: Offset(0, 22 * (1 - _animation.value)),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

class ProfileScreenColors {
  static Color background(BuildContext context) => context.palette.page;
  static Color card(BuildContext context) => context.palette.surface;
  static Color header(BuildContext context) => context.palette.surface;
  static Color primary(BuildContext context) => context.palette.accent;
  static Color input(BuildContext context) => context.palette.surfaceSoft;
  static Color text(BuildContext context) => context.palette.text;
  static Color muted(BuildContext context) => context.palette.muted;
  static Color border(BuildContext context) => context.palette.border;
  static Color badge(BuildContext context) => context.palette.success.withValues(alpha: .2);
  static Color badgeBorder(BuildContext context) => context.palette.success.withValues(alpha: .5);
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.places,
    required this.user,
    required this.authError,
    required this.authBusy,
    required this.favoritesCount,
    required this.favoritePlaces,
    required this.reviews,
    required this.onLogin,
    required this.onLogout,
    required this.onPlacesChanged,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final List<Place> places;
  final UserAccount? user;
  final String? authError;
  final bool authBusy;
  final int favoritesCount;
  final List<Place> favoritePlaces;
  final List<UserReview> reviews;
  final Future<void> Function(String username, String password) onLogin;
  final VoidCallback onLogout;
  final VoidCallback onPlacesChanged;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  Widget build(BuildContext context) {
    final categories = places.map((p) => p.category).toSet().length;
    final rated = places.where((p) => p.rating > 0).toList();
    final avgRating = rated.isEmpty
        ? 0.0
        : rated.map((p) => p.rating).reduce((a, b) => a + b) / rated.length;
    return SafeArea(
      top: false,
      child: ColoredBox(
        color: ProfileScreenColors.background(context),
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(18),
          children: [
            const DelayedFadeSlide(
              delay: Duration(milliseconds: 80),
              child: ProfilePageHeading(),
            ),
            const SizedBox(height: 14),
            if (user == null) ...[
              DelayedFadeSlide(
                delay: const Duration(milliseconds: 160),
                child: LoginPanel(
                  busy: authBusy,
                  error: authError,
                  onLogin: onLogin,
                ),
              ),
              const SizedBox(height: 12),
            ],
            DelayedFadeSlide(
              delay: const Duration(milliseconds: 240),
              child: ProfileGuestCard(user: user, onLogout: onLogout),
            ),
            const SizedBox(height: 12),
            DelayedFadeSlide(
              delay: const Duration(milliseconds: 320),
              child: Row(
                children: [
                  Expanded(
                    child: ProfileStat(label: 'Mekan', value: places.length),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ProfileStat(label: 'Kategori', value: categories),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ProfileStat(label: 'Favori', value: favoritesCount),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (user?.isAdmin == true) ...[
              DelayedFadeSlide(
                delay: const Duration(milliseconds: 400),
                child: AdminPanel(
                  places: places,
                  favoritesCount: favoritesCount,
                  reviews: reviews,
                  onPlacesChanged: onPlacesChanged,
                ),
              ),
              const SizedBox(height: 12),
            ],
            DelayedFadeSlide(
              delay: const Duration(milliseconds: 400),
              child: ProfileFavoritesAndReviews(
                favorites: favoritePlaces,
                reviews: reviews,
              ),
            ),
            const SizedBox(height: 12),
            DelayedFadeSlide(
              delay: const Duration(milliseconds: 480),
              child: ProfileThemeCard(
                mode: themeMode,
                onChanged: onThemeModeChanged,
              ),
            ),
            const SizedBox(height: 12),
            DelayedFadeSlide(
              delay: const Duration(milliseconds: 560),
              child: ProfileSettingTile(
                icon: Icons.star_border_rounded,
                title: 'Ortalama puan',
                value: avgRating == 0
                    ? 'Henüz puan yok'
                    : '${avgRating.toStringAsFixed(1)}/5',
              ),
            ),
            DelayedFadeSlide(
              delay: const Duration(milliseconds: 640),
              child: ProfileSettingTile(
                icon: Icons.api_rounded,
                title: 'API',
                value: ApiClient.baseUrl,
              ),
            ),
            DelayedFadeSlide(
              delay: const Duration(milliseconds: 720),
              child: const ProfileSettingTile(
                icon: Icons.notifications_none_rounded,
                title: 'Bildirimler',
                value: 'Yeni mekanlar ve rota önerileri için hazır.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfilePageHeading extends StatelessWidget {
  const ProfilePageHeading({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Profil',
          style: TextStyle(
            color: ProfileScreenColors.text(context),
            fontSize: 22,
            fontWeight: FontWeight.w900,
            height: 1.12,
          ),
        ),
        SizedBox(height: 5),
        Text(
          'Gerçek giriş, favoriler, yorum geçmişi ve yönetici araçları.',
          style: TextStyle(
            color: ProfileScreenColors.muted(context),
            fontSize: 12,
            fontWeight: FontWeight.w700,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

class ProfileGuestCard extends StatelessWidget {
  const ProfileGuestCard({
    super.key,
    required this.user,
    required this.onLogout,
  });

  final UserAccount? user;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final initial = (user?.username ?? 'M').isEmpty
        ? 'M'
        : (user?.username ?? 'M').substring(0, 1).toUpperCase();
    return ProfileHoverCard(
      child: Row(
        children: [
          ProfileAvatar(initial: initial),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.username ?? 'Misafir',
                  style: TextStyle(
                    color: ProfileScreenColors.text(context),
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user == null
                      ? 'Giriş yapınca web favorilerin ve yorumların görünür.'
                      : user!.isAdmin
                      ? 'Yetkili kullanıcı • yönetici araçları aktif'
                      : 'Lezzet Durakları kaşifi',
                  style: TextStyle(
                    color: ProfileScreenColors.muted(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ProfileLockButton(
            locked: user == null,
            onPressed: user == null ? null : onLogout,
          ),
        ],
      ),
    );
  }
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 620),
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        return Transform.rotate(
          angle: (1 - value) * -.35,
          child: Transform.scale(scale: value.clamp(.0, 1.0), child: child),
        );
      },
      child: CircleAvatar(
        radius: 26,
        backgroundColor: ProfileScreenColors.primary(context),
        child: Text(
          initial,
          style: TextStyle(
            color: ProfileScreenColors.text(context),
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class ProfileLockButton extends StatefulWidget {
  const ProfileLockButton({super.key, required this.locked, this.onPressed});

  final bool locked;
  final VoidCallback? onPressed;

  @override
  State<ProfileLockButton> createState() => _ProfileLockButtonState();
}

class _ProfileLockButtonState extends State<ProfileLockButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _tap() {
    _controller.forward(from: 0);
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final wiggle = math.sin(_controller.value * math.pi * 5) * 5;
        return Transform.translate(offset: Offset(wiggle, 0), child: child);
      },
      child: Material(
        color: ProfileScreenColors.border(context),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: _tap,
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(
              widget.locked ? Icons.lock_outline : Icons.logout_rounded,
              color: ProfileScreenColors.text(context),
              size: 21,
            ),
          ),
        ),
      ),
    );
  }
}

class LoginPanel extends StatefulWidget {
  const LoginPanel({
    super.key,
    required this.busy,
    required this.error,
    required this.onLogin,
  });

  final bool busy;
  final String? error;
  final Future<void> Function(String username, String password) onLogin;

  @override
  State<LoginPanel> createState() => _LoginPanelState();
}

class _LoginPanelState extends State<LoginPanel> {
  final _username = TextEditingController(text: 'cihangir');
  final _password = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ProfileHoverCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Gerçek Hesap Girişi',
            style: TextStyle(
              color: ProfileScreenColors.text(context),
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 14),
          ProfileTextField(controller: _username, label: 'Kullanıcı adı'),
          const SizedBox(height: 10),
          ProfileTextField(
            controller: _password,
            label: 'Şifre',
            obscureText: true,
          ),
          if (widget.error != null) ...[
            const SizedBox(height: 10),
            Text(
              widget.error!,
              style: TextStyle(
                color: ProfileScreenColors.primary(context),
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
          const SizedBox(height: 12),
          ProfileLoginButton(
            busy: widget.busy,
            onPressed: widget.busy
                ? null
                : () => widget.onLogin(_username.text.trim(), _password.text),
          ),
        ],
      ),
    );
  }
}

class ProfileTextField extends StatelessWidget {
  const ProfileTextField({
    super.key,
    required this.controller,
    required this.label,
    this.obscureText = false,
  });

  final TextEditingController controller;
  final String label;
  final bool obscureText;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      cursorColor: ProfileScreenColors.primary(context),
      style: TextStyle(
        color: ProfileScreenColors.text(context),
        fontWeight: FontWeight.w800,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: ProfileScreenColors.muted(context),
          fontWeight: FontWeight.w700,
        ),
        floatingLabelStyle: TextStyle(
          color: ProfileScreenColors.primary(context),
          fontWeight: FontWeight.w900,
        ),
        filled: true,
        fillColor: ProfileScreenColors.input(context),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: ProfileScreenColors.border(context)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: ProfileScreenColors.border(context)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: ProfileScreenColors.primary(context),
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

class ProfileLoginButton extends StatefulWidget {
  const ProfileLoginButton({super.key, required this.busy, this.onPressed});

  final bool busy;
  final VoidCallback? onPressed;

  @override
  State<ProfileLoginButton> createState() => _ProfileLoginButtonState();
}

class _ProfileLoginButtonState extends State<ProfileLoginButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _tap() {
    _controller.forward(from: 0);
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final pulse = math.sin(_controller.value * math.pi);
        return Transform.scale(
          scale: 1 - pulse * .03,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: ProfileScreenColors.primary(context).withValues(
                    alpha: pulse * .22,
                  ),
                  blurRadius: 18,
                ),
              ],
            ),
            child: child,
          ),
        );
      },
      child: Material(
        color: ProfileScreenColors.input(context),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: widget.onPressed == null ? null : _tap,
          borderRadius: BorderRadius.circular(10),
          splashColor: ProfileScreenColors.primary(context).withValues(alpha: .18),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: ProfileScreenColors.border(context)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.arrow_forward,
                  color: ProfileScreenColors.text(context),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  widget.busy ? 'Giriş yapılıyor' : 'Giriş Yap',
                  style: TextStyle(
                    color: ProfileScreenColors.text(context),
                    fontWeight: FontWeight.w900,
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

class ProfileFavoritesAndReviews extends StatelessWidget {
  const ProfileFavoritesAndReviews({
    super.key,
    required this.favorites,
    required this.reviews,
  });

  final List<Place> favorites;
  final List<UserReview> reviews;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 760;
        final fav = ProfileListPanel(
          title: 'Son Favoriler',
          badge: '${favorites.length}',
          children: favorites.isEmpty
              ? [
                  Text(
                    'Favori mekan bulunamadı.',
                    style: TextStyle(color: ProfileScreenColors.muted(context)),
                  ),
                ]
              : [
                  for (final place in favorites.take(4))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        place.name,
                        style: TextStyle(
                          color: ProfileScreenColors.text(context),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      subtitle: Text(
                        place.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: SmallBadge(
                        icon: Icons.star,
                        text: place.ratingText,
                      ),
                      onTap: () => openDetail(context, place),
                    ),
                ],
        );
        final rev = ProfileListPanel(
          title: 'Yorum Geçmişi',
          badge: '${reviews.length}',
          children: reviews.isEmpty
              ? [
                  Text(
                    'Yorum geçmişi bulunamadı.',
                    style: TextStyle(color: ProfileScreenColors.muted(context)),
                  ),
                ]
              : [
                  for (final review in reviews.take(5))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        review.placeName.isEmpty
                            ? 'Mekan #${review.placeId}'
                            : review.placeName,
                        style: TextStyle(
                          color: ProfileScreenColors.text(context),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      subtitle: Text(
                        review.text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: SmallBadge(
                        icon: Icons.star,
                        text: '${review.score}/5',
                      ),
                    ),
                ],
        );
        if (narrow) {
          return Column(children: [fav, const SizedBox(height: 12), rev]);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: fav),
            const SizedBox(width: 12),
            Expanded(child: rev),
          ],
        );
      },
    );
  }
}

class ProfileListPanel extends StatelessWidget {
  const ProfileListPanel({
    super.key,
    required this.title,
    required this.badge,
    required this.children,
  });

  final String title;
  final String badge;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ProfileHoverCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: ProfileScreenColors.text(context),
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
              ProfileBadge(text: '≡ $badge'),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class ProfileStat extends StatefulWidget {
  const ProfileStat({super.key, required this.label, required this.value});

  final String label;
  final int value;

  @override
  State<ProfileStat> createState() => _ProfileStatState();
}

class _ProfileStatState extends State<ProfileStat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<int> _value;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 820),
    )..forward();
    _value = IntTween(
      begin: 0,
      end: widget.value,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  }

  @override
  void didUpdateWidget(covariant ProfileStat oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _value = IntTween(begin: oldWidget.value, end: widget.value).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ProfileHoverCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label,
            style: TextStyle(
              color: ProfileScreenColors.muted(context),
              fontWeight: FontWeight.w900,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 6),
          AnimatedBuilder(
            animation: _value,
            builder: (context, _) => Text(
              '${_value.value}',
              style: TextStyle(
                color: ProfileScreenColors.text(context),
                fontWeight: FontWeight.w900,
                fontSize: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileThemeCard extends StatelessWidget {
  const ProfileThemeCard({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return ProfileHoverCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Görünüm modu',
            style: TextStyle(
              color: ProfileScreenColors.text(context),
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          ProfileThemeModeControl(mode: mode, onChanged: onChanged),
        ],
      ),
    );
  }
}

class ProfileThemeModeControl extends StatelessWidget {
  const ProfileThemeModeControl({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;

  int get _index => switch (mode) {
    ThemeMode.light => 0,
    ThemeMode.dark => 1,
    ThemeMode.system => 2,
  };

  @override
  Widget build(BuildContext context) {
    final items = const [
      (ThemeMode.light, Icons.light_mode_rounded, 'Light'),
      (ThemeMode.dark, Icons.dark_mode_rounded, 'Dark'),
      (ThemeMode.system, Icons.settings_suggest_rounded, 'Sistem'),
    ];
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: ProfileScreenColors.input(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ProfileScreenColors.border(context)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth / 3;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                left: width * _index,
                top: 0,
                bottom: 0,
                width: width,
                child: Container(
                  decoration: BoxDecoration(
                    color: ProfileScreenColors.primary(context),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Row(
                children: [
                  for (final item in items)
                    Expanded(
                      child: InkWell(
                        onTap: () => onChanged(item.$1),
                        borderRadius: BorderRadius.circular(10),
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                item.$2,
                                size: 16,
                                color: item.$1 == mode
                                    ? ProfileScreenColors.text(context)
                                    : ProfileScreenColors.muted(context),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                item.$3,
                                style: TextStyle(
                                  color: item.$1 == mode
                                      ? ProfileScreenColors.text(context)
                                      : ProfileScreenColors.muted(context),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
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

class ProfileSettingTile extends StatefulWidget {
  const ProfileSettingTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  State<ProfileSettingTile> createState() => _ProfileSettingTileState();
}

class _ProfileSettingTileState extends State<ProfileSettingTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: ProfileHoverCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: ProfileScreenColors.badge(context),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: ProfileScreenColors.primary(context).withValues(
                        alpha: _hovered ? .30 : .08,
                      ),
                      blurRadius: _hovered ? 20 : 8,
                    ),
                  ],
                ),
                child: Icon(widget.icon, color: ProfileScreenColors.primary(context)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        color: ProfileScreenColors.text(context),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.value,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ProfileScreenColors.muted(context),
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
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

class ProfileBadge extends StatelessWidget {
  const ProfileBadge({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: ProfileScreenColors.badge(context),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: ProfileScreenColors.badgeBorder(context)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: ProfileScreenColors.primary(context),
          fontWeight: FontWeight.w900,
          fontSize: 11,
        ),
      ),
    );
  }
}

class ProfileHoverCard extends StatefulWidget {
  const ProfileHoverCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  State<ProfileHoverCard> createState() => _ProfileHoverCardState();
}

class _ProfileHoverCardState extends State<ProfileHoverCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _hovered ? -2 : 0, 0),
        padding: widget.padding,
        decoration: BoxDecoration(
          color: ProfileScreenColors.card(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _hovered
                ? ProfileScreenColors.primary(context)
                : ProfileScreenColors.border(context),
          ),
        ),
        child: widget.child,
      ),
    );
  }
}

class DetailPage extends StatelessWidget {
  const DetailPage({super.key, required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final colors = DetailThemeColors.of(context);
    return Scaffold(
      backgroundColor: colors.bgPage,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 220,
            backgroundColor: colors.bgPage,
            surfaceTintColor: Colors.transparent,
            leading: DelayedFadeSlide(
              delay: Duration.zero,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Material(
                  color: colors.bgCard.withValues(alpha: .9),
                  shape: CircleBorder(
                    side: BorderSide(color: colors.borderCard),
                  ),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).pop(),
                    child: Icon(
                      Icons.arrow_back,
                      color: colors.textPrimary,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (place.imageUrl.isNotEmpty)
                    Image.network(
                      place.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          DetailHeroPlaceholder(colors: colors),
                    )
                  else
                    DetailHeroPlaceholder(colors: colors),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [colors.bgPage, Colors.transparent],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 16,
                    right: 16,
                    child: DelayedFadeSlide(
                      delay: const Duration(milliseconds: 200),
                      child: Text(
                        place.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 26,
                          height: 1.04,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  if (place.imageUrl.isNotEmpty)
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0x55111116)],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      DetailTagChip(
                        icon: Icons.storefront_outlined,
                        label: place.category,
                        delay: 300,
                      ),
                      DetailTagChip(
                        icon: Icons.star,
                        label: place.ratingText,
                        isRating: true,
                        delay: 380,
                      ),
                      DetailTagChip(
                        icon: Icons.comment_outlined,
                        label: '${place.reviewCount} yorum',
                        delay: 460,
                      ),
                      DetailTagChip(
                        icon: Icons.schedule,
                        label: place.openStatus,
                        isOpen: place.isOpen,
                        delay: 540,
                      ),
                    ],
                  ),
                ),
                DelayedFadeSlide(
                  delay: const Duration(milliseconds: 500),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                    child: Text(
                      place.description.isEmpty
                          ? 'Yeni Şehir Mahallesi çevresinde çay, kahve ve tatlı molası için merkezi konumlu kafe durağı.'
                          : place.description,
                      style: TextStyle(
                        color: colors.textMuted,
                        fontSize: 14,
                        height: 1.6,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                DetailInfoCard(
                  icon: Icons.place,
                  title: 'Adres',
                  value: place.address,
                  actionIcon: Icons.copy,
                  delay: 400,
                ),
                DetailInfoCard(
                  icon: Icons.call,
                  title: 'Telefon',
                  value: place.phoneOrEmpty,
                  actionIcon: place.hasPhone ? Icons.call : null,
                  onTap: place.hasPhone
                      ? () => launchExternal('tel:${place.normalizedPhone}')
                      : null,
                  delay: 480,
                ),
                DetailInfoCard(
                  icon: Icons.schedule,
                  title: 'Çalışma saatleri',
                  value: place.workingHours,
                  delay: 560,
                ),
                DetailInfoCard(
                  icon: Icons.language,
                  title: 'Web sitesi',
                  value: place.websiteOrEmpty,
                  actionIcon: place.website.isNotEmpty
                      ? Icons.open_in_new
                      : null,
                  onTap: place.website.isNotEmpty
                      ? () => launchExternal(place.website)
                      : null,
                  delay: 640,
                ),
                DelayedFadeSlide(
                  delay: const Duration(milliseconds: 700),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: DetailMapButton(
                      onPressed: () => launchExternal(place.mapsUrl),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                DelayedFadeSlide(
                  delay: const Duration(milliseconds: 780),
                  child: ReviewSection(place: place),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DetailThemeColors {
  const DetailThemeColors({
    required this.bgPage,
    required this.bgCard,
    required this.bgHero,
    required this.borderCard,
    required this.textPrimary,
    required this.textMuted,
    required this.tagBg,
    required this.tagBorder,
    required this.greenBg,
  });

  final Color bgPage;
  final Color bgCard;
  final Color bgHero;
  final Color borderCard;
  final Color textPrimary;
  final Color textMuted;
  final Color tagBg;
  final Color tagBorder;
  final Color greenBg;

  static const accentOrange = Color(0xFFE8720C);
  static const accentOrangeBg = Color(0xFFFF8C2A);
  static const starYellow = Color(0xFFFBBF24);
  static const greenBadge = Color(0xFF22C55E);

  static DetailThemeColors of(BuildContext context) {
    if (context.isDark) {
      return const DetailThemeColors(
        bgPage: Color(0xFF0F0F12),
        bgCard: Color(0xFF1A1A22),
        bgHero: Color(0xFF1E1A14),
        borderCard: Color(0xFF2A2A38),
        textPrimary: Color(0xFFFFFFFF),
        textMuted: Color(0xFF8A8A9A),
        tagBg: Color(0xFF2A1A0A),
        tagBorder: Color(0xFF3A2A15),
        greenBg: Color(0xFF14532D),
      );
    }
    return const DetailThemeColors(
      bgPage: Color(0xFFF0F2F5),
      bgCard: Color(0xFFFFFFFF),
      bgHero: Color(0xFFE8E0D8),
      borderCard: Color(0xFFE2E4E8),
      textPrimary: Color(0xFF1A1A2E),
      textMuted: Color(0xFF6B7280),
      tagBg: Color(0xFFFFF0E6),
      tagBorder: Color(0xFFFFD4A8),
      greenBg: Color(0xFFDCFCE7),
    );
  }
}

class DetailHeroPlaceholder extends StatefulWidget {
  const DetailHeroPlaceholder({super.key, required this.colors});

  final DetailThemeColors colors;

  @override
  State<DetailHeroPlaceholder> createState() => _DetailHeroPlaceholderState();
}

class _DetailHeroPlaceholderState extends State<DetailHeroPlaceholder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: widget.colors.bgHero,
      child: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final value = Curves.easeInOut.transform(_controller.value);
            return Transform.scale(scale: .95 + value * .1, child: child);
          },
          child: Icon(
            Icons.storefront_outlined,
            size: 52,
            color: DetailThemeColors.accentOrange.withValues(alpha: .4),
          ),
        ),
      ),
    );
  }
}

class DetailTagChip extends StatelessWidget {
  const DetailTagChip({
    super.key,
    required this.icon,
    required this.label,
    this.isRating = false,
    this.isOpen = false,
    this.delay = 0,
  });

  final IconData icon;
  final String label;
  final bool isRating;
  final bool isOpen;
  final int delay;

  @override
  Widget build(BuildContext context) {
    final colors = DetailThemeColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: DelayedFadeSlide(
        delay: Duration(milliseconds: delay),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isOpen ? colors.greenBg : colors.tagBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isOpen ? DetailThemeColors.greenBadge : colors.tagBorder,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isOpen)
                const DetailPulsingDot()
              else
                Icon(
                  icon,
                  size: 13,
                  color: isRating
                      ? DetailThemeColors.starYellow
                      : DetailThemeColors.accentOrange,
                ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: isOpen
                      ? DetailThemeColors.greenBadge
                      : DetailThemeColors.accentOrange,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DetailPulsingDot extends StatefulWidget {
  const DetailPulsingDot({super.key});

  @override
  State<DetailPulsingDot> createState() => _DetailPulsingDotState();
}

class _DetailPulsingDotState extends State<DetailPulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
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
        return Opacity(opacity: .4 + .6 * _controller.value, child: child);
      },
      child: Container(
        width: 7,
        height: 7,
        decoration: const BoxDecoration(
          color: DetailThemeColors.greenBadge,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class DetailInfoCard extends StatefulWidget {
  const DetailInfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    this.actionIcon,
    this.onTap,
    this.delay = 0,
  });

  final IconData icon;
  final String title;
  final String value;
  final IconData? actionIcon;
  final VoidCallback? onTap;
  final int delay;

  @override
  State<DetailInfoCard> createState() => _DetailInfoCardState();
}

class _DetailInfoCardState extends State<DetailInfoCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = DetailThemeColors.of(context);
    return DelayedFadeSlide(
      delay: Duration(milliseconds: widget.delay),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapCancel: () => setState(() => _pressed = false),
          onTapUp: (_) => setState(() => _pressed = false),
          child: AnimatedScale(
            scale: _pressed ? .98 : 1,
            duration: const Duration(milliseconds: 100),
            child: Material(
              color: colors.bgCard,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: widget.onTap,
                borderRadius: BorderRadius.circular(14),
                splashColor: DetailThemeColors.accentOrange.withValues(
                  alpha: .12,
                ),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.borderCard),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: DetailThemeColors.accentOrange.withValues(
                            alpha: .1,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          widget.icon,
                          size: 18,
                          color: DetailThemeColors.accentOrange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
                              style: TextStyle(
                                color: colors.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.value.isEmpty
                                  ? 'Bilgi eklenmemiş'
                                  : widget.value,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.textMuted,
                                fontSize: 12,
                                height: 1.35,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (widget.actionIcon != null) ...[
                        const SizedBox(width: 10),
                        Icon(
                          widget.actionIcon,
                          size: 16,
                          color: colors.textMuted,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DetailMapButton extends StatefulWidget {
  const DetailMapButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<DetailMapButton> createState() => _DetailMapButtonState();
}

class _DetailMapButtonState extends State<DetailMapButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? .97 : 1,
        duration: const Duration(milliseconds: 100),
        child: FilledButton.icon(
          onPressed: widget.onPressed,
          icon: Icon(Icons.map_outlined, color: Colors.white, size: 18),
          label: const Text(
            'Haritada Aç',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: DetailThemeColors.accentOrange,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 0,
          ),
        ),
      ),
    );
  }
}

class PageHeading extends StatelessWidget {
  const PageHeading({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
            color: palette.text,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: TextStyle(color: palette.muted, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, required this.trailing});

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final light = !context.isDark;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: light ? DiscoverLightColors.textPrimary : palette.text,
              fontWeight: FontWeight.w900,
              fontSize: light ? 18 : 20,
            ),
          ),
        ),
        Text(
          trailing,
          style: TextStyle(
            color: DiscoverLightColors.accentOrange,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

class PlaceImage extends StatelessWidget {
  const PlaceImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
  });

  final String url;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return _placeholder(context);
    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.network(
        url,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder(context),
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    final palette = context.palette;
    final light = !context.isDark;
    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        width: width,
        height: height,
        color: light
            ? DiscoverLightColors.bgTag
            : palette.accent.withValues(alpha: .14),
        alignment: Alignment.center,
        child: Icon(
          Icons.storefront_outlined,
          size: light ? 36 : null,
          color: light
              ? DiscoverLightColors.accentOrange.withValues(alpha: .5)
              : palette.accent,
        ),
      ),
    );
  }
}

class SmallBadge extends StatelessWidget {
  const SmallBadge({
    super.key,
    required this.icon,
    required this.text,
    this.dark = false,
  });

  final IconData icon;
  final String text;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: dark
            ? Colors.white.withValues(alpha: 0.16)
            : palette.accent.withValues(alpha: context.isDark ? .16 : .10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: dark ? Colors.white24 : palette.accent.withValues(alpha: .30),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: dark ? Colors.white : palette.accent),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: dark ? Colors.white : palette.accentStrong,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PhoneInfoTile extends StatelessWidget {
  const PhoneInfoTile({super.key, required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(Icons.phone, color: palette.accent),
        title: Text(
          'Telefon',
          style: TextStyle(color: palette.text, fontWeight: FontWeight.w900),
        ),
        subtitle: Text(place.phoneOrEmpty),
        trailing: place.hasPhone
            ? IconButton.filledTonal(
                tooltip: 'Ara',
                onPressed: () => launchExternal('tel:${place.normalizedPhone}'),
                icon: Icon(Icons.call),
              )
            : null,
      ),
    );
  }
}

class ReviewSection extends StatefulWidget {
  const ReviewSection({super.key, required this.place});

  final Place place;

  @override
  State<ReviewSection> createState() => _ReviewSectionState();
}

class _ReviewSectionState extends State<ReviewSection> {
  final ApiClient _api = ApiClient();
  final TextEditingController _controller = TextEditingController();
  late Future<List<UserReview>> _future;
  int _score = 5;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _future = _api.fetchReviews(widget.place.id);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final token = AppSession.token;
    final text = _controller.text.trim();
    if (token == null || text.isEmpty) return;
    setState(() => _saving = true);
    try {
      await _api.createReview(token, widget.place.id, _score, text);
      _controller.clear();
      setState(() => _future = _api.fetchReviews(widget.place.id));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = DetailThemeColors.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.borderCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Yorumlar ve Puanlama',
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: DetailThemeColors.accentOrange.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: DetailThemeColors.accentOrange.withValues(alpha: .3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.comment_outlined,
                      size: 12,
                      color: DetailThemeColors.accentOrange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${widget.place.reviewCount} yorum',
                      style: TextStyle(
                        color: DetailThemeColors.accentOrange,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (AppSession.token == null)
            Text(
              'Yorum yazmak için Profil ekranından giriş yap.',
              style: TextStyle(color: colors.textMuted, fontSize: 12),
            )
          else ...[
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 1, label: Text('1')),
                ButtonSegment(value: 2, label: Text('2')),
                ButtonSegment(value: 3, label: Text('3')),
                ButtonSegment(value: 4, label: Text('4')),
                ButtonSegment(value: 5, label: Text('5')),
              ],
              selected: {_score},
              onSelectionChanged: (value) =>
                  setState(() => _score = value.first),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _controller,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(hintText: 'Deneyimini yaz...'),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: _saving ? null : _submit,
              icon: Icon(Icons.send),
              label: Text(_saving ? 'Kaydediliyor' : 'Yorumu Kaydet'),
            ),
          ],
          const SizedBox(height: 12),
          Divider(color: colors.borderCard, height: 1),
          const SizedBox(height: 12),
          FutureBuilder<List<UserReview>>(
            future: _future,
            builder: (context, snapshot) {
              final reviews = snapshot.data ?? [];
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (reviews.isEmpty) {
                return Text(
                  'Henüz yorum yok. İlk yorumu sen bırakabilirsin.',
                  style: TextStyle(color: colors.textMuted),
                );
              }
              return Column(
                children: [
                  for (final entry in reviews.asMap().entries)
                    DelayedFadeSlide(
                      delay: Duration(milliseconds: 900 + entry.key * 80),
                      child: DetailReviewCard(review: entry.value),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class DetailReviewCard extends StatelessWidget {
  const DetailReviewCard({super.key, required this.review});

  final UserReview review;

  @override
  Widget build(BuildContext context) {
    final colors = DetailThemeColors.of(context);
    final initial = review.username.isEmpty
        ? 'K'
        : review.username.substring(0, 1).toUpperCase();
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.bgPage,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.borderCard),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: DetailThemeColors.accentOrange.withValues(
                  alpha: .15,
                ),
                child: Text(
                  initial,
                  style: TextStyle(
                    color: DetailThemeColors.accentOrange,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  review.username,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
              Icon(
                Icons.star,
                size: 13,
                color: DetailThemeColors.starYellow,
              ),
              const SizedBox(width: 3),
              Text(
                '${review.score}/5',
                style: TextStyle(
                  color: colors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              review.text,
              style: TextStyle(
                color: colors.textMuted,
                fontSize: 13,
                height: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class InfoTile extends StatelessWidget {
  const InfoTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: palette.accent),
        title: Text(
          title,
          style: TextStyle(color: palette.text, fontWeight: FontWeight.w900),
        ),
        subtitle: Text(value.isEmpty ? 'Bilgi eklenmemiş' : value),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: palette.accent),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: palette.text,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.muted, height: 1.4),
          ),
        ],
      ),
    );
  }
}

BoxDecoration panelDecoration(BuildContext context) {
  final palette = context.palette;
  return BoxDecoration(
    color: palette.surface,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: palette.border),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: context.isDark ? .22 : .07),
        blurRadius: 26,
        offset: const Offset(0, 14),
      ),
    ],
  );
}

void openDetail(BuildContext context, Place place) {
  Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => DetailPage(place: place)));
}

Future<void> launchExternal(String value) async {
  if (value.trim().isEmpty) return;
  final uri = Uri.tryParse(value);
  if (uri == null) return;
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

class ApiClient {
  ApiClient();

  static const String _definedBaseUrl = String.fromEnvironment('API_BASE_URL');
  static String get baseUrl {
    if (_definedBaseUrl.trim().isNotEmpty) {
      return _definedBaseUrl.trim().replaceAll(RegExp(r'/$'), '');
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://127.0.0.1:8000';
  }

  List<Place>? _cache;

  Future<List<Place>> fetchPlaces({bool forceRefresh = false}) async {
    if (_cache != null && !forceRefresh) return _cache!;

    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/api/mekanlar/'),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException('API ${response.statusCode} döndü');
      }

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final rawPlaces = decoded is List
          ? decoded
          : decoded is Map<String, dynamic>
          ? decoded['results'] ?? decoded['data'] ?? decoded['mekanlar'] ?? []
          : [];

      if (rawPlaces is! List) {
        throw const ApiException('API liste formatında veri döndürmedi');
      }

      _cache = rawPlaces
          .whereType<Map<String, dynamic>>()
          .map((json) => Place.fromJson(json, apiBaseUrl: baseUrl))
          .toList();
      return _cache!;
    } on TimeoutException {
      throw const ApiException('API zaman aşımına uğradı');
    } on http.ClientException {
      throw const ApiException('Django server erişilebilir değil');
    } on FormatException {
      throw const ApiException('API JSON formatı okunamadı');
    }
  }

  Future<AuthSession> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/giris/'),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'username': username, 'password': password}),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const ApiException('Kullanıcı adı veya şifre hatalı');
    }
    final decoded =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    return AuthSession.fromJson(decoded);
  }

  Future<List<int>> fetchFavorites(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/favoriler/'),
      headers: authHeaders(token),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const ApiException('Favoriler alınamadı');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List) return [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map((item) => asInt(item['mekan']))
        .where((id) => id > 0)
        .toList();
  }

  Future<bool> toggleFavorite(String token, int placeId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/mekanlar/$placeId/favori/'),
      headers: authHeaders(token),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const ApiException('Favori güncellenemedi');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    return decoded is Map<String, dynamic> && decoded['favoride'] == true;
  }

  Future<Place> createPlace(String token, CreatePlaceInput input) async {
    http.Response? lastResponse;
    for (final payload in input.payloads) {
      final response = await http.post(
        Uri.parse('$baseUrl/api/mekanlar/'),
        headers: authHeaders(token),
        body: jsonEncode(payload),
      );
      if (response.statusCode >= 200 && response.statusCode < 300) {
        _cache = null;
        final decoded =
            jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        return Place.fromJson(decoded, apiBaseUrl: baseUrl);
      }
      lastResponse = response;
      if (response.statusCode != 400) break;
    }
    final status = lastResponse?.statusCode ?? 0;
    throw ApiException('Mekan eklenemedi: API $status döndü');
  }

  Future<List<UserReview>> fetchReviews(int placeId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/yorumlar/?mekan=$placeId'),
      headers: const {'Accept': 'application/json'},
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const ApiException('Yorumlar alınamadı');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List) return [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(UserReview.fromJson)
        .toList();
  }

  Future<UserReview> createReview(
    String token,
    int placeId,
    int score,
    String text,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/yorumlar/'),
      headers: authHeaders(token),
      body: jsonEncode({'mekan': placeId, 'puan': score, 'yorum': text}),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const ApiException('Yorum kaydedilemedi');
    }
    final decoded =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    return UserReview.fromJson(decoded);
  }

  Future<List<UserReview>> fetchUserReviews(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/yorumlar/?mine=1'),
      headers: authHeaders(token),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) return [];
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List) return [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(UserReview.fromJson)
        .toList();
  }

  Map<String, String> authHeaders(String token) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Token $token',
    };
  }
}

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthSession {
  const AuthSession({required this.token, required this.user});

  final String token;
  final UserAccount user;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      token: asString(json['token']),
      user: UserAccount.fromJson(json['user'] as Map<String, dynamic>? ?? {}),
    );
  }
}

class UserAccount {
  const UserAccount({
    required this.id,
    required this.username,
    required this.email,
  });

  final int id;
  final String username;
  final String email;

  bool get isAdmin => username.toLowerCase() == 'cihangir';

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      id: asInt(json['id']),
      username: asString(json['username'], fallback: 'kullanici'),
      email: asString(json['email']),
    );
  }
}

class UserReview {
  const UserReview({
    required this.id,
    required this.placeId,
    required this.placeName,
    required this.username,
    required this.text,
    required this.score,
    required this.createdAt,
  });

  final int id;
  final int placeId;
  final String placeName;
  final String username;
  final String text;
  final int score;
  final DateTime createdAt;

  factory UserReview.fromJson(Map<String, dynamic> json) {
    return UserReview(
      id: asInt(json['id']),
      placeId: asInt(json['mekan']),
      placeName: asString(json['mekan_adi'] ?? json['mekan_isim']),
      username: asString(json['kullanici_adi'], fallback: 'kullanıcı'),
      text: asString(json['yorum']),
      score: asInt(json['puan']),
      createdAt:
          DateTime.tryParse(asString(json['olusturulma_tarihi'])) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

class Place {
  const Place({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.description,
    required this.imageUrl,
    required this.rating,
    required this.workingHours,
    required this.isOpen,
    required this.phone,
    required this.website,
    required this.reviewCount,
    required this.mapsUrl,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
  });

  final int id;
  final String name;
  final String category;
  final String address;
  final String description;
  final String imageUrl;
  final double rating;
  final String workingHours;
  final bool isOpen;
  final String phone;
  final String website;
  final int reviewCount;
  final String mapsUrl;
  final double latitude;
  final double longitude;
  final DateTime createdAt;

  String get ratingText =>
      rating > 0 ? '${rating.toStringAsFixed(1)}/5' : 'Puansız';
  bool get hasPhoto => imageUrl.isNotEmpty;
  bool get hasPhone => phone.trim().isNotEmpty;
  String get normalizedPhone => phone.replaceAll(RegExp(r'[^0-9+]'), '');
  double get distanceFromCenter =>
      distanceKm(37.5753, 36.9228, latitude, longitude);
  String get openStatus => workingHours.isEmpty
      ? 'Saat yok'
      : isOpen
      ? 'Şu an açık'
      : 'Kapalı';
  String get phoneOrEmpty => phone.isEmpty ? 'Telefon bilgisi yok' : phone;
  String get websiteOrEmpty =>
      website.isEmpty ? 'Web sitesi eklenmemiş' : website;

  factory Place.fromJson(
    Map<String, dynamic> json, {
    required String apiBaseUrl,
  }) {
    final imageValue = asString(
      json['kapak_url'] ?? json['kapak_fotografi'] ?? json['image_url'],
    );
    return Place(
      id: asInt(json['id']),
      name: asString(json['isim'] ?? json['name'], fallback: 'İsimsiz Mekan'),
      category: asString(
        json['kategori_adi'] ?? json['kategori'],
        fallback: 'Mekan',
      ),
      address: asString(
        json['adres'] ?? json['address'],
        fallback: 'Kahramanmaraş',
      ),
      description: asString(json['aciklama'] ?? json['description']),
      imageUrl: resolveApiUrl(imageValue, apiBaseUrl),
      rating: asDouble(json['ortalama_puan'] ?? json['rating']),
      workingHours: asString(json['calisma_ozeti']),
      isOpen: json['simdi_acik'] == true,
      phone: asString(json['telefon'] ?? json['phone']),
      website: asString(json['web_sitesi'] ?? json['website']),
      reviewCount: asInt(json['yorum_sayisi'] ?? json['review_count']),
      mapsUrl: asString(json['google_maps_url']),
      latitude: asDouble(json['latitude']),
      longitude: asDouble(json['longitude']),
      createdAt:
          DateTime.tryParse(asString(json['olusturulma_tarihi'])) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

String asString(Object? value, {String fallback = ''}) {
  if (value is String && value.trim().isNotEmpty) return value.trim();
  if (value != null && value is! List && value is! Map) return value.toString();
  return fallback;
}

int asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

double asDouble(Object? value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}

String resolveApiUrl(String value, String apiBaseUrl) {
  if (value.isEmpty) return '';
  final uri = Uri.tryParse(value);
  if (uri == null) return value;
  if (uri.hasScheme) return value;
  final base = Uri.parse(apiBaseUrl);
  final path = value.startsWith('/') ? value : '/$value';
  return base.replace(path: path, query: '').toString();
}

double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  if (lat2 == 0 || lng2 == 0) return 9999;
  const earthRadius = 6371.0;
  final dLat = _degToRad(lat2 - lat1);
  final dLng = _degToRad(lng2 - lng1);
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_degToRad(lat1)) *
          math.cos(_degToRad(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return earthRadius * c;
}

double _degToRad(double value) => value * math.pi / 180;

extension FirstOrNullSafe<T> on List<T> {
  T? get firstOrNullSafe => isEmpty ? null : first;
}
