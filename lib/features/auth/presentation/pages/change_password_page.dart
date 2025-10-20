import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/api/user_api_service.dart';
import '../../../../core/models/auth_dtos.dart';
import '../../../../core/providers/auth_provider.dart';

class ChangePasswordPage extends ConsumerStatefulWidget {
  const ChangePasswordPage({super.key});
  
  @override
  ConsumerState<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final dto = CambiaPasswordRequestDTO(
      vecchiaPassword: _oldPasswordController.text,
      nuovaPassword: _newPasswordController.text,
      nuovaPasswordRipetuta: _confirmPasswordController.text,
    );

    try {
      await ref.read(userApiServiceProvider).cambiaPassword(dto);
      ref.read(authProvider.notifier).passwordChangedSuccessfully();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password cambiata con successo!')));
        context.go('/'); // Vai alla home
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Controlliamo se la pagina è mostrata a causa di un login forzato
    final mustChangePassword = ref.watch(authProvider).requiresPasswordChange;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cambio Password'),
        // Nascondi il pulsante back se l'utente è obbligato a rimanere qui
        automaticallyImplyLeading: !mustChangePassword,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (mustChangePassword)
                    const Text('Benvenuto! Per la tua sicurezza, è necessario impostare una nuova password per continuare.', textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _oldPasswordController,
                    decoration: const InputDecoration(labelText: 'Vecchia Password'),
                    obscureText: true,
                    validator: (v) => v!.isEmpty ? 'Campo obbligatorio' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _newPasswordController,
                    decoration: const InputDecoration(labelText: 'Nuova Password'),
                    obscureText: true,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Campo obbligatorio';
                      final pattern = RegExp(r'^(?=.*[0-9])(?=.*[a-z])(?=.*[A-Z])(?=\S+$).{8,}$');
                      if (!pattern.hasMatch(v)) {
                        return 'La password non rispetta i requisiti di sicurezza.';
                      }
                      return null;
                    },
                  ),
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Text(
                      'Deve contenere: almeno 8 caratteri, una maiuscola, una minuscola, un numero e nessun spazio.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _confirmPasswordController,
                    decoration: const InputDecoration(labelText: 'Conferma Nuova Password'),
                    obscureText: true,
                    validator: (v) {
                      if (v != _newPasswordController.text) {
                        return 'Le password non coincidono.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(onPressed: _submit, child: const Text('SALVA PASSWORD')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}