import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vakinha_app/core/ui/base_state/base_state.dart';
import 'package:vakinha_app/core/ui/styles/constants.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_appbar.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_button.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_password_field.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_scaffold.dart';
import 'package:vakinha_app/core/ui/widgets/glass_panel.dart';
import 'package:vakinha_app/pages/auth/login/login_controller.dart';
import 'package:vakinha_app/pages/auth/login/login_state.dart';
import 'package:validatorless/validatorless.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends BaseState<LoginPage, LoginController> {
  final emailC = TextEditingController();
  final passwordC = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    emailC.dispose();
    passwordC.dispose();

    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      controller.login(emailC.text, passwordC.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginController, LoginState>(
      listener: (context, state) {
        state.status.matchAny(
            any: () => hideLoader(),
            login: showLoader,
            loginError: () {
              hideLoader();
              showError('E-mail ou senha incorretos');
            },
            error: () {
              hideLoader();
              showError('Não foi possível entrar, tente de novo');
            },
            success: () {
              hideLoader();
              showSuccess('Login realizado');
              Navigator.pop(context, true);
            });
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
                      Text('Entrar na conta', style: MyTextStyles.textTitle),
                      const SizedBox(height: 24),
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
                        label: 'Senha',
                        controller: passwordC,
                        autofillHints: const [AutofillHints.password],
                        onSubmitted: _submit,
                        validator: Validatorless.required('Senha obrigatória'),
                      ),
                      const SizedBox(height: 24),
                      DeliveryButton(onPressed: _submit, label: 'Entrar'),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text('Ainda não tem conta?',
                              style: MyTextStyles.textSubtitle),
                          TextButton(
                            onPressed: () => Navigator.of(context)
                                .pushNamed('/auth/register'),
                            child: const Text('Cadastre-se'),
                          ),
                        ],
                      ),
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
