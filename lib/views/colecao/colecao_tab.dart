import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/colecao_viewmodel.dart';
import '../colecao/formulario_colecao_screen.dart';
import '../colecao/detalhes_colecao_screen.dart';

class ColecaoTab extends StatefulWidget {
  const ColecaoTab({super.key});

  @override
  State<ColecaoTab> createState() => _ColecaoTabState();
}

class _ColecaoTabState extends State<ColecaoTab> {
  @override
  void initState() {
    super.initState();
    // Carregar coleções ao abrir a aba
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authViewModel = context.read<AuthViewModel>();
      final colecaoViewModel = context.read<ColecaoViewModel>();
      
      if (authViewModel.currentUser != null) {
        colecaoViewModel.carregarColecoes(authViewModel.currentUser!.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    final colecaoViewModel = context.watch<ColecaoViewModel>();

    return Scaffold(
      body: authViewModel.currentUser == null
          ? const Center(child: Text('Usuário não autenticado'))
          : colecaoViewModel.isLoading
              ? const Center(child: CircularProgressIndicator())
              : colecaoViewModel.colecoes.isEmpty
                  ? _buildEstadoVazio(context, authViewModel)
                  : _buildListaColecoes(context, colecaoViewModel, authViewModel),
    );
  }

  // Estado vazio - Quando não há coleções
  Widget _buildEstadoVazio(BuildContext context, AuthViewModel authViewModel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.collections_outlined,
              size: 100,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            Text(
              'Nenhuma Coleção Ainda',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              'Crie sua primeira coleção e comece a organizar seus itens de K-pop!',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _navegarParaFormulario(context, authViewModel.currentUser!.uid),
              icon: const Icon(Icons.add),
              label: const Text('Criar Primeira Coleção'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Lista de coleções
  Widget _buildListaColecoes(
    BuildContext context,
    ColecaoViewModel colecaoViewModel,
    AuthViewModel authViewModel,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        await colecaoViewModel.carregarColecoes(authViewModel.currentUser!.uid);
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: colecaoViewModel.colecoes.length,
        itemBuilder: (context, index) {
          final colecao = colecaoViewModel.colecoes[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(
                  Icons.collections,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              title: Text(
                colecao.nomeColecao,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              subtitle: colecao.descricaoColecao != null
                  ? Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        colecao.descricaoColecao!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    )
                  : null,
              trailing: PopupMenuButton(
                icon: const Icon(Icons.more_vert),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'editar',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 20),
                        SizedBox(width: 8),
                        Text('Editar'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'deletar',
                    child: Row(
                      children: [
                        Icon(Icons.delete, size: 20, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Deletar', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) {
                  if (value == 'editar') {
                    _navegarParaFormulario(
                      context,
                      authViewModel.currentUser!.uid,
                      colecao: colecao,
                    );
                  } else if (value == 'deletar') {
                    _confirmarDelecao(context, colecao.id!, authViewModel.currentUser!.uid);
                  }
                },
              ),
              onTap: () {
                // Navegar para detalhes da coleção
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetalhesColecaoScreen(colecao: colecao),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  // Navegar para formulário de criar/editar
  void _navegarParaFormulario(BuildContext context, String userId, {colecao}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FormularioColecaoScreen(
          userId: userId,
          colecao: colecao,
        ),
      ),
    );
  }

  // Confirmar deleção
  Future<void> _confirmarDelecao(BuildContext context, String colecaoId, String userId) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Deletar Coleção'),
        content: const Text(
          'Tem certeza que deseja deletar esta coleção?\n\nTodos os itens da coleção também serão removidos.',
        ),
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
      final colecaoViewModel = context.read<ColecaoViewModel>();
      final sucesso = await colecaoViewModel.deletarColecao(colecaoId, userId);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              sucesso
                  ? 'Coleção deletada com sucesso!'
                  : colecaoViewModel.errorMessage ?? 'Erro ao deletar coleção',
            ),
            backgroundColor: sucesso ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }
}