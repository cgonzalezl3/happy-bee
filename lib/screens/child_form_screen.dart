import 'package:flutter/material.dart';

import '../models/perfil_infantil.dart';
import '../services/child_service.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_header.dart';
import '../widgets/error_banner.dart';
import '../widgets/primary_button.dart';

class ChildFormScreen extends StatefulWidget {
  const ChildFormScreen({super.key, this.perfil});

  final PerfilInfantil? perfil;

  @override
  State<ChildFormScreen> createState() => _ChildFormScreenState();
}

class _ChildFormScreenState extends State<ChildFormScreen> {
  static const _sexos = ['Femenino', 'Masculino', 'Otro'];

  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _apellido = TextEditingController();
  final _fechaCtrl = TextEditingController();

  DateTime? _fechaNacimiento;
  String? _sexo;
  bool _guardando = false;
  String? _error;

  bool get _editando => widget.perfil != null;

  @override
  void initState() {
    super.initState();
    final perfil = widget.perfil;
    if (perfil != null) {
      _nombre.text = perfil.nombre;
      _apellido.text = perfil.apellido;
      _fechaNacimiento = perfil.fechaNacimiento;
      _fechaCtrl.text = perfil.fechaNacimientoFormateada;
      _sexo = perfil.sexo;
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _apellido.dispose();
    _fechaCtrl.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha() async {
    final hoy = DateTime.now();
    final fecha = await showDatePicker(
      context: context,
      initialDate:
          _fechaNacimiento ?? DateTime(hoy.year - 6, hoy.month, hoy.day),
      firstDate: DateTime(1900),
      lastDate: hoy,
      helpText: 'Selecciona la fecha de nacimiento',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );

    if (fecha == null || !mounted) return;
    setState(() {
      _fechaNacimiento = fecha;
      _fechaCtrl.text = _formatearFecha(fecha);
    });
  }

  String _formatearFecha(DateTime fecha) {
    final dia = fecha.day.toString().padLeft(2, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    return '$dia/$mes/${fecha.year}';
  }

  Future<void> _guardar() async {
    if (_guardando) return;
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate() || _fechaNacimiento == null) {
      setState(() => _error = 'Completa correctamente todos los campos.');
      return;
    }

    setState(() {
      _guardando = true;
      _error = null;
    });

    try {
      final perfil = widget.perfil;
      final resultado = perfil == null
          ? await ChildService.instance.crear(
              nombre: _nombre.text,
              apellido: _apellido.text,
              fechaNacimiento: _fechaNacimiento!,
              sexo: _sexo!,
            )
          : await ChildService.instance.actualizar(
              perfil,
              nombre: _nombre.text,
              apellido: _apellido.text,
              fechaNacimiento: _fechaNacimiento!,
              sexo: _sexo!,
            );

      if (!mounted) return;
      Navigator.of(context).pop(resultado);
    } on AccesoNoAutorizadoException {
      if (mounted) {
        setState(
          () => _error = 'No tienes autorización para modificar este perfil.',
        );
      }
    } on SesionNoDisponibleException {
      if (mounted) {
        setState(() => _error = 'Tu sesión expiró. Vuelve a iniciar sesión.');
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'No pudimos guardar el perfil. Revisa tu conexión e inténtalo nuevamente.',
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _editando ? 'Editar perfil infantil' : 'Nuevo perfil infantil',
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthHeader(
                      title: _editando
                          ? 'Actualiza sus datos'
                          : 'Agrega un perfil',
                      subtitle:
                          'Este perfil quedará asociado a tu cuenta de apoderado y no tendrá credenciales de acceso propias.',
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.softYellow,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.privacy_tip_outlined, size: 21),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Para las demostraciones utiliza datos ficticios. No ingreses datos personales reales de menores.',
                              style: TextStyle(height: 1.35),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 20),
                      ErrorBanner(message: _error!),
                    ],
                    const SizedBox(height: 24),
                    AppTextField(
                      controller: _nombre,
                      label: 'Nombre',
                      icon: Icons.person_rounded,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: (value) =>
                          AppValidators.requerido(value, campo: 'El nombre'),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _apellido,
                      label: 'Apellido',
                      icon: Icons.person_outline_rounded,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: (value) =>
                          AppValidators.requerido(value, campo: 'El apellido'),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _fechaCtrl,
                      label: 'Fecha de nacimiento',
                      icon: Icons.cake_rounded,
                      hint: 'DD/MM/AAAA',
                      readOnly: true,
                      onTap: _seleccionarFecha,
                      suffixIcon: const Icon(Icons.calendar_month_rounded),
                      validator: (_) => _fechaNacimiento == null
                          ? 'La fecha de nacimiento es obligatoria'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _sexo,
                      isExpanded: true,
                      hint: const Text('Selecciona una opción'),
                      decoration: const InputDecoration(
                        labelText: 'Sexo',
                        prefixIcon: Icon(Icons.wc_rounded),
                      ),
                      items: _sexos
                          .map(
                            (sexo) => DropdownMenuItem(
                              value: sexo,
                              child: Text(sexo),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() => _sexo = value),
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) => value == null || value.isEmpty
                          ? 'El sexo es obligatorio'
                          : null,
                    ),
                    const SizedBox(height: 28),
                    PrimaryButton(
                      label: _editando ? 'Guardar cambios' : 'Crear perfil',
                      icon: Icons.save_rounded,
                      loading: _guardando,
                      onPressed: _guardando ? null : _guardar,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
