import 'package:flutter/material.dart';

import '../models/perfil_infantil.dart';
import '../services/child_service.dart';
import '../theme/app_theme.dart';
import 'child_form_screen.dart';
import 'child_profile_screen.dart';

class ChildrenScreen extends StatefulWidget {
  const ChildrenScreen({super.key});

  @override
  State<ChildrenScreen> createState() => _ChildrenScreenState();
}

class _ChildrenScreenState extends State<ChildrenScreen> {
  late Stream<List<PerfilInfantil>> _perfilesStream;

  @override
  void initState() {
    super.initState();
    _cargarStream();
  }

  void _cargarStream() {
    _perfilesStream = ChildService.instance.perfilesDelApoderadoActual();
  }

  void _recargar() {
    setState(_cargarStream);
  }

  Future<void> _crearPerfil() async {
    final creado = await Navigator.of(context).push<PerfilInfantil>(
      MaterialPageRoute(builder: (_) => const ChildFormScreen()),
    );

    if (creado == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Perfil de ${creado.nombre} creado correctamente.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Perfiles infantiles')),
      body: SafeArea(
        child: StreamBuilder<List<PerfilInfantil>>(
          stream: _perfilesStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _ErrorState(onRetry: _recargar);
            }

            final perfiles = snapshot.data ?? [];
            if (perfiles.isEmpty) {
              return _EmptyState(onCreate: _crearPerfil);
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
              itemCount: perfiles.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tus perfiles asociados',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Solo puedes consultar y modificar los perfiles que pertenecen a tu cuenta.',
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.35,
                            color: AppColors.ink.withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final perfil = perfiles[index - 1];
                return _ChildCard(
                  perfil: perfil,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ChildProfileScreen(perfil: perfil),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _crearPerfil,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Agregar perfil'),
      ),
    );
  }
}

class _ChildCard extends StatelessWidget {
  const _ChildCard({required this.perfil, required this.onTap});

  final PerfilInfantil perfil;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final inicial = perfil.nombre.trim().isEmpty
        ? '?'
        : perfil.nombre.trim().characters.first.toUpperCase();

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.outline),
          ),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: const BoxDecoration(
                  color: AppColors.softYellow,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  inicial,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppColors.honeyDark,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      perfil.nombreCompleto,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${perfil.edadActual} años · ${perfil.sexo}',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.ink.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Nacimiento: ${perfil.fechaNacimientoFormateada}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.ink.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 17,
                color: AppColors.ink.withValues(alpha: 0.3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 28, 28, 96),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppColors.softYellow,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: const Icon(
                  Icons.family_restroom_rounded,
                  size: 46,
                  color: AppColors.honeyDark,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Aún no tienes perfiles infantiles',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Crea el primer perfil desde tu cuenta de apoderado. No necesitas registrar un correo para el niño.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: AppColors.ink.withValues(alpha: 0.65),
                ),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Agregar perfil'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            children: [
              Icon(
                Icons.cloud_off_rounded,
                size: 54,
                color: Colors.red.shade600,
              ),
              const SizedBox(height: 16),
              const Text(
                'No pudimos cargar los perfiles',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Revisa tu conexión e inténtalo nuevamente.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.ink.withValues(alpha: 0.65),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
