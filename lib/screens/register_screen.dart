import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_header.dart';
import '../widgets/error_banner.dart';
import '../widgets/primary_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _apellido = TextEditingController();
  final _rut = TextEditingController();
  final _correo = TextEditingController();
  final _telefono = TextEditingController();
  final _contrasena = TextEditingController();
  final _confirmarContrasena = TextEditingController();

  bool _cargando = false;
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    _apellido.dispose();
    _rut.dispose();
    _correo.dispose();
    _telefono.dispose();
    _contrasena.dispose();
    _confirmarContrasena.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (_cargando) return;
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      setState(
        () => _error = 'Completa correctamente todos los campos marcados.',
      );
      return;
    }

    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      await AuthService.instance.registrar(
        nombre: _nombre.text,
        apellido: _apellido.text,
        correo: _correo.text,
        contrasena: _contrasena.text,
        rut: _rut.text,
        telefono: _telefono.text,
      );

      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _error = _mensajeError(e));
    } on RegistroIncompletoException {
      if (mounted) {
        setState(
          () => _error =
              'La cuenta quedó pendiente de revisión. Inténtalo más tarde o contacta al administrador antes de volver a registrarte.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'No pudimos crear la cuenta. Revisa tu conexión e inténtalo nuevamente.',
        );
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  String _mensajeError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Ya existe una cuenta registrada con este correo electrónico.';
      case 'invalid-email':
        return 'El correo ingresado no es válido.';
      case 'weak-password':
        return 'La contraseña es demasiado débil. Usa al menos 6 caracteres.';
      case 'operation-not-allowed':
        return 'El registro con correo y contraseña no está habilitado.';
      case 'network-request-failed':
        return 'Sin conexión. Revisa tu internet e inténtalo nuevamente.';
      case 'too-many-requests':
        return 'Demasiados intentos. Espera un momento e inténtalo nuevamente.';
      default:
        return 'No pudimos crear la cuenta. Inténtalo nuevamente.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registro de apoderado')),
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
                    const AuthHeader(
                      title: 'Crea tu cuenta',
                      subtitle:
                          'Como apoderado podrás crear y gestionar los perfiles infantiles asociados a tu cuenta.',
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 20),
                      ErrorBanner(message: _error!),
                    ],
                    const SizedBox(height: 28),
                    const _SectionTitle(text: 'Datos personales'),
                    const SizedBox(height: 12),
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
                      controller: _rut,
                      label: 'RUT',
                      icon: Icons.badge_rounded,
                      hint: '12.345.678-9',
                      textCapitalization: TextCapitalization.characters,
                      textInputAction: TextInputAction.next,
                      validator: (value) =>
                          AppValidators.requerido(value, campo: 'El RUT'),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _correo,
                      label: 'Correo electrónico',
                      icon: Icons.email_rounded,
                      hint: 'ejemplo@correo.com',
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      validator: AppValidators.correo,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _telefono,
                      label: 'Teléfono',
                      icon: Icons.phone_rounded,
                      hint: '+56 9 1234 5678',
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      validator: (value) =>
                          AppValidators.requerido(value, campo: 'El teléfono'),
                    ),
                    const SizedBox(height: 28),
                    const _SectionTitle(text: 'Seguridad'),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: _contrasena,
                      label: 'Contraseña',
                      icon: Icons.lock_rounded,
                      hint: 'Mínimo 6 caracteres',
                      obscureText: true,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newPassword],
                      validator: AppValidators.contrasena,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _confirmarContrasena,
                      label: 'Confirmar contraseña',
                      icon: Icons.lock_outline_rounded,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.newPassword],
                      validator: (value) => AppValidators.confirmarContrasena(
                        value,
                        _contrasena.text,
                      ),
                    ),
                    const SizedBox(height: 28),
                    PrimaryButton(
                      label: 'Crear cuenta',
                      icon: Icons.person_add_alt_1_rounded,
                      loading: _cargando,
                      onPressed: _cargando ? null : _registrar,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Todos los campos son obligatorios.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.ink.withValues(alpha: 0.5),
                      ),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
      ),
    );
  }
}
