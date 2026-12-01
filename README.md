# vakinha app

O Vakinha Burger é um aplicativo de entrega, onde o usuário pode escolher um hambúrguer e pedir no restaurante. Este projeto foi feito durante a Dart Week, usando a arquitetura MVC, Bloc como state manager.
## Principais tecnologias

* Flutter
* Auth and Refresh Token
* Bloc as a State Manager
* Shared Preferences
* Dio
* Match Package

## Como rodar

1. Na raiz do projeto, crie um arquivo `.env` com o endereço do backend do Vakinha Burger:
   ```
   backend_base_url=http://localhost:8080
   ```
2. Rode:
   ```bash
   flutter pub get
   flutter run
   ```

> O `.env` não é versionado. No Flutter, os valores dele vão dentro do app,
> então ele serve para configuração (como a URL da API), nunca para segredos.

