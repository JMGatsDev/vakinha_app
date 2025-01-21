import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vakinha_app/core/ui/base_state/base_state.dart';
import 'package:vakinha_app/core/ui/helpers/size_extensions.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_appbar.dart';
import 'package:vakinha_app/pages/auth/cadastro/register_controller.dart';
import 'package:vakinha_app/pages/auth/cadastro/register_state.dart';
import 'package:validatorless/validatorless.dart';

import '../../../core/ui/styles/constants.dart';
import '../../../core/ui/widgets/delivery_button.dart';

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

  @override
  Widget build(BuildContext context) {
    return BlocListener<RegisterController, RegisterState>(
      listener: (context, state) {
        state.status.matchAny(
          any: () => hideLoader(),
          register: () => showLoader(),
          error: () {
            hideLoader();
            showError('Erro ao registrar usuário');
          },
          success: () {
            hideLoader();
            showSuccess('Cadastro realizado com sucesso');
            Navigator.pop(context);
          },
        );
      },
      child: Scaffold(
        appBar: DeliveryAppBar(),
        body: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cadastro',
                    style: MyTextStyles.textTitle.copyWith(color: Colors.black),
                  ),
                  Text(
                    'Preencha os campos abaixo para criar o seu cadastro',
                    style: MyTextStyles.textMedium.copyWith(fontSize: 18),
                  ),
                  SizedBox(
                    height: context.percentHeight(0.03),
                  ),
                  TextFormField(
                    controller: nameC,
                    decoration: const InputDecoration(
                      labelText: 'Nome',
                    ),
                    validator: Validatorless.required('Nome Obrigatório'),
                  ),
                  SizedBox(
                    height: context.percentHeight(0.03),
                  ),
                  TextFormField(
                    controller: emailC,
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
                  SizedBox(
                    height: context.percentHeight(0.03),
                  ),
                  TextFormField(
                    obscureText: true,
                    controller: passwordC,
                    decoration: const InputDecoration(
                      labelText: 'Senha',
                    ),
                    validator: Validatorless.multiple(
                      [
                        Validatorless.required('Senha obrigatório'),
                        Validatorless.min(6, 'Senha precisa ter 6 digitos')
                      ],
                    ),
                  ),
                  SizedBox(
                    height: context.percentHeight(0.03),
                  ),
                  TextFormField(
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Confirmar senha',
                    ),
                    validator: Validatorless.multiple(
                      [
                        Validatorless.required('Confirmar senha obrigatório'),
                        Validatorless.min(6, 'Senha precisa ter 6 digitos'),
                        Validatorless.compare(passwordC, 'Senhas diferentes')
                      ],
                    ),
                  ),
                  SizedBox(
                    height: context.percentHeight(0.03),
                  ),
                  Center(
                    child: DeliveryButton(
                      onPressed: () {
                        final valid =
                            _formKey.currentState?.validate() ?? false;
                        if (valid) {
                          controller.register(
                              name: nameC.text,
                              email: emailC.text,
                              password: passwordC.text);
                        }
                      },
                      label: 'Cadastrar',
                      width: context.screenWidth,
                    ),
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
