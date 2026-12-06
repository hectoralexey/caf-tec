
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'categorias_screen.dart';
import 'registro_screen.dart';

class AppColors {
  static const Color verde = Color(0xFF244C3A);
  static const Color verdeClaro = Color(0xFF426B52);
  static const Color fondo = Color(0xFFF5F3EB);
  static const Color blanco = Colors.white;
  static const Color texto = Color(0xFF202B25);
  static const Color gris = Color(0xFF858D86);
  static const Color borde = Color(0xFFE7EAE3);
  static const Color dorado = Color(0xFFC6A66B);
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController matriculaController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  bool ocultarPassword = true;
  bool cargando = false;

  @override
  void dispose() {
    matriculaController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // ==========================================
  // INICIAR SESIÓN CON SUPABASE
  // ==========================================

  Future<void> _iniciarSesion() async {
    if (cargando) return;

    final matricula = matriculaController.text.trim();
    final password = passwordController.text;

    if (matricula.isEmpty || password.isEmpty) {
      _mostrarMensaje(
        'Ingresa tu matrícula y contraseña.',
      );
      return;
    }

    setState(() {
      cargando = true;
    });

    try {
      debugPrint('CONSULTANDO USUARIO EN SUPABASE...');

      final usuario = await Supabase.instance.client
          .from('usuarios')
          .select('matricula, nombre, rol')
          .eq('matricula', matricula)
          .eq('contrasena', password)
          .maybeSingle();

      debugPrint('RESULTADO SUPABASE: $usuario');

      if (!mounted) return;

      if (usuario == null) {
        _mostrarMensaje(
          'Matrícula o contraseña incorrectas.',
        );
        return;
      }

      final nombre =
          usuario['nombre']?.toString() ?? 'Usuario';

      final rol = usuario['rol']
              ?.toString()
              .trim()
              .toLowerCase() ??
          '';

      if (rol == 'personal' || rol == 'empleado') {
        _mostrarMensaje(
          'No tienes permisos para ingresar como estudiante.',
        );
        return;
      }

      debugPrint('INICIANDO NAVEGACIÓN A CATEGORÍAS...');

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => CategoriasScreen(
            nombreUsuario: nombre,
          ),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('ERROR AL INICIAR SESIÓN: $error');
      debugPrint('$stackTrace');

      if (!mounted) return;

      _mostrarMensaje(
        'No fue posible iniciar sesión. Verifica tu conexión.',
      );
    } finally {
      if (mounted) {
        setState(() {
          cargando = false;
        });
      }
    }
  }

  void _mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.verde,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // ==========================================
  // INTERFAZ PRINCIPAL
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondo,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final ancho = constraints.maxWidth;

            if (ancho >= 850) {
              return _buildDesktop();
            }

            return _buildMobile(ancho);
          },
        ),
      ),
    );
  }

  // ==========================================
  // DISEÑO PARA CELULAR Y TABLET
  // ==========================================

  Widget _buildMobile(double ancho) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: ancho < 360 ? 19 : 25,
          vertical: 30,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 460,
          ),
          child: Column(
            children: [
              const SizedBox(height: 20),
              _buildCoffeeLogo(),
              const SizedBox(height: 24),
              _buildBrandTitle(),
              const SizedBox(height: 35),
              _buildLoginCard(),
              const SizedBox(height: 22),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // DISEÑO PARA COMPUTADORA
  // ==========================================


Widget _buildDesktop() {
  return Row(
    children: [
      Expanded(
        flex: 5,
        child: Container(
          height: double.infinity,
          padding: const EdgeInsets.all(55),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.verde,
                AppColors.verdeClaro,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildDesktopLogo(),

                      const SizedBox(height: 55),

                      const Text(
                        'Tu momento,\ntu sabor,\ntu cafetería.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 43,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1,
                        ),
                      ),

                      const SizedBox(height: 20),

                      Text(
                        'Disfruta de una experiencia práctica y sencilla '
                        'para consultar nuestro menú y realizar tus pedidos.',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.75),
                          fontSize: 16,
                          height: 1.6,
                        ),
                      ),

                      const SizedBox(height: 40),

                      Icon(
                        Icons.local_cafe_rounded,
                        size: 115,
                        color: Colors.white.withOpacity(0.12),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),

      Expanded(
        flex: 5,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(45),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 430,
              ),
              child: Column(
                children: [
                  _buildBrandTitle(),
                  const SizedBox(height: 35),
                  _buildLoginCard(),
                  const SizedBox(height: 25),
                  _buildFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

  // ==========================================
  // LOGOTIPO
  // ==========================================

  Widget _buildCoffeeLogo() {
    return Container(
      width: 85,
      height: 85,
      decoration: BoxDecoration(
        color: AppColors.verde,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.verde.withOpacity(0.20),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Icon(
        Icons.local_cafe_rounded,
        size: 46,
        color: Colors.white,
      ),
    );
  }

  Widget _buildDesktopLogo() {
    return Row(
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.13),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(
            Icons.local_cafe_rounded,
            size: 32,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 15),
        const Text(
          'CAFETERÍA TEC',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 20,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // TITULO
  // ==========================================

  Widget _buildBrandTitle() {
    return Column(
      children: [
        const Text(
          'Cafetería Tec',
          style: TextStyle(
            color: AppColors.verde,
            fontSize: 29,
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'SABOR QUE TE ACOMPAÑA',
          style: TextStyle(
            color: AppColors.gris,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Bienvenido de nuevo',
          style: TextStyle(
            color: AppColors.texto,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 7),
        const Text(
          'Ingresa tus datos para continuar.',
          style: TextStyle(
            color: AppColors.gris,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // TARJETA DE LOGIN
  // ==========================================

  Widget _buildLoginCard() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.borde,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Iniciar sesión',
            style: TextStyle(
              color: AppColors.texto,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Utiliza tu matrícula institucional.',
            style: TextStyle(
              color: AppColors.gris,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 27),

          _buildLabel('Matrícula'),

          const SizedBox(height: 9),

          TextField(
            controller: matriculaController,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
            decoration: _inputDecoration(
              hint: 'Ingresa tu matrícula',
              icon: Icons.badge_outlined,
            ),
          ),

          const SizedBox(height: 21),

          _buildLabel('Contraseña'),

          const SizedBox(height: 9),

          TextField(
            controller: passwordController,
            obscureText: ocultarPassword,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _iniciarSesion(),
            decoration: _inputDecoration(
              hint: 'Ingresa tu contraseña',
              icon: Icons.lock_outline_rounded,
              suffix: IconButton(
                onPressed: () {
                  setState(() {
                    ocultarPassword = !ocultarPassword;
                  });
                },
                icon: Icon(
                  ocultarPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.gris,
                  size: 20,
                ),
              ),
            ),
          ),

          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: cargando ? null : _iniciarSesion,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.verde,
                foregroundColor: Colors.white,
                elevation: 0,
                disabledBackgroundColor:
                    AppColors.verde.withOpacity(0.6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: cargando
                  ? const SizedBox(
                      width: 23,
                      height: 23,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Ingresar',
                          style: TextStyle(
                            fontSize: 15,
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

          const SizedBox(height: 22),

          Row(
            children: [
              Expanded(
                child: Container(
                  height: 1,
                  color: AppColors.borde,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  '¿AÚN NO TIENES CUENTA?',
                  style: TextStyle(
                    color: AppColors.gris,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  height: 1,
                  color: AppColors.borde,
                ),
              ),
            ],
          ),

          const SizedBox(height: 17),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RegistroScreen(),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.verde,
                side: const BorderSide(
                  color: AppColors.verde,
                  width: 1.2,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Crear una cuenta',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // CAMPOS
  // ==========================================

  Widget _buildLabel(String texto) {
    return Text(
      texto,
      style: const TextStyle(
        color: AppColors.texto,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFFB2B8B2),
        fontSize: 12,
      ),
      prefixIcon: Icon(
        icon,
        color: AppColors.verdeClaro,
        size: 20,
      ),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFFAFBF8),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: AppColors.borde,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: AppColors.borde,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: AppColors.verde,
          width: 1.5,
        ),
      ),
    );
  }

  // ==========================================
  // PIE DE PÁGINA
  // ==========================================

  Widget _buildFooter() {
    return Column(
      children: [
        const Text(
          'CAFETERÍA TEC',
          style: TextStyle(
            color: AppColors.verde,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 7),
        const Text(
          'Calidad y sabor en cada momento.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.gris,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          '© 2026 Cafetería Tec',
          style: TextStyle(
            color: AppColors.gris,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}