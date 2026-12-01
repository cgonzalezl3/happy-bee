import 'dart:async';

import 'package:flutter/material.dart';

import '../models/brushing_session.dart';
import '../models/brushing_stage.dart';
import '../services/brushing_service.dart';
import '../theme/app_theme.dart';
import '../widgets/brushing_visual.dart';
import '../widgets/error_banner.dart';
import '../widgets/primary_button.dart';
import 'camera_evidence_screen.dart';

class BrushingGuideScreen extends StatefulWidget {
  const BrushingGuideScreen({
    super.key,
    required this.sesion,
    this.brushingService,
    this.reloj,
  });

  final BrushingSession sesion;
  final BrushingService? brushingService;
  final DateTime Function()? reloj;

  @override
  State<BrushingGuideScreen> createState() => _BrushingGuideScreenState();
}

class _BrushingGuideScreenState extends State<BrushingGuideScreen> {
  late BrushingSession _sesion = widget.sesion;
  late final Timer _temporizador;
  late int _transcurridos = _calcularTranscurridos();
  bool _trabajando = false;
  String? _error;

  BrushingService get _brushing =>
      widget.brushingService ?? BrushingService.instance;
  DateTime _ahora() => widget.reloj?.call() ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _temporizador = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _actualizarTiempo(),
    );
    if (_sesion.debePresentarCaptura(_transcurridos)) {
      unawaited(_abrirCamara());
    }
  }

  @override
  void dispose() {
    _temporizador.cancel();
    super.dispose();
  }

  int _calcularTranscurridos() {
    final segundos = _ahora().difference(_sesion.fecha).inSeconds;
    if (segundos < 0) return 0;
    return segundos > 120 ? 120 : segundos;
  }

  void _actualizarTiempo() {
    if (!mounted) return;
    setState(() => _transcurridos = _calcularTranscurridos());
    if (_sesion.debePresentarCaptura(_transcurridos) && !_trabajando) {
      unawaited(_abrirCamara());
    }
  }

  Future<void> _abrirCamara() async {
    if (_trabajando || !_sesion.puedeCapturar) return;
    setState(() {
      _trabajando = true;
      _error = null;
    });

    try {
      _sesion = await _brushing.marcarCapturaSolicitada(_sesion);
      if (!mounted) return;

      final resultado = await Navigator.of(context).push<BrushingSession>(
        MaterialPageRoute(
          builder: (_) => CameraEvidenceScreen(sesion: _sesion),
        ),
      );
      if (resultado != null && mounted) {
        setState(() => _sesion = resultado);
      }
    } on BrushingSessionException catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'No pudimos abrir la evidencia. Puedes continuar y finalizar sin fotografía.',
        );
      }
    } finally {
      if (mounted) setState(() => _trabajando = false);
    }
  }

  Future<void> _finalizar() async {
    if (_trabajando || _transcurridos < 120) return;
    setState(() {
      _trabajando = true;
      _error = null;
    });

    try {
      final resultado = await _brushing.finalizar(_sesion);
      if (!mounted) return;
      Navigator.of(context).pop(resultado);
    } on BrushingSessionException catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'No pudimos guardar la finalización. Revisa tu conexión y vuelve a intentarlo con esta misma sesión.',
        );
      }
    } finally {
      if (mounted) setState(() => _trabajando = false);
    }
  }

  String get _tiempoRestante {
    final restante = 120 - _transcurridos;
    final minutos = (restante ~/ 60).toString().padLeft(2, '0');
    final segundos = (restante % 60).toString().padLeft(2, '0');
    return '$minutos:$segundos';
  }

  String get _textoSinEvidencia {
    switch (_sesion.motivoEvidencia) {
      case MotivoEvidencia.permisoDenegado:
        return 'Sesión sin foto: permiso de cámara no concedido.';
      case MotivoEvidencia.errorCamara:
        return 'Sesión sin foto: la cámara no está disponible.';
      case MotivoEvidencia.errorSubida:
        return 'Sesión sin foto: no pudimos confirmar la subida.';
      default:
        return 'La sesión finalizará sin evidencia fotográfica.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final indice = _transcurridos >= 120
        ? BrushingStage.etapas.length - 1
        : _transcurridos ~/ BrushingStage.duracionSegundos;
    final etapa = BrushingStage.etapas[indice];
    final progreso = _transcurridos / BrushingStage.duracionTotalSegundos;
    final mostrarContinuarFoto =
        _sesion.puedeCapturar &&
        _sesion.capturaSolicitadaEn != null &&
        _transcurridos < 120;

    return Scaffold(
      appBar: AppBar(title: const Text('Cepillado en curso')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progreso,
                      minHeight: 12,
                      backgroundColor: AppColors.outline,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'Etapa ${indice + 1} de ${BrushingStage.etapas.length}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      Text(
                        _transcurridos >= 120 ? '00:00' : _tiempoRestante,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: AppColors.honeyDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _transcurridos >= 120 ? '¡Guía completada!' : etapa.titulo,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    etapa.zona,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.honeyDark,
                    ),
                  ),
                  const SizedBox(height: 16),
                  BrushingVisual(etapa: etapa),
                  const SizedBox(height: 16),
                  Text(
                    etapa.instruccion,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.4,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (_sesion.tieneEvidencia)
                    const _EvidenceMessage(
                      icon: Icons.check_circle_rounded,
                      text: 'Fotografía guardada correctamente.',
                      color: Color(0xFF2E7D32),
                    )
                  else if (_sesion.estadoEvidencia ==
                      EstadoEvidencia.noObtenida)
                    _EvidenceMessage(
                      icon: Icons.info_outline_rounded,
                      text: _textoSinEvidencia,
                      color: AppColors.honeyDark,
                    )
                  else if (mostrarContinuarFoto)
                    OutlinedButton.icon(
                      onPressed: _trabajando ? null : _abrirCamara,
                      icon: const Icon(Icons.photo_camera_rounded),
                      label: const Text('Continuar con la foto'),
                    )
                  else
                    const _EvidenceMessage(
                      icon: Icons.photo_camera_outlined,
                      text: 'El momento de la foto aparecerá durante la guía.',
                      color: AppColors.honeyDark,
                    ),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    ErrorBanner(message: _error!),
                  ],
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: _transcurridos >= 120
                        ? 'Finalizar y guardar'
                        : 'Completa la guía para finalizar',
                    icon: Icons.check_rounded,
                    loading: _trabajando,
                    onPressed: _transcurridos >= 120 && !_trabajando
                        ? _finalizar
                        : null,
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

class _EvidenceMessage extends StatelessWidget {
  const _EvidenceMessage({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
