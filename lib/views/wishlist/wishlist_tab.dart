import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/wishlist_viewmodel.dart';
import '../../models/wishlist_model.dart';
import 'formulario_wishlist_screen.dart';

class WishlistTab extends StatefulWidget {
  const WishlistTab({super.key});

  @override
  State<WishlistTab> createState() => _WishlistTabState();
}

class _WishlistTabState extends State<WishlistTab> {
  String _filtroStatus = 'Todos'; // Todos, Desejado, Adquirido

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authViewModel = context.read<AuthViewModel>();
      final wishlistViewModel = context.read<WishlistViewModel>();
      
      if (authViewModel.currentUser != null) {
        wishlistViewModel.carregarItens(authViewModel.currentUser!.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    final wishlistViewModel = context.watch<WishlistViewModel>();

    return Scaffold(
      body: authViewModel.currentUser == null
          ? const Center(child: Text('Usuário não autenticado'))
          : Column(
              children: [
                _buildFiltros(context),
                Expanded(
                  child: wishlistViewModel.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _itensFiltrados(wishlistViewModel).isEmpty
                          ? _buildEstadoVazio(context, authViewModel)
                          : _buildListaItens(context, wishlistViewModel, authViewModel),
                ),
              ],
            ),
      floatingActionButton: authViewModel.currentUser != null
          ? FloatingActionButton.extended(
              onPressed: () => _navegarParaFormulario(context, authViewModel.currentUser!.uid),
              icon: const Icon(Icons.add),
              label: const Text('Adicionar Item'),
            )
          : null,
    );
  }

  Widget _buildFiltros(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: DropdownButtonFormField<String>(
        value: _filtroStatus,
        decoration: InputDecoration(
          labelText: 'Status',
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        items: ['Todos', 'Desejado', 'Adquirido']
            .map((status) => DropdownMenuItem(value: status, child: Text(status)))
            .toList(),
        onChanged: (value) {
          setState(() {
            _filtroStatus = value!;
          });
        },
      ),
    );
  }

  List<WishlistItem> _itensFiltrados(WishlistViewModel viewModel) {
    List<WishlistItem> itens = viewModel.itens;

    if (_filtroStatus == 'Desejado') {
      itens = itens.where((item) => !item.adquirido).toList();
    } else if (_filtroStatus == 'Adquirido') {
      itens = itens.where((item) => item.adquirido).toList();
    }

    return itens;
  }

  Widget _buildEstadoVazio(BuildContext context, AuthViewModel authViewModel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_border,
              size: 100,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            Text(
              'Sua Wishlist está vazia',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              'Adicione itens que você deseja adquirir!',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _navegarParaFormulario(context, authViewModel.currentUser!.uid),
              icon: const Icon(Icons.add),
              label: const Text('Adicionar Primeiro Item'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListaItens(
    BuildContext context,
    WishlistViewModel wishlistViewModel,
    AuthViewModel authViewModel,
  ) {
    final itens = _itensFiltrados(wishlistViewModel);

    return RefreshIndicator(
      onRefresh: () async {
        await wishlistViewModel.carregarItens(authViewModel.currentUser!.uid);
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: itens.length,
        itemBuilder: (context, index) {
          final item = itens[index];
          return _buildItemCard(context, item, wishlistViewModel, authViewModel);
        },
      ),
    );
  }

  Widget _buildItemCard(
    BuildContext context,
    WishlistItem item,
    WishlistViewModel wishlistViewModel,
    AuthViewModel authViewModel,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: () => _navegarParaFormulario(
          context,
          authViewModel.currentUser!.uid,
          item: item,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    item.adquirido ? Icons.check_circle : Icons.favorite,
                    color: item.adquirido ? Colors.green : Theme.of(context).colorScheme.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.nome,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        decoration: item.adquirido ? TextDecoration.lineThrough : null,
                        color: item.adquirido ? Colors.grey : null,
                      ),
                    ),
                  ),
                  PopupMenuButton(
                    icon: const Icon(Icons.more_vert),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'adquirido',
                        child: Row(
                          children: [
                            Icon(item.adquirido ? Icons.undo : Icons.check, size: 18),
                            const SizedBox(width: 8),
                            Text(item.adquirido ? 'Marcar como Desejado' : 'Marcar como Adquirido'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'editar',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 18),
                            SizedBox(width: 8),
                            Text('Editar'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'deletar',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 18, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Deletar', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      if (value == 'adquirido') {
                        _toggleAdquirido(item, wishlistViewModel, authViewModel.currentUser!.uid);
                      } else if (value == 'editar') {
                        _navegarParaFormulario(context, authViewModel.currentUser!.uid, item: item);
                      } else if (value == 'deletar') {
                        _confirmarDelecao(context, item.id!, authViewModel.currentUser!.uid);
                      }
                    },
                  ),
                ],
              ),
              if (item.artista != null && item.artista!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(left: 36),
                  child: Text(
                    item.artista!,
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ),
              ],
              if (item.categoria != null && item.categoria!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(left: 36),
                  child: Text(
                    item.categoria!,
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                ),
              ],
              if (item.observacoes != null && item.observacoes!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(left: 36),
                  child: Text(
                    item.observacoes!,
                    style: TextStyle(fontSize: 13, color: Colors.grey[700], fontStyle: FontStyle.italic),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _toggleAdquirido(
    WishlistItem item,
    WishlistViewModel wishlistViewModel,
    String userId,
  ) async {
    final sucesso = await wishlistViewModel.atualizarItem(
      itemId: item.id!,
      userId: userId,
      nome: item.nome,
      descricao: item.descricao,
      categoria: item.categoria,
      artista: item.artista,
      observacoes: item.observacoes,
      tags: item.tags,
      dataAdicao: item.dataAdicao,
      adquirido: !item.adquirido,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(sucesso ? 'Status atualizado!' : 'Erro ao atualizar'),
          backgroundColor: sucesso ? Colors.green : Colors.red,
        ),
      );
    }
  }

  void _navegarParaFormulario(BuildContext context, String userId, {WishlistItem? item}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FormularioWishlistScreen(userId: userId, item: item),
      ),
    );
  }

  Future<void> _confirmarDelecao(BuildContext context, String itemId, String userId) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Deletar Item'),
        content: const Text('Tem certeza que deseja deletar este item da wishlist?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Deletar'),
          ),
        ],
      ),
    );

    if (confirmar == true && context.mounted) {
      final wishlistViewModel = context.read<WishlistViewModel>();
      final sucesso = await wishlistViewModel.deletarItem(itemId, userId);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(sucesso ? 'Item deletado!' : 'Erro ao deletar'),
            backgroundColor: sucesso ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }
}