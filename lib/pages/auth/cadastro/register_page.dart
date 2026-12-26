import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vakinha_app/core/ui/base_state/base_state.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_appbar.dart';
import 'package:vakinha_app/pages/auth/cadastro/register_controller.dart';
import 'package:vakinha_app/pages/auth/cadastro/register_state.dart';
import 'package:validatorless/validatorless.dart';

import '../../../core/ui/styles/constants.dart';
import '../../../core/ui/widgets/delivery_button.dart';
import '../../../core/ui/widgets/delivery_password_field.dart';
import '../../../core/ui/widgets/delivery_scaffold.dart';
import '../../../core/ui/widgets/glass_panel.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends BaseState<RegisterPage, RegisterController> {
  final nameC = TextEditingController();
  final emailC = TextEditingController();
  final passwordC = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    nameC.dispose();
    emailC.dispose();
    passwordC.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      controller.register(
          name: nameC.text.trim(),
          email: emailC.text,
          password: passwordC.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RegisterController, RegisterState>(
      listener: (context, state) {
        state.status.matchAny(
          any: () => hideLoader(),
          register: () => showLoader(),
          error: () {
            hideLoader();
            showError('Não foi possível criar a conta, tente de novo');
          },
          success: () {
            hideLoader();
            showSuccess('Conta criada! Agora é só entrar');
            Navigator.pop(context);
          },
        );
      },
      child: DeliveryScaffold(
        appBar: DeliveryAppBar(),
        body: Builder(
          builder: (context) => SingleChildScrollView(
            padding: MediaQuery.paddingOf(context) + const EdgeInsets.all(16),
            child: GlassPanel(
              padding: const EdgeInsets.all(20),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Criar conta', style: MyTextStyles.textTitle),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: nameC,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        decoration: const InputDecoration(
                          labelText: 'Nome',
                        ),
                        validator: (value) => (value ?? '').trim().isEmpty
                            ? 'Nome obrigatório'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: emailC,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        // O teclado costuma pôr um espaço depois da sugestão.
                        inputFormatters: [
                          FilteringTextInputFormatter.deny(RegExp(r'\s')),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'E-mail',
                        ),
                        validator: Validatorless.multiple(
                          [
                            Validatorless.required('E-mail obrigatório'),
                            Validatorless.email('E-mail inválido')
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      DeliveryPasswordField(
                        label: 'Senha (mínimo de 6 caracteres)',
                        controller: passwordC,
                        autofillHints: const [AutofillHints.newPassword],
                        validator: Validatorless.multiple(
                          [
                            Validatorless.required('Senha obrigatória'),
                            Validatorless.min(6,
                                'A senha precisa ter pelo menos 6 caracteres')
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      DeliveryPasswordField(
                        label: 'Confirmar senha',
                        autofillHints: const [AutofillHints.newPassword],
                        onSubmitted: _submit,
                        validator: Validatorless.multiple(
                          [
                            Validatorless.required('Confirme a senha'),
                            Validatorless.compare(
                                passwordC, 'As senhas estão diferentes')
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      DeliveryButton(onPressed: _submit, label: 'Cadastrar'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
