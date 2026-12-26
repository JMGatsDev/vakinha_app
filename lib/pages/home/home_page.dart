import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:vakinha_app/core/ui/base_state/base_state.dart';
import 'package:vakinha_app/core/ui/styles/constants.dart';
import 'package:vakinha_app/core/ui/widgets/retry_message.dart';
import 'package:vakinha_app/core/ui/widgets/delivery_scaffold.dart';
import 'package:vakinha_app/core/ui/widgets/glass_panel.dart';
import 'package:vakinha_app/pages/home/home_controller.dart';
import 'package:vakinha_app/pages/home/widgets/delivery_product_tile.dart';
import 'package:vakinha_app/pages/home/home_state.dart';
import 'package:vakinha_app/pages/home/widgets/shoppin_bag_widget.dart';

import '../../core/ui/widgets/delivery_appbar.dart';

/// Minúsculas e sem acento, para "pao" encontrar "Pão".
String _searchable(String text) {
  const accents = {
    'a': '[áàâã]',
    'e': '[éê]',
    'i': 'í',
    'o': '[óôõ]',
    'u': '[úü]',
    'c': 'ç',
  };
  return accents.entries.fold(text.toLowerCase(),
      (text, entry) => text.replaceAll(RegExp(entry.value), entry.key));
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends BaseState<HomePage, HomeController> {
  String _search = '';

  @override
  void onReady() {
    controller.loadProducts();
    controller.checkSession();
    super.onReady();
  }

  /// Entrar ou perder a sessão na outra tela muda os botões do topo.
  Future<void> _open(String route) async {
    await Navigator.of(context).pushNamed(route);
    await controller.checkSession();
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sair da conta?'),
        content: const Text('Você vai precisar entrar de novo para pedir.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: ColorsApp.dangerText),
            onPressed: () {
              Navigator.of(context).pop();
              controller.logout();
            },
            child: const Text('Sair'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DeliveryScaffold(
      appBar: DeliveryAppBar(
        actions: [
          BlocSelector<HomeController, HomeState, bool>(
            selector: (state) => state.isLoggedIn,
            builder: (context, isLoggedIn) => isLoggedIn
                ? Row(
                    children: [
                      IconButton(
                        tooltip: 'Meus pedidos',
                        onPressed: () => _open('/orders'),
                        icon: const Icon(Icons.receipt_long_outlined),
                      ),
                      IconButton(
                        tooltip: 'Sair da conta',
                        onPressed: _confirmLogout,
                        icon: const Icon(Icons.logout),
                      ),
                    ],
                  )
                : IconButton(
                    tooltip: 'Entrar',
                    onPressed: () => _open('/auth/login'),
                    icon: const Icon(Icons.person_outline),
                  ),
          ),
        ],
      ),
      body: BlocConsumer<HomeController, HomeState>(
        listenWhen: (previous, current) =>
            previous.status != current.status && current.products.isNotEmpty,
        listener: (context, state) {
          // Sem cardápio na tela, o erro aparece no lugar da lista.
          if (state.status == HomeStateStatus.error) {
            showError('Não foi possível atualizar o cardápio');
          }
        },
        builder: (context, state) {
          final search = _searchable(_search.trim());
          final products = state.products
              .where((product) =>
                  _searchable('${product.name} ${product.description}')
                      .contains(search))
              .toList();
          final padding = MediaQuery.paddingOf(context);
          return RefreshIndicator(
            onRefresh: controller.loadProducts,
            edgeOffset: padding.top,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                const SliverToBoxAdapter(child: _StoreHeader()),
                if (state.products.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    sliver: SliverToBoxAdapter(
                      child: TextField(
                        onChanged: (value) => setState(() => _search = value),
                        textInputAction: TextInputAction.search,
                        decoration: const InputDecoration(
                          hintText: 'Buscar no cardápio',
                          prefixIcon: Icon(Icons.search),
                        ),
                      ),
                    ),
                  ),
                if (products.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: switch (state.status) {
                        _ when state.products.isNotEmpty => Text(
                            'Nenhum lanche com "${_search.trim()}".',
                            textAlign: TextAlign.center,
                            style: MyTextStyles.textSubtitle,
                          ),
                        HomeStateStatus.error => RetryMessage(
                            text: 'O cardápio não carregou. '
                                'Confira sua internet.',
                            onRetry: controller.loadProducts,
                          ),
                        HomeStateStatus.loaded => RetryMessage(
                            text: 'Nenhum lanche disponível agora.',
                            onRetry: controller.loadProducts,
                          ),
                        _ => Center(
                            child: Semantics(
                              label: 'Carregando o cardápio',
                              child: LoadingAnimationWidget.threeArchedCircle(
                                  color: ColorsApp.price, size: 48),
                            ),
                          ),
                      },
                    ),
                  ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, padding.bottom + 16),
                  sliver: SliverList.separated(
                    itemCount: products.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final product = products[index];
                      final orders = state.shoppingBag.where(
                          (order) => order.productModel.id == product.id);
                      return DeliveryProductTile(
                        productModel: product,
                        orderProductDto: orders.firstOrNull,
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomBar: BlocBuilder<HomeController, HomeState>(
        builder: (context, state) => AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: state.shoppingBag.isEmpty
              ? const SizedBox(width: double.infinity)
              : ShoppinBagWidget(bag: state.shoppingBag),
        ),
      ),
    );
  }
}

/// Capa e identificação da loja, no topo do cardápio.
class _StoreHeader extends StatelessWidget {
  const _StoreHeader();

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: top + 170,
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (bounds) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.black, Colors.transparent],
              stops: [0.6, 1],
            ).createShader(bounds),
            child: Image.asset('assets/images/lanche.png',
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
                excludeFromSemantics: true),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, top + 116, 16, 0),
          child: GlassPanel(
            blur: true,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Image.asset('assets/images/logo_rounded.png',
                    width: 56, excludeFromSemantics: true),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Vakinha Burger',
                          style: MyTextStyles.textTitle.copyWith(fontSize: 20)),
                      Text('Hambúrgueres para entrega',
                          style:
                              MyTextStyles.textSubtitle.copyWith(fontSize: 14)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
