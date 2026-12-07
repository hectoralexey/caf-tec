import 'package:flutter/material.dart';

/// Pantalla de perfil del usuario de Cafetería Tec.
class PerfilScreen extends StatefulWidget {
  final String nombreUsuario;

  const PerfilScreen({super.key, required this.nombreUsuario});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  static const Color _azulTec = Color(0xFF1B3B5B);
  static const Color _fondo = Color(0xFFF5F7FA);

  bool _notificaciones = true;
  String _metodoPago = 'Saldo Tec';

  static const List<String> _metodosPago = ['Saldo Tec', 'Efectivo al recoger'];

  String get _inicial {
    final nombre = widget.nombreUsuario.trim();
    return nombre.isEmpty ? '?' : nombre[0].toUpperCase();
  }

  Future<void> _cerrarSesion() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Seguro que quieres cerrar tu sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cerrar sesión', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmar == true && mounted) {
      // Regresa a la primera pantalla (Login) limpiando toda la ruta
      Navigator.popUntil(context, (route) => route.isFirst);
    }
  }

  Future<void> _elegirMetodoPago() async {
    final elegido = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Método de pago preferido',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            for (final metodo in _metodosPago)
              ListTile(
                title: Text(metodo),
                trailing: metodo == _metodoPago
                    ? const Icon(Icons.check, color: _azulTec)
                    : null,
                onTap: () => Navigator.pop(ctx, metodo),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (elegido != null) {
      setState(() => _metodoPago = elegido);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _fondo,
      appBar: AppBar(
        backgroundColor: _azulTec,
        elevation: 0,
        scrolledUnderElevation: 1,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Mi Perfil (VERSIÓN NUEVA)',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  _buildEncabezado(),
                  const SizedBox(height: 25),
                  _buildOpciones(),
                  const SizedBox(height: 30),
                  _buildBotonCerrarSesion(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEncabezado() {
    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: _azulTec,
          child: Text(
            _inicial,
            style: const TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          widget.nombreUsuario,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Estudiante - Cafetería Tec',
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildOpciones() {
    return Card(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: Column(
        children: [
          ListTile(
            leading: Icon(Icons.school, color: Colors.blue.shade800),
            title: const Text('Tipo de cuenta'),
            subtitle: const Text('Estudiante Regular'),
          ),
          const Divider(height: 1),
          ListTile(
            leading: Icon(Icons.payment, color: Colors.green.shade700),
            title: const Text('Método de pago preferido'),
            subtitle: Text(_metodoPago),
            trailing: const Icon(Icons.chevron_right),
            onTap: _elegirMetodoPago,
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: Icon(Icons.notifications, color: Colors.orange.shade800),
            title: const Text('Notificaciones de pedidos'),
            subtitle: Text(_notificaciones ? 'Activadas' : 'Desactivadas'),
            value: _notificaciones,
            activeColor: _azulTec,
            onChanged: (valor) => setState(() => _notificaciones = valor),
          ),
        ],
      ),
    );
  }

  Widget _buildBotonCerrarSesion() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.red),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        icon: const Icon(Icons.logout, color: Colors.red),
        label: const Text(
          'Cerrar Sesión',
          style: TextStyle(
            fontSize: 16,
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
        onPressed: _cerrarSesion,
      ),
    );
  }
}