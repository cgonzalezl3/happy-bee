import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../models/brushing_session.dart';
import '../services/brushing_service.dart';
import '../services/evidence_service.dart';
import '../theme/app_theme.dart';
import '../widgets/error_banner.dart';
import '../widgets/primary_button.dart';

class CameraEvidenceScreen extends StatefulWidget {
  const CameraEvidenceScreen({
    super.key,
    required this.sesion,
    this.brushingService,
    this.evidenceService,
  });

  final BrushingSession sesion;
  final BrushingService? brushingService;
  final EvidenceService? evidenceService;

  @override
  State<CameraEvidenceScreen> createState() => _CameraEvidenceScreenState();
}

class _CameraEvidenceScreenState extends State<CameraEvidenceScreen> {
  late BrushingSession _sesion = widget.sesion;
  CameraController? _controlador;
  bool _inicializando = true;
  bool _procesando = false;
  String? _error;

  BrushingService get _brushing =>
      widget.brushingService ?? BrushingService.instance;
  EvidenceService get _evidencia =>
      widget.evidenceService ?? EvidenceService.instance;

  @override
  void initState() {
    super.initState();
    _inicializarCamara();
  }

  Future<void> _inicializarCamara() async {
    try {
      final camaras = await availableCameras();
      if (camaras.isEmpty) {
        throw const BrushingSessionException(
          'No encontramos una cámara disponible.',
        );
      }

      CameraDescription seleccionada = camaras.first;
      for (final camara in camaras) {
        if (camara.lensDirection == CameraLensDirection.front) {
          seleccionada = camara;
          break;
        }
      }

      final controlador = CameraController(
        seleccionada,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      _controlador = controlador;
      await controlador.initialize();
      if (!mounted) {
        await controlador.dispose();
        return;
      }
      setState(() => _inicializando = false);
    } catch (_) {
      await _registrarError(
        MotivoEvidencia.errorCamara,
        'No pudimos iniciar la cámara. Puedes continuar sin evidencia.',
      );
    }
  }

  Future<void> _capturar() async {
    final controlador = _controlador;
    if (_procesando ||
        controlador == null ||
        !controlador.value.isInitialized) {
      return;
    }

    setState(() {
      _procesando = true;
      _error = null;
    });

    try {
      final actual = await _brushing.obtenerSesion(_sesion.id);
      if (!actual.puedeCapturar) {
        throw const BrushingSessionException(
          'La sesión ya no admite una nueva evidencia.',
        );
      }
      _sesion = actual;

      final XFile fotografia;
      try {
        fotografia = await controlador.takePicture();
      } catch (_) {
        throw const _CameraCaptureException();
      }

      final actualizada = await _evidencia.subirEvidencia(actual, fotografia);
      if (!mounted) return;
      Navigator.of(context).pop(actualizada);
      return;
    } on _CameraCaptureException {
      await _registrarError(
        MotivoEvidencia.errorCamara,
        'No pudimos tomar la fotografía. Puedes continuar sin evidencia.',
      );
    } on BrushingSessionException catch (e) {
      await _registrarError(MotivoEvidencia.errorSubida, e.mensaje);
    } catch (_) {
      await _registrarError(
        MotivoEvidencia.errorSubida,
        'No pudimos confirmar la evidencia. Revisa tu conexión o continúa sin fotografía.',
      );
    } finally {
      if (mounted) setState(() => _procesando = false);
    }
  }

  Future<void> _omitir() async {
    if (_procesando) return;
    if (_sesion.estadoEvidencia == EstadoEvidencia.noObtenida) {
      Navigator.of(context).pop(_sesion);
      return;
    }
    setState(() => _procesando = true);
    try {
      final actualizada = await _brushing.marcarSinEvidencia(
        _sesion,
        MotivoEvidencia.omitida,
      );
      if (!mounted) return;
      Navigator.of(context).pop(actualizada);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'No pudimos confirmar la omisión. Si vuelves atrás, podrás finalizar la sesión sin evidencia.',
        );
      }
    } finally {
      if (mounted) setState(() => _procesando = false);
    }
  }

  Future<void> _registrarError(String motivo, String mensaje) async {
    try {
      _sesion = await _brushing.marcarSinEvidencia(_sesion, motivo);
    } catch (_) {
      // La finalización también convierte una evidencia pendiente en omitida.
    }
    if (!mounted) return;
    setState(() {
      _inicializando = false;
      _error = mensaje;
    });
  }

  @override
  void dispose() {
    final controlador = _controlador;
    _controlador = null;
    controlador?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controlador = _controlador;
    final lista = controlador != null && controlador.value.isInitialized;

    return Scaffold(
      appBar: AppBar(title: const Text('Momento de la foto')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: Colors.black,
                child: _inicializando
                    ? const Center(child: CircularProgressIndicator())
                    : lista
                    ? Center(child: CameraPreview(controlador))
                    : const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'La cámara no está disponible.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white, fontSize: 17),
                          ),
                        ),
                      ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: AppColors.cream,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Toma una fotografía real del cepillado. No se abrirá la galería ni se tomará una foto automática.',
                    textAlign: TextAlign.center,
                    style: TextStyle(height: 1.35),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 14),
                    ErrorBanner(message: _error!),
                  ],
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Tomar y guardar foto',
                    icon: Icons.photo_camera_rounded,
                    loading: _procesando,
                    onPressed: lista && !_procesando && _error == null
                        ? _capturar
                        : null,
                  ),
                  TextButton.icon(
                    onPressed: _procesando ? null : _omitir,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('Continuar sin foto'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CameraCaptureException implements Exception {
  const _CameraCaptureException();
}
