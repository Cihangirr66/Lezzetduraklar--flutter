// ignore_for_file: deprecated_member_use

part of 'main.dart';

const Color kProfileAccent = Color(0xFFE8600A);

class ProfileScreenColors {
  static bool _isDark(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

  static Color background(BuildContext context) =>
      _isDark(context) ? Colors.grey[900]! : Colors.grey[100]!;
  static Color card(BuildContext context) =>
      _isDark(context) ? const Color(0xCC303030) : const Color(0xD9FFFFFF);
  static Color appBar(BuildContext context) =>
      _isDark(context) ? const Color(0xD9303030) : const Color(0xE6FFFFFF);
  static Color primary(BuildContext context) => kProfileAccent;
  static Color input(BuildContext context) =>
      _isDark(context) ? const Color(0xA6303030) : const Color(0xBFF8F9FA);
  static Color text(BuildContext context) =>
      _isDark(context) ? Colors.white : const Color(0xFF23233A);
  static Color muted(BuildContext context) => Colors.grey[500]!;
  static Color tertiary(BuildContext context) => Colors.grey[400]!;
  static Color border(BuildContext context) =>
      _isDark(context) ? Colors.grey[700]! : Colors.grey[200]!;
  static Color badge(BuildContext context) =>
      _isDark(context) ? Colors.grey[800]! : Colors.grey[100]!;
  static Color badgeBorder(BuildContext context) =>
      _isDark(context) ? Colors.grey[700]! : Colors.grey[200]!;
  static Color iconSurface(BuildContext context) =>
      _isDark(context) ? Colors.grey[800]! : Colors.grey[100]!;
  static Color successSurface(BuildContext context) =>
      const Color(0xFFDDF2E3);
  static Color successText(BuildContext context) =>
      const Color(0xFF3A8E54);
  static Color appBarIcon(BuildContext context) =>
      _isDark(context) ? Colors.white70 : const Color(0xFF404050);
}

Future<void> showProfileAuthDialog({
  required BuildContext context,
  required bool busy,
  required String? error,
  required Future<void> Function(String username, String password) onLogin,
  required Future<String> Function({
    required String username,
    required String email,
    required String password,
  })
  onRegister,
  required Future<String> Function({required String emailOrUsername})
  onForgotPassword,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: ProfileHoverCard(
          child: LoginPanel(
            busy: busy,
            error: error,
            onLogin: onLogin,
            onRegister: onRegister,
            onForgotPassword: onForgotPassword,
            inDialog: true,
          ),
        ),
      ),
    ),
  );
}

