import 'package:flutter/material.dart';

import '../models/brushing_session.dart';
import '../models/perfil_infantil.dart';
import '../services/brushing_service.dart';
import '../services/camera_access_service.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_header.dart';
import '../widgets/error_banner.dart';
import '../widgets/primary_button.dart';
import 'brushing_guide_screen.dart';

class BrushingIntroScreen extends StatefulWidget {
  const BrushingIntroScreen({
    super.key,
    required this.perfil,
    this.brushingService,
    this.cameraAccessService,
  });

  final PerfilInfantil perfil;
  final BrushingService? brushingService;
  final CameraAccessService? cameraAccessService;

  @override
  State<BrushingIntroScreen> createState() => _BrushingIntroScreenState();
}

class _BrushingIntroScreenState extends State<BrushingIntroScreen> {
  bool _iniciando = false;
  String? _error;

  BrushingService get _brushing =>
      widget.brushingService ?? BrushingService.instance;
  CameraAccessService get _camara =>
      widget.cameraAccessService ?? const CameraAccessService();

  Future<void> _comenzar() async {
    if (_iniciando) return;
    setState(() {
      _iniciando = true;
      _error = null;
    });

    try {
      final activa = await _brushing.sesionActivaPara(widget.perfil.id);
      var permisoConcedido =
          activa?.estadoEvidencia == EstadoEvidencia.pendiente;

      if (activa == null) {
        final permiso = await _camara.solicitarPermiso();
        permisoConcedido = permiso == ResultadoPermisoCamara.concedido;
      }

      final sesion = await _brushing.iniciar(
        perfil: widget.perfil,
        permisoCamaraConcedido: permisoConcedido,
      );
      if (!mounted) return;

      final resultado = await Navigator.of(context).push<BrushingSession>(
        MaterialPageRoute<BrushingSession>(
          builder: (_) => BrushingGuideScreen(sesion: sesion),
        ),
      );
      if (!mounted || resultado == null) return;
      Navigator.of(context).pop(resultado);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'No pudimos iniciar el cepillado. Revisa tu conexión e inténtalo nuevamente.',
        );
      }
    } finally {
      if (mounted) setState(() => _iniciando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Preparar cepillado')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthHeader(
                    title: 'Cepillado de ${widget.perfil.nombre}',
                    subtitle:
                        'La guía dura aproximadamente dos minutos e incluye instrucciones visuales por zonas.',
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.softYellow,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.photo_camera_rounded),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Evidencia durante el cepillado',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Con tu autorización, la aplicación solicitará acceso a la cámara y presentará un momento de foto en un punto aleatorio de la sesión activa.',
                          style: TextStyle(height: 1.4),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'El niño decidirá cuándo presionar el botón de captura. No se tomarán fotos ocultas ni se usarán imágenes de la galería.',
                          style: TextStyle(height: 1.4),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Si no das el permiso o la cámara falla, puedes completar igualmente el cepillado y la sesión se guardará sin evidencia.',
                          style: TextStyle(height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 20),
                    ErrorBanner(message: _error!),
                  ],
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Entiendo y continuar',
                    icon: Icons.play_arrow_rounded,
                    loading: _iniciando,
                    onPressed: _iniciando ? null : _comenzar,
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
