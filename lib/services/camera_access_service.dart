import 'package:permission_handler/permission_handler.dart';

enum ResultadoPermisoCamara { concedido, denegado, bloqueado }

class CameraAccessService {
  const CameraAccessService();

  Future<ResultadoPermisoCamara> solicitarPermiso() async {
    final estado = await Permission.camera.request();
    if (estado.isGranted) return ResultadoPermisoCamara.concedido;
    if (estado.isPermanentlyDenied) return ResultadoPermisoCamara.bloqueado;
    return ResultadoPermisoCamara.denegado;
  }

  Future<bool> abrirAjustes() => openAppSettings();
}
