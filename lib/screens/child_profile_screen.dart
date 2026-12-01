import 'package:flutter/material.dart';

import '../models/brushing_session.dart';
import '../models/perfil_infantil.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_button.dart';
import 'brushing_intro_screen.dart';
import 'child_form_screen.dart';

class ChildProfileScreen extends StatefulWidget {
  const ChildProfileScreen({super.key, required this.perfil});

  final PerfilInfantil perfil;

  @override
  State<ChildProfileScreen> createState() => _ChildProfileScreenState();
}

class _ChildProfileScreenState extends State<ChildProfileScreen> {
  late PerfilInfantil _perfil = widget.perfil;

  Future<void> _iniciarCepillado() async {
    final resultado = await Navigator.of(context).push<BrushingSession>(
      MaterialPageRoute<BrushingSession>(
        builder: (_) => BrushingIntroScreen(perfil: _perfil),
      ),
    );

    if (resultado == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sesión de cepillado guardada correctamente.'),
      ),
    );
  }

  Future<void> _editar() async {
    final actualizado = await Navigator.of(context).push<PerfilInfantil>(
      MaterialPageRoute(builder: (_) => ChildFormScreen(perfil: _perfil)),
    );

    if (actualizado == null || !mounted) return;
    setState(() => _perfil = actualizado);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Perfil infantil actualizado.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inicial = _perfil.nombre.trim().isEmpty
        ? '?'
        : _perfil.nombre.trim().characters.first.toUpperCase();

    return Scaffold(
      appBar: AppBar(
        title: Text('Datos de ${_perfil.nombre}'),
        actions: [
          IconButton(
            tooltip: 'Editar perfil',
            onPressed: _editar,
            icon: const Icon(Icons.edit_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 92,
                    height: 92,
                    decoration: const BoxDecoration(
                      color: AppColors.softYellow,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      inicial,
                      style: const TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        color: AppColors.honeyDark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _perfil.nombreCompleto,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.softYellow,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Perfil infantil',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.honeyDark,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Datos del perfil',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _InfoRow(
                          icon: Icons.cake_rounded,
                          label: 'Fecha de nacimiento',
                          value: _perfil.fechaNacimientoFormateada,
                        ),
                        _InfoRow(
                          icon: Icons.numbers_rounded,
                          label: 'Edad',
                          value: '${_perfil.edadActual} años',
                        ),
                        _InfoRow(
                          icon: Icons.wc_rounded,
                          label: 'Sexo',
                          value: _perfil.sexo,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Iniciar cepillado',
                    icon: Icons.brush_rounded,
                    onPressed: _iniciarCepillado,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _editar,
                    icon: const Icon(Icons.edit_rounded),
                    label: const Text('Editar perfil'),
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.softYellow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: AppColors.honeyDark),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.ink.withValues(alpha: 0.55),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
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
