import 'package:flutter/material.dart';
import 'package:vakinha_app/core/ui/helpers/size_extensions.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_appbar.dart';

import '../../../core/ui/styles/constants.dart';
import '../../../core/ui/widgets/delivery_button.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DeliveryAppBar(),
      body: SingleChildScrollView(
        child: Form(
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
                  decoration: const InputDecoration(
                    labelText: 'Nome',
                  ),
                ),
                SizedBox(
                  height: context.percentHeight(0.03),
                ),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'E-mail',
                  ),
                ),
                SizedBox(
                  height: context.percentHeight(0.03),
                ),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Senha',
                  ),
                ),
                SizedBox(
                  height: context.percentHeight(0.03),
                ),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Confirmar senha',
                  ),
                ),
                SizedBox(
                  height: context.percentHeight(0.03),
                ),
                Center(
                  child: DeliveryButton(
                    onPressed: () {},
                    label: 'Cadastrar',
                    width: context.screenWidth,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
