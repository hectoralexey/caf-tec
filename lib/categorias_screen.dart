
import 'package:flutter/material.dart';

import 'productos_screen.dart';
import 'carrito_screen.dart';
import 'pedidos_screen.dart';
import 'perfil_screen.dart';

class CategoriasScreen extends StatelessWidget {
  final String nombreUsuario;

  const CategoriasScreen({
    super.key,
    required this.nombreUsuario,
  });

  static const Color verde = Color(0xFF244C3A);
  static const Color verdeClaro = Color(0xFF426B52);
  static const Color fondo = Color(0xFFF5F3EB);
  static const Color texto = Color(0xFF202B25);
  static const Color gris = Color(0xFF858D86);
  static const Color dorado = Color(0xFFC6A66B);

  final List<Map<String, dynamic>> categorias = const [
    {
      'nombre': 'Desayunos',
      'descripcion': 'Comienza bien tu día',
      'icono': Icons.free_breakfast_rounded,
      'color': Color(0xFFE8B66B),
      'etiqueta': 'Mañanas',
    },
    {
      'nombre': 'Comidas',
      'descripcion': 'Disfruta algo delicioso',
      'icono': Icons.restaurant_rounded,
      'color': Color(0xFFC97862),
      'etiqueta': 'Favoritos',
    },
    {
      'nombre': 'Bebidas',
      'descripcion': 'Refresca tu momento',
      'icono': Icons.local_cafe_rounded,
      'color': Color(0xFF739B8A),
      'etiqueta': 'Para disfrutar',
    },
    {
      'nombre': 'Snacks',
      'descripcion': 'Algo ligero y práctico',
      'icono': Icons.fastfood_rounded,
      'color': Color(0xFF9AAB75),
      'etiqueta': 'Antojitos',
    },
    {
      'nombre': 'Postres',
      'descripcion': 'Un toque dulce para ti',
      'icono': Icons.cake_rounded,
      'color': Color(0xFFB18AAB),
      'etiqueta': 'Dulces',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final ancho = constraints.maxWidth;

            final columnas = ancho >= 950
                ? 3
                : ancho >= 600
                    ? 2
                    : 2;

            final aspectRatio = ancho < 360 ? 1.05 : 1.25;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1150),
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: ancho < 400 ? 18 : 28,
                    vertical: 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildWelcomeSection(context),
                      const SizedBox(height: 28),
                      _buildPromoCard(context),
                      const SizedBox(height: 32),
                      _buildSectionTitle(),
                      const SizedBox(height: 16),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: categorias.length,
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columnas,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: aspectRatio,
                        ),
                        itemBuilder: (context, index) {
                          final categoria = categorias[index];

                          return _buildCategoryCard(
                            context,
                            categoria,
                          );
                        },
                      ),
                      const SizedBox(height: 28),
                      _buildFooter(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(context),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: 76,
      automaticallyImplyLeading: false,
      titleSpacing: 20,
      title: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: verde,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: verde.withOpacity(0.18),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.local_cafe_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cafetería Tec',
                style: TextStyle(
                  color: verde,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                'SABOR QUE TE ACOMPAÑA',
                style: TextStyle(
                  color: gris,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Mi carrito',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CarritoScreen(),
              ),
            );
          },
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Icons.shopping_bag_outlined,
                color: verde,
                size: 26,
              ),
              Positioned(
                right: -3,
                top: -3,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: dorado,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
      ],
    );
  }

  Widget _buildWelcomeSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: verde.withOpacity(0.08),
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.waving_hand_rounded,
                color: dorado,
                size: 15,
              ),
              SizedBox(width: 7),
              Text(
                'BIENVENIDO A TU CAFETERÍA',
                style: TextStyle(
                  color: verde,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 17),
        Text(
          '¡Hola, $nombreUsuario!',
          style: TextStyle(
            fontSize: MediaQuery.of(context).size.width < 400 ? 27 : 33,
            fontWeight: FontWeight.w900,
            color: texto,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 7),
        const Text(
          '¿Qué se te antoja disfrutar hoy?',
          style: TextStyle(
            fontSize: 15,
            color: gris,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildPromoCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [verde, verdeClaro],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: verde.withOpacity(0.20),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.13),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'TU MOMENTO FAVORITO',
                    style: TextStyle(
                      color: Color(0xFFE7D4AD),
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                const Text(
                  'Haz una pausa,\ndisfruta tu día.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  'Encuentra algo delicioso en nuestro menú.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.75),
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 85,
            height: 85,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.10),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.16),
                width: 1,
              ),
            ),
            child: const Icon(
              Icons.local_cafe_rounded,
              size: 49,
              color: Color(0xFFE7D4AD),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Explora nuestro menú',
              style: TextStyle(
                color: texto,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Selecciona una categoría para comenzar',
              style: TextStyle(
                color: gris,
                fontSize: 12,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.grid_view_rounded,
            color: verde,
            size: 19,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryCard(
    BuildContext context,
    Map<String, dynamic> categoria,
  ) {
    final Color color = categoria['color'] as Color;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(21),
      child: InkWell(
        borderRadius: BorderRadius.circular(21),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductosScreen(
                categoria: categoria['nombre'] as String,
                nombreUsuario: nombreUsuario,
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(21),
            border: Border.all(
              color: const Color(0xFFE9ECE6),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.025),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      categoria['icono'] as IconData,
                      color: color,
                      size: 26,
                    ),
                  ),
                  Icon(
                    Icons.arrow_outward_rounded,
                    color: gris.withOpacity(0.7),
                    size: 18,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    categoria['etiqueta'] as String,
                    style: TextStyle(
                      color: color,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    categoria['nombre'] as String,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: texto,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    categoria['descripcion'] as String,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: gris,
                      fontSize: 10,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Center(
      child: Column(
        children: [
          Container(
            width: 35,
            height: 1,
            color: dorado.withOpacity(0.7),
          ),
          const SizedBox(height: 12),
          const Text(
            'CAFETERÍA TEC',
            style: TextStyle(
              color: verde,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Calidad y sabor en cada momento.',
            style: TextStyle(
              color: gris,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: BottomNavigationBar(
          currentIndex: 0,
          backgroundColor: Colors.white,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: verde,
          unselectedItemColor: const Color(0xFF9AA19B),
          selectedFontSize: 11,
          unselectedFontSize: 10,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w800,
          ),
          onTap: (index) {
            if (index == 1) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PedidosScreen(),
                ),
              );
            } else if (index == 2) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PerfilScreen(
                    nombreUsuario: nombreUsuario,
                  ),
                ),
              );
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              activeIcon: Icon(Icons.home_filled),
              label: 'Inicio',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_rounded),
              label: 'Pedidos',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}