class ProfileAppBarLeading extends StatelessWidget {
  const ProfileAppBarLeading({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(9),
            child: Ink(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: kProfileAccent,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.place_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ProfileAppBarBrand extends StatelessWidget {
  const ProfileAppBarBrand({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Lezzeti Keşfet, Rotanı Kur',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: ProfileScreenColors.text(context),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Lezzet Durakları Keşif Rehberi',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: ProfileScreenColors.muted(context),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class ProfileHeaderActions extends StatelessWidget {
  const ProfileHeaderActions({
    super.key,
    required this.user,
    required this.onReload,
    required this.mode,
    required this.onChanged,
    required this.authBusy,
    required this.authError,
    required this.onLogin,
    required this.onRegister,
    required this.onForgotPassword,
    required this.onLogout,
  });

  final UserAccount? user;
  final VoidCallback onReload;
  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;
  final bool authBusy;
  final String? authError;
  final Future<void> Function(String username, String password) onLogin;
  final Future<String> Function({
    required String username,
    required String email,
    required String password,
  })
  onRegister;
  final Future<String> Function({required String emailOrUsername})
  onForgotPassword;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final isDark = mode == ThemeMode.dark ||
        (mode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);
    final actionBorder = BorderSide(color: ProfileScreenColors.border(context), width: .5);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ProfileHeaderIconButton(
          icon: Icons.refresh_rounded,
          onTap: onReload,
          border: actionBorder,
        ),
        const SizedBox(width: 8),
        _ProfileHeaderIconButton(
          icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          onTap: () => onChanged(isDark ? ThemeMode.light : ThemeMode.dark),
          border: actionBorder,
        ),
        const SizedBox(width: 8),
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: user == null
                ? () => showProfileAuthDialog(
                    context: context,
                    busy: authBusy,
                    error: authError,
                    onLogin: onLogin,
                    onRegister: onRegister,
                    onForgotPassword: onForgotPassword,
                  )
                : onLogout,
            child: Ink(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: kProfileAccent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.person_outline_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    user == null ? 'Giriş Yap' : 'Çıkış Yap',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileHeaderIconButton extends StatelessWidget {
  const _ProfileHeaderIconButton({
    required this.icon,
    required this.onTap,
    required this.border,
  });

  final IconData icon;
  final VoidCallback onTap;
  final BorderSide border;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Ink(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: ProfileScreenColors.card(context),
            borderRadius: BorderRadius.circular(8),
            border: Border.fromBorderSide(border),
          ),
          child: Icon(
            icon,
            color: ProfileScreenColors.appBarIcon(context),
            size: 18,
          ),
        ),
      ),
    );
  }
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
    required this.onRegister,
    required this.onForgotPassword,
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
  final Future<String> Function({
    required String username,
    required String email,
    required String password,
  })
  onRegister;
  final Future<String> Function({required String emailOrUsername})
  onForgotPassword;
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
    final apiLabel = ApiClient.baseUrl.replaceFirst('10.0.2.2', '127.0.0.1');
    return SafeArea(
      top: false,
      child: ColoredBox(
        color: ProfileScreenColors.background(context),
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(14),
          children: [
            DelayedFadeSlide(
              delay: const Duration(milliseconds: 120),
              child: ProfileGuestCard(user: user, onLogout: onLogout),
            ),
            const SizedBox(height: 12),
            DelayedFadeSlide(
              delay: const Duration(milliseconds: 180),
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
            DelayedFadeSlide(
              delay: const Duration(milliseconds: 240),
              child: ProfileFavoritesAndReviews(
                favorites: favoritePlaces,
                reviews: reviews,
              ),
            ),
            const SizedBox(height: 12),
            DelayedFadeSlide(
              delay: const Duration(milliseconds: 300),
              child: ProfileThemeCard(
                mode: themeMode,
                onChanged: onThemeModeChanged,
              ),
            ),
            const SizedBox(height: 12),
            DelayedFadeSlide(
              delay: const Duration(milliseconds: 360),
              child: ProfileSystemInfoCard(
                avgRating: avgRating,
                apiBaseUrl: apiLabel,
                fcmToken: FcmNotificationService.instance.token,
              ),
            ),
            if (user?.isAdmin == true) ...[
              const SizedBox(height: 12),
              DelayedFadeSlide(
                delay: const Duration(milliseconds: 420),
                child: AdminPanel(
                  places: places,
                  favoritesCount: favoritesCount,
                  reviews: reviews,
                  onPlacesChanged: onPlacesChanged,
                ),
              ),
            ],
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
        const SizedBox(height: 5),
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
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          ProfileAvatar(initial: initial),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.username ?? 'Misafir',
                  style: TextStyle(
                    color: ProfileScreenColors.text(context),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  user == null
                      ? 'Giriş yapınca favoriler ve yorumlar görünür.'
                      : user!.isAdmin
                      ? 'Yönetici araçları ve düzenleme izinleri açık.'
                      : 'Favoriler ve yorumlar hesabına bağlı görünüyor.',
                  style: TextStyle(
                    color: ProfileScreenColors.muted(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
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
    return Container(
      width: 42,
      height: 42,
      decoration: const BoxDecoration(
        color: kProfileAccent,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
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
        final wiggle = math.sin(_controller.value * math.pi * 5) * 3;
        return Transform.translate(offset: Offset(wiggle, 0), child: child);
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onPressed == null ? null : _tap,
          borderRadius: BorderRadius.circular(8),
          child: Ink(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: ProfileScreenColors.iconSurface(context),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: ProfileScreenColors.border(context),
                width: .5,
              ),
            ),
            child: Icon(
              widget.locked ? Icons.lock_outline_rounded : Icons.logout_rounded,
              color: const Color(0xFF6B7080),
              size: 18,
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
    required this.onRegister,
    required this.onForgotPassword,
    this.inDialog = false,
  });

  final bool busy;
  final String? error;
  final Future<void> Function(String username, String password) onLogin;
  final Future<String> Function({
    required String username,
    required String email,
    required String password,
  })
  onRegister;
  final Future<String> Function({required String emailOrUsername})
  onForgotPassword;
  final bool inDialog;

  @override
  State<LoginPanel> createState() => _LoginPanelState();
}

class _LoginPanelState extends State<LoginPanel> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _openRegisterDialog() async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _RegisterDialog(onRegister: widget.onRegister),
    );
    if (result != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result)));
    }
  }

  Future<void> _openForgotPasswordDialog() async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) =>
          _ForgotPasswordDialog(onSubmit: widget.onForgotPassword),
    );
    if (result != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Gerçek Hesap Girişi',
              style: TextStyle(
                color: ProfileScreenColors.text(context),
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 14),
            ProfileTextField(
              controller: _username,
              label: 'Kullanıcı adı',
              validator: (value) => value == null || value.trim().length < 3
                  ? 'En az 3 karakter gir.'
                  : null,
            ),
            const SizedBox(height: 10),
            ProfileTextField(
              controller: _password,
              label: 'Şifre',
              obscureText: true,
              validator: (value) => value == null || value.trim().length < 4
                  ? 'Şifre en az 4 karakter olmalı.'
                  : null,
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
                  : () {
                      if (!_formKey.currentState!.validate()) return;
                      widget.onLogin(_username.text.trim(), _password.text);
                    },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: widget.busy ? null : _openRegisterDialog,
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: const Text('Kayıt Ol'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextButton(
                    onPressed: widget.busy ? null : _openForgotPasswordDialog,
                    child: const Text('Şifremi Unuttum'),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    if (widget.inDialog) return form;
    return ProfileHoverCard(child: form);
  }
}

class ProfileTextField extends StatelessWidget {
  const ProfileTextField({
    super.key,
    required this.controller,
    required this.label,
    this.obscureText = false,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final bool obscureText;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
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

class _RegisterDialog extends StatefulWidget {
  const _RegisterDialog({required this.onRegister});

  final Future<String> Function({
    required String username,
    required String email,
    required String password,
  })
  onRegister;

  @override
  State<_RegisterDialog> createState() => _RegisterDialogState();
}

class _RegisterDialogState extends State<_RegisterDialog> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordAgain = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _passwordAgain.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final message = await widget.onRegister(
        username: _username.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
      );
      if (mounted) Navigator.of(context).pop(message);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Kayıt Ol'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ProfileTextField(
                controller: _username,
                label: 'Kullanıcı adı',
                validator: (value) => value == null || value.trim().length < 3
                    ? 'En az 3 karakter gir.'
                    : null,
              ),
              const SizedBox(height: 10),
              ProfileTextField(
                controller: _email,
                label: 'E-posta',
                validator: (value) =>
                    value != null && value.contains('@') ? null : 'Geçerli bir e-posta gir.',
              ),
              const SizedBox(height: 10),
              ProfileTextField(
                controller: _password,
                label: 'Şifre',
                obscureText: true,
                validator: (value) => value == null || value.length < 6
                    ? 'Şifre en az 6 karakter olmalı.'
                    : null,
              ),
              const SizedBox(height: 10),
              ProfileTextField(
                controller: _passwordAgain,
                label: 'Şifre Tekrar',
                obscureText: true,
                validator: (value) => value != _password.text
                    ? 'Şifreler aynı değil.'
                    : null,
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: TextStyle(
                    color: ProfileScreenColors.primary(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(_busy ? 'Kaydediliyor' : 'Kayıt Ol'),
        ),
      ],
    );
  }
}

class _ForgotPasswordDialog extends StatefulWidget {
  const _ForgotPasswordDialog({required this.onSubmit});

  final Future<String> Function({required String emailOrUsername}) onSubmit;

  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _value = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final message = await widget.onSubmit(
        emailOrUsername: _value.text.trim(),
      );
      if (mounted) Navigator.of(context).pop(message);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Şifremi Unuttum'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ProfileTextField(
              controller: _value,
              label: 'E-posta veya kullanıcı adı',
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Bu alan zorunlu.'
                  : null,
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: TextStyle(
                  color: ProfileScreenColors.primary(context),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(_busy ? 'Gönderiliyor' : 'Bağlantı Gönder'),
        ),
      ],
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
                  color: ProfileScreenColors.primary(
                    context,
                  ).withValues(alpha: pulse * .22),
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
          splashColor: ProfileScreenColors.primary(
            context,
          ).withValues(alpha: .18),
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
    return Column(
      children: [
        ProfileListPanel(
          title: 'Son Favoriler',
          badge: '${favorites.length}',
          icon: Icons.favorite_border_rounded,
          emptyText: 'Favori mekan bulunamadı.',
          child: favorites.isEmpty
              ? null
              : Column(
                  children: [
                    for (final place in favorites.take(3))
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          place.name,
                          style: TextStyle(
                            color: ProfileScreenColors.text(context),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        subtitle: Text(
                          place.address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: ProfileScreenColors.muted(context),
                            fontSize: 12,
                          ),
                        ),
                        trailing: ProfileBadge(text: '★ ${place.ratingText}'),
                        onTap: () => openDetail(context, place),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 12),
        ProfileListPanel(
          title: 'Yorum Geçmişi',
          badge: '${reviews.length}',
          icon: Icons.message_outlined,
          emptyText: 'Yorum geçmişi bulunamadı.',
          child: reviews.isEmpty
              ? null
              : Column(
                  children: [
                    for (final review in reviews.take(3))
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          review.placeName.isEmpty
                              ? 'Mekan #${review.placeId}'
                              : review.placeName,
                          style: TextStyle(
                            color: ProfileScreenColors.text(context),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        subtitle: Text(
                          review.text,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: ProfileScreenColors.muted(context),
                            fontSize: 12,
                          ),
                        ),
                        trailing: ProfileBadge(text: '★ ${review.score}'),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class ProfileListPanel extends StatelessWidget {
  const ProfileListPanel({
    super.key,
    required this.title,
    required this.badge,
    required this.icon,
    required this.emptyText,
    this.child,
  });

  final String title;
  final String badge;
  final IconData icon;
  final String emptyText;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ProfileHoverCard(
      padding: const EdgeInsets.all(16),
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
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
              ProfileBadge(text: '≡ $badge'),
            ],
          ),
          const SizedBox(height: 12),
          if (child != null)
            child!
          else
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: ProfileScreenColors.iconSurface(context),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: ProfileScreenColors.border(context),
                      width: .5,
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: const Color(0xFF767B8E),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    emptyText,
                    style: TextStyle(
                      color: ProfileScreenColors.muted(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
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
      child: AnimatedBuilder(
        animation: _value,
        builder: (context, _) => Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${_value.value}',
              style: TextStyle(
                color: ProfileScreenColors.text(context),
                fontWeight: FontWeight.w500,
                fontSize: 22,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.label,
              style: TextStyle(
                color: ProfileScreenColors.muted(context),
                fontWeight: FontWeight.w500,
                fontSize: 11,
              ),
            ),
          ],
        ),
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Görünüm Modu',
            style: TextStyle(
              color: ProfileScreenColors.text(context),
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          ProfileThemeModeControl(mode: mode, onChanged: onChanged),
        ],
      ),
    );
  }
}

class DeviceCapabilitiesCard extends StatefulWidget {
  const DeviceCapabilitiesCard({super.key});

  @override
  State<DeviceCapabilitiesCard> createState() => _DeviceCapabilitiesCardState();
}

class _DeviceCapabilitiesCardState extends State<DeviceCapabilitiesCard> {
  final ImagePicker _picker = ImagePicker();
  final stt.SpeechToText _speech = stt.SpeechToText();
  StreamSubscription<AccelerometerEvent>? _accelerometerSub;
  AccelerometerEvent? _latestEvent;
  XFile? _capturedPhoto;
  Uint8List? _photoBytes;
  String _speechText = 'Mikrofon testi bekleniyor.';
  bool _listening = false;
  bool _speechReady = false;

  @override
  void initState() {
    super.initState();
    _accelerometerSub = accelerometerEventStream().listen((event) {
      if (!mounted) return;
      setState(() => _latestEvent = event);
    });
  }

  @override
  void dispose() {
    _accelerometerSub?.cancel();
    _speech.stop();
    super.dispose();
  }

  Future<void> _capturePhoto() async {
    try {
      final photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
      );
      if (photo == null || !mounted) return;
      final bytes = await photo.readAsBytes();
      setState(() {
        _capturedPhoto = photo;
        _photoBytes = bytes;
      });
    } catch (error) {
      if (mounted) {
        _speechText = 'Kamera açılamadı: $error';
      }
    }
  }

  Future<void> _toggleSpeech() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }

    if (!_speechReady) {
      _speechReady = await _speech.initialize(
        onStatus: (status) {
          if (!mounted) return;
          setState(() => _listening = status == 'listening');
        },
        onError: (error) {
          if (!mounted) return;
          setState(() {
            _listening = false;
            _speechText = 'Mikrofon hatası: ${error.errorMsg}';
          });
        },
      );
    }
    if (!_speechReady || !mounted) {
      setState(() {
        _speechText = 'Mikrofon izni veya tanıma servisi hazır değil.';
      });
      return;
    }

    setState(() {
      _listening = true;
      _speechText = 'Dinleniyor...';
    });
    await _speech.listen(
      // Uses the package's current API; newer versions expose these via options.
      localeId: 'tr_TR',
      listenMode: stt.ListenMode.confirmation,
      onResult: (result) {
        if (!mounted) return;
        setState(() {
          _speechText = result.recognizedWords.isEmpty
              ? 'Ses algılandı ama metin çıkmadı.'
              : result.recognizedWords;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final event = _latestEvent;
    final sensorText = event == null
        ? 'Sensör verisi bekleniyor'
        : 'x:${event.x.toStringAsFixed(1)}  y:${event.y.toStringAsFixed(1)}  z:${event.z.toStringAsFixed(1)}';

    return ProfileHoverCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cihaz Yetenekleri',
            style: TextStyle(
              color: ProfileScreenColors.text(context),
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Kamera, mikrofon ve sensör entegrasyonu aktif.',
            style: TextStyle(
              color: ProfileScreenColors.muted(context),
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _capturePhoto,
                  style: FilledButton.styleFrom(
                    backgroundColor: kProfileAccent,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  icon: const Icon(Icons.photo_camera_outlined, size: 18),
                  label: const Text('Kamera Testi'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _toggleSpeech,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ProfileScreenColors.text(context),
                    side: BorderSide(
                      color: ProfileScreenColors.border(context),
                      width: .5,
                    ),
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  icon: Icon(_listening ? Icons.mic : Icons.mic_none_outlined),
                  label: Text(_listening ? 'Dinleniyor' : 'Mikrofon Testi'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ProfileScreenColors.card(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: ProfileScreenColors.border(context),
                width: .5,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: ProfileScreenColors.successSurface(context),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    Icons.sensors_outlined,
                    color: kProfileAccent,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sensör Akışı',
                        style: TextStyle(
                          color: ProfileScreenColors.text(context),
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        sensorText,
                        style: TextStyle(
                          color: ProfileScreenColors.muted(context),
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ProfileBadge(text: 'Bekliyor'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (_photoBytes != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.memory(
                _photoBytes!,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            )
          else
            ProfileDashedPlaceholder(
              height: 116,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.no_photography_outlined,
                    color: ProfileScreenColors.tertiary(context),
                    size: 20,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Kamera ile çekilen fotoğraf burada görünecek.',
                    style: TextStyle(
                      color: ProfileScreenColors.muted(context),
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Text(
            _capturedPhoto == null
                ? _speechText
                : 'Son kamera çekimi hazır. Mikrofon sonucu: $_speechText',
            style: TextStyle(
              color: ProfileScreenColors.muted(context),
              fontWeight: FontWeight.w500,
              fontSize: 12,
              height: 1.35,
            ),
          ),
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
      height: 42,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: ProfileScreenColors.badge(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ProfileScreenColors.border(context),
          width: .5,
        ),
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
                    color: kProfileAccent,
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
                                    ? Colors.white
                                    : ProfileScreenColors.muted(context),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                item.$3,
                                style: TextStyle(
                                  color: item.$1 == mode
                                      ? Colors.white
                                      : ProfileScreenColors.muted(context),
                                  fontWeight: FontWeight.w600,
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

class ProfileDashedPlaceholder extends StatelessWidget {
  const ProfileDashedPlaceholder({
    super.key,
    required this.child,
    required this.height,
  });

  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedRoundedRectPainter(
        color: ProfileScreenColors.border(context),
      ),
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Colors.transparent,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: child,
      ),
    );
  }
}

class _DashedRoundedRectPainter extends CustomPainter {
  const _DashedRoundedRectPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(10),
    );
    final path = Path()..addRRect(rect);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    const dashWidth = 7.0;
    const dashSpace = 5.0;
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = math.min(distance + dashWidth, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedRectPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class ProfileSystemInfoCard extends StatelessWidget {
  const ProfileSystemInfoCard({
    super.key,
    required this.avgRating,
    required this.apiBaseUrl,
    required this.fcmToken,
  });

  final double avgRating;
  final String apiBaseUrl;
  final String? fcmToken;

  @override
  Widget build(BuildContext context) {
    return ProfileHoverCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ProfileSystemInfoRow(
            icon: Icons.star_outline_rounded,
            label: 'Ortalama puan',
            value: avgRating == 0 ? '3.9 / 5' : '${avgRating.toStringAsFixed(1)} / 5',
          ),
          _ProfileInfoDivider(),
          ProfileSystemInfoRow(
            icon: Icons.api_rounded,
            label: 'API',
            value: apiBaseUrl,
          ),
          _ProfileInfoDivider(),
          ProfileSystemInfoRow(
            icon: Icons.notifications_active_outlined,
            label: 'FCM Token',
            value: fcmToken == null
                ? 'google-services.json / GoogleService-Info.plist gerekli.'
                : fcmToken!,
            valueColor: kProfileAccent,
          ),
          _ProfileInfoDivider(),
          const ProfileSystemInfoRow(
            icon: Icons.notifications_none_rounded,
            label: 'Bildirimler',
            value: 'FCM push ve cihaz içi kritik eşik bildirimleri aktif.',
          ),
        ],
      ),
    );
  }
}

class _ProfileInfoDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Divider(
        height: 1,
        thickness: .5,
        color: ProfileScreenColors.border(context),
      ),
    );
  }
}

class ProfileSystemInfoRow extends StatelessWidget {
  const ProfileSystemInfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFDDF2E3),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, color: kProfileAccent, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: ProfileScreenColors.muted(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: valueColor ?? ProfileScreenColors.text(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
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
                  color: const Color(0xFFDDF2E3),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  widget.icon,
                  color: kProfileAccent,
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
                        color: ProfileScreenColors.text(context),
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.value,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ProfileScreenColors.muted(context),
                        fontWeight: FontWeight.w500,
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
        border: Border.all(
          color: ProfileScreenColors.badgeBorder(context),
          width: .5,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: ProfileScreenColors.primary(context),
          fontWeight: FontWeight.w600,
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
        transform: Matrix4.translationValues(0, _hovered ? -1 : 0, 0),
        padding: widget.padding,
        decoration: BoxDecoration(
          color: ProfileScreenColors.card(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: ProfileScreenColors.border(context),
            width: .5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _hovered ? .05 : .02),
              blurRadius: _hovered ? 16 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}
