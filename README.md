# 🍔 Vakinha Burger

App Flutter de **delivery de hambúrgueres**: o usuário cria a conta, escolhe os lanches do cardápio, monta a sacola e vê o total do pedido.
Projeto desenvolvido durante a **Dart Week**.

<p align="center">
  <img src="docs/prints/cardapio.png" width="200" alt="Cardápio com busca e sacola">
  <img src="docs/prints/detalhe.png" width="200" alt="Detalhe do produto">
  <img src="docs/prints/sacola.png" width="200" alt="Sacola com quantidades, endereço e forma de pagamento">
  <img src="docs/prints/login.png" width="200" alt="Tela de login">
</p>

## ✨ Funcionalidades
- **Cadastro e login**: o backend devolve access token e refresh token, que ficam criptografados no aparelho com `flutter_secure_storage`
- **Cardápio** carregado da API, com busca, adição direta pelo "+" e opção de tentar de novo se a conexão falhar
- **Detalhe do produto**, com seletor de quantidade e preço calculado na hora
- **Sacola de compras**, com o total do pedido e confirmação antes de remover um item
- **Sacola do pedido** com quantidades editáveis, total, endereço e forma de pagamento na entrega (dinheiro, cartão ou Pix), enviada com o token do usuário
- **Meus pedidos**: lista dos pedidos já feitos, com data, total e pagamento, do mais novo para o mais antigo
- **Sessão**: quem já entrou vai direto para o cardápio, com renovação automática do token e logout

### 🚧 Ainda não implementado
- Pagamento pelo app e acompanhamento da entrega

## 🛠️ Tecnologias
| Área | Pacotes |
|---|---|
| Gerência de estado | `bloc`, `flutter_bloc` (Cubit), `equatable`, `match_generator` |
| Injeção de dependência | `provider` |
| HTTP e configuração | `dio`, `flutter_dotenv` |
| Armazenamento local | `flutter_secure_storage` |
| Interface | `loading_animation_widget`, `top_snackbar_flutter`, `auto_size_text`, `validatorless`, `intl` |

## 🧱 Arquitetura
Padrão **MVC com Cubit**:

```
lib/
├── core/         # env, rest client (Dio), exceções, extensões, tema e widgets reutilizáveis
├── models/       # AuthModel, ProductModel, OrderModel, PaymentType
├── dto/          # OrderProductDto (produto + quantidade + total)
├── repository/   # acesso à API (auth, products, order)
└── pages/        # splash, auth (login/cadastro), home (cardápio + sacola), product_detail, order, my_orders
```

- Cada página tem **page + controller (Cubit) + state + router**. O router injeta as dependências com Provider.
- Os estados usam **`match_generator`**, que gera o código do `match` para tratar cada status (loading, loaded, error) de forma exaustiva.
- Um `BaseState` centraliza loader e mensagens, evitando repetir esse código em cada tela.

## ▶️ Como rodar
Pré-requisitos: Flutter ≥ 3.47 (Dart ≥ 3.13) e o **backend do Vakinha Burger** rodando.

1. Na raiz do projeto, crie um arquivo `.env` com o endereço do backend:
   ```
   backend_base_url=http://localhost:8080
   ```
   (Em emulador Android, `http://10.0.2.2:8080` aponta para o seu computador.)
2. Gere o código e rode:
   ```bash
   flutter pub get
   dart run build_runner build -d
   flutter run
   ```

> O `.env` não é versionado. No Flutter, os valores dele vão dentro do app,
> então ele serve para configuração (como a URL da API), nunca para segredos.

## 📚 O que aprendi
Pratiquei **Bloc/Cubit** com estados gerados pelo **match_generator**, fluxo de login com **tokens**, consumo de API com **Dio** e organização de dependências com **Provider**.

---
Desenvolvido por **João Marcos Gatis**. [Portfólio](https://jmgatsdev.github.io) · [LinkedIn](https://www.linkedin.com/in/joaomarcosgatis/)
