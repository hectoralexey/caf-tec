
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'categorias_screen.dart';
import 'registro_screen.dart';

// ======================================================
// IDENTIDAD VISUAL - CAFETERÍA TEC
// ======================================================

class AppColors {
  static const primary = Color(0xFF244C3A);
  static const primaryLight = Color(0xFF426B52);
  static const background = Color(0xFFF5F3EB);
  static const surface = Color(0xFFFFFFFF);
  static const text = Color(0xFF202B25);
  static const secondary = Color(0xFF858D86);
  static const border = Color(0xFFE7EAE3);
  static const error = Color(0xFFB54747);
  static const gold = Color(0xFFC6A66B);
}

// ======================================================
// LOGIN SCREEN
// ======================================================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _matriculaController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _matriculaController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ====================================================
  // NOTIFICACIONES
  // ====================================================

  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline
                  : Icons.check_circle_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor:
            isError ? AppColors.error : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // ====================================================
  // AUTENTICACIÓN
  // ====================================================

  Future<void> _login() async {
    if (_isLoading) return;

    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() => _isLoading = true);

    try {
      final supabase = Supabase.instance.client;

      final matricula = _matriculaController.text.trim();
      final password = _passwordController.text;

      final usuario = await supabase
          .from('usuarios')
          .select('matricula, nombre, rol')
          .eq('matricula', matricula)
          .eq('contrasena', password)
          .maybeSingle();

      if (!mounted) return;

      if (usuario == null) {
        _showMessage(
          'Las credenciales ingresadas no son correctas.',
          isError: true,
        );
        return;
      }

      final nombre =
          (usuario['nombre'] ?? 'Estudiante').toString();

      final rol = (usuario['rol'] ?? 'estudiante')
          .toString()
          .toLowerCase();

      if (rol == 'personal' || rol == 'empleado') {
        _showMessage(
          'El módulo de personal todavía no está disponible.',
          isError: true,
        );
        return;
      }

      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, animation, secondaryAnimation) =>
              CategoriasScreen(
            nombreUsuario: nombre,
          ),
          transitionsBuilder:
              (_, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          transitionDuration:
              const Duration(milliseconds: 350),
        ),
      );
    } on PostgrestException catch (e) {
      debugPrint('Supabase error: ${e.message}');

      _showMessage(
        'No fue posible validar tus credenciales.',
        isError: true,
      );
    } catch (e) {
      debugPrint('Login error: $e');

      _showMessage(
        'Ocurrió un error inesperado.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // ====================================================
  // REGISTRO
  // ====================================================

  void _openRegister() {
    if (_isLoading) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const RegistroScreen(),
      ),
    );
  }

  // ====================================================
  // CONSTRUCTOR PRINCIPAL RESPONSIVE
  // ====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;

            final isDesktop = width >= 850;

            final horizontalPadding = width < 360
                ? 16.0
                : width < 600
                    ? 22.0
                    : 32.0;

            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 1120,
                  ),
                  child: isDesktop
                      ? _buildDesktopLayout()
                      : _buildMobileLayout(width),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ====================================================
  // ESCRITORIO
  // ====================================================

  Widget _buildDesktopLayout() {
    return Container(
      constraints: const BoxConstraints(
        minHeight: 650,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.08),
            blurRadius: 45,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: _buildBrandPanel(),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 55,
                vertical: 45,
              ),
              child: _buildLoginForm(),
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================
  // PANEL INSTITUCIONAL
  // ====================================================

  Widget _buildBrandPanel() {
    return Container(
      padding: const EdgeInsets.all(48),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            Color(0xFF183729),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCoffeeLogo(size: 70),

              const SizedBox(height: 22),

              const Text(
                'CAFETERÍA TEC',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.3,
                ),
              ),

              const SizedBox(height: 7),

              Text(
                'SISTEMA INSTITUCIONAL',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.55),
                  fontSize: 9,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 3,
                color: AppColors.gold,
              ),

              const SizedBox(height: 28),

              const Text(
                'Tu espacio.\nTu sabor.\nTu comunidad.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 39,
                  fontWeight: FontWeight.w800,
                  height: 1.18,
                  letterSpacing: -1.4,
                ),
              ),

              const SizedBox(height: 22),

              Text(
                'Disfruta de una experiencia práctica y sencilla '
                'para consultar nuestro menú y realizar tus pedidos.',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.72),
                  fontSize: 15,
                  height: 1.7,
                ),
              ),

              const SizedBox(height: 35),

              _buildFeature(
                Icons.restaurant_menu_rounded,
                'Explora nuestro menú',
              ),

              const SizedBox(height: 18),

              _buildFeature(
                Icons.shopping_bag_outlined,
                'Consulta tus opciones',
              ),

              const SizedBox(height: 18),

              _buildFeature(
                Icons.account_circle_outlined,
                'Acceso personalizado',
              ),
            ],
          ),

          Text(
            'CAFETERÍA TEC  •  VERSIÓN 1.0',
            style: TextStyle(
              color: Colors.white.withOpacity(0.48),
              fontSize: 9,
              letterSpacing: 1.3,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================
  // LOGOTIPO - TAZA DE CAFÉ
  // ====================================================

  Widget _buildCoffeeLogo({
    double size = 66,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Icon(
        Icons.local_cafe_rounded,
        color: Colors.white,
        size: size * 0.49,
      ),
    );
  }

  Widget _buildFeature(
    IconData icon,
    String text,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.gold,
          size: 20,
        ),
        const SizedBox(width: 13),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ====================================================
  // DISEÑO PARA CELULARES Y TABLETS
  // ====================================================

  Widget _buildMobileLayout(double width) {
    final compact = width < 360;

    final cardPadding = compact ? 19.0 : 25.0;

    return Column(
      children: [
        SizedBox(height: compact ? 8 : 22),

        _buildCoffeeLogo(
          size: compact ? 64 : 76,
        ),

        const SizedBox(height: 18),

        Text(
          'CAFETERÍA TEC',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: compact ? 21 : 24,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.1,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Tu espacio. Tu sabor. Tu comunidad.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.secondary,
            fontSize: 12,
          ),
        ),

        const SizedBox(height: 30),

        Container(
          width: double.infinity,
          constraints: const BoxConstraints(
            maxWidth: 480,
          ),
          padding: EdgeInsets.all(cardPadding),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(23),
            border: Border.all(
              color: AppColors.border,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.06),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: _buildLoginForm(),
        ),

        const SizedBox(height: 25),

        _buildFooter(),
      ],
    );
  }

  // ====================================================
  // FORMULARIO
  // ====================================================

  Widget _buildLoginForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Bienvenido de nuevo',
            style: TextStyle(
              color: AppColors.text,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),

          const SizedBox(height: 9),

          const Text(
            'Ingresa tus credenciales para continuar.',
            style: TextStyle(
              color: AppColors.secondary,
              fontSize: 13,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 30),

          _buildLabel('MATRÍCULA'),

          const SizedBox(height: 9),

          TextFormField(
            controller: _matriculaController,
            textInputAction: TextInputAction.next,
            decoration: _inputDecoration(
              hint: 'Ingresa tu matrícula',
              icon: Icons.badge_outlined,
            ),
            validator: (value) {
              if (value == null ||
                  value.trim().length < 3) {
                return 'Ingresa una matrícula válida.';
              }

              return null;
            },
          ),

          const SizedBox(height: 22),

          _buildLabel('CONTRASEÑA'),

          const SizedBox(height: 9),

          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _login(),
            decoration: _inputDecoration(
              hint: 'Ingresa tu contraseña',
              icon: Icons.lock_outline_rounded,
              suffix: IconButton(
                onPressed: _isLoading
                    ? null
                    : () {
                        setState(() {
                          _obscurePassword =
                              !_obscurePassword;
                        });
                      },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.secondary,
                  size: 20,
                ),
              ),
            ),
            validator: (value) {
              if (value == null ||
                  value.trim().isEmpty) {
                return 'Ingresa tu contraseña.';
              }

              return null;
            },
          ),

          const SizedBox(height: 28),

          _buildLoginButton(),

          const SizedBox(height: 22),

          Row(
            children: const [
              Expanded(
                child: Divider(
                  color: AppColors.border,
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  '¿NUEVO EN CAFETERÍA TEC?',
                  style: TextStyle(
                    color: AppColors.secondary,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              Expanded(
                child: Divider(
                  color: AppColors.border,
                ),
              ),
            ],
          ),

          const SizedBox(height: 19),

          OutlinedButton(
            onPressed: _isLoading ? null : _openRegister,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              backgroundColor: Colors.white,
              side: const BorderSide(
                color: AppColors.border,
              ),
              padding: const EdgeInsets.symmetric(
                vertical: 16,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.person_add_alt_1_rounded,
                  size: 18,
                ),
                SizedBox(width: 9),
                Text(
                  'Crear una cuenta',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================
  // BOTÓN DE ACCESO
  // ====================================================

  Widget _buildLoginButton() {
    return SizedBox(
      height: 54,
      child: FilledButton(
        onPressed: _isLoading ? null : _login,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor:
              AppColors.primaryLight.withOpacity(0.6),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: _isLoading
              ? const SizedBox(
                  key: ValueKey('loading'),
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Row(
                  key: ValueKey('button'),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Iniciar sesión',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(width: 10),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 19,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  // ====================================================
  // ETIQUETAS
  // ====================================================

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.text,
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.1,
      ),
    );
  }

  // ====================================================
  // CAMPOS DE TEXTO
  // ====================================================

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(
        icon,
        color: AppColors.primaryLight,
        size: 20,
      ),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFFAFBF8),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 18,
      ),
      hintStyle: const TextStyle(
        color: Color(0xFFA6ADA6),
        fontSize: 13,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.border,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 1.4,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.error,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.error,
          width: 1.4,
        ),
      ),
    );
  }

  // ====================================================
  // PIE DE PÁGINA
  // ====================================================

  Widget _buildFooter() {
    return const Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.verified_user_outlined,
              color: AppColors.secondary,
              size: 15,
            ),
            SizedBox(width: 7),
            Text(
              'Acceso para nuestra comunidad',
              style: TextStyle(
                color: AppColors.secondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
        SizedBox(height: 14),
        Text(
          'CAFETERÍA TEC  •  SISTEMA INSTITUCIONAL',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.secondary,
            fontSize: 9,
            letterSpacing: 1,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}