import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/tag_viewmodel.dart';
import '../../models/tag_model.dart';  // Mudou de tag_model.dart para tag.dart
import 'formulario_tag_screen.dart';

class TagsTab extends StatefulWidget {
  const TagsTab({super.key});

  @override
  State<TagsTab> createState() => _TagsTabState();
}

class _TagsTabState extends State<TagsTab> {
  @override
  void initState() {
    super.initState();
    // Carregar tags ao abrir a aba
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authViewModel = context.read<AuthViewModel>();
      final tagViewModel = context.read<TagViewModel>();
      
      if (authViewModel.currentUser != null) {
        tagViewModel.carregarTags(authViewModel.currentUser!.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    final tagViewModel = context.watch<TagViewModel>();

    return Scaffold(
      body: authViewModel.currentUser == null
          ? const Center(child: Text('Usuário não autenticado'))
          : tagViewModel.isLoading
              ? const Center(child: CircularProgressIndicator())
              : tagViewModel.tags.isEmpty
                  ? _buildEstadoVazio(context, authViewModel)
                  : _buildListaTags(context, tagViewModel, authViewModel),
      floatingActionButton: authViewModel.currentUser != null
          ? FloatingActionButton.extended(
              onPressed: () => _navegarParaFormulario(context, authViewModel.currentUser!.uid),
              icon: const Icon(Icons.add),
              label: const Text('Adicionar Tag'),
            )
          : null,
    );
  }

  // Estado vazio - Quando não há tags
  Widget _buildEstadoVazio(BuildContext context, AuthViewModel authViewModel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.local_offer_outlined,
              size: 100,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            Text(
              'Nenhuma Tag Ainda',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              'Crie tags para organizar seus itens!\nEx: Favoritos, Autografado, Raro, Completo',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _navegarParaFormulario(context, authViewModel.currentUser!.uid),
              icon: const Icon(Icons.add),
              label: const Text('Criar Primeira Tag'),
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

  // Lista de tags
  Widget _buildListaTags(
    BuildContext context,
    TagViewModel tagViewModel,
    AuthViewModel authViewModel,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        await tagViewModel.carregarTags(authViewModel.currentUser!.uid);
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: tagViewModel.tags.length,
        itemBuilder: (context, index) {
          final tag = tagViewModel.tags[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _parseColor(tag.cor ?? '#2196F3'),  // Cor padrão se for null
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.local_offer,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              title: Text(
                tag.nomeTag,  // Mudou de tag.nome para tag.nomeTag
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              trailing: PopupMenuButton(
                icon: const Icon(Icons.more_vert),
                itemBuilder: (context) => [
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
                  if (value == 'editar') {
                    _navegarParaFormulario(
                      context,
                      authViewModel.currentUser!.uid,
                      tag: tag,
                    );
                  } else if (value == 'deletar') {
                    _confirmarDelecao(context, tag.id!, authViewModel.currentUser!.uid);
                  }
                },
              ),
            ),
          );
        },
      ),
    );
  }

  // Converter string de cor para Color
  Color _parseColor(String colorString) {
    try {
      // Remove o # se existir
      String hexColor = colorString.replaceAll('#', '');
      
      // Se tiver 6 caracteres, adiciona FF no início (opacidade total)
      if (hexColor.length == 6) {
        hexColor = 'FF$hexColor';
      }
      
      return Color(int.parse(hexColor, radix: 16));
    } catch (e) {
      // Cor padrão se der erro
      return Colors.blue;
    }
  }

  // Navegar para formulário de tag
  void _navegarParaFormulario(BuildContext context, String userId, {Tag? tag}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FormularioTagScreen(
          userId: userId,
          tag: tag,
        ),
      ),
    );
  }

  // Confirmar deleção de tag
  Future<void> _confirmarDelecao(BuildContext context, String tagId, String userId) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Deletar Tag'),
        content: const Text(
          'Tem certeza que deseja deletar esta tag?\nEla será removida de todos os itens.',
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
      final tagViewModel = context.read<TagViewModel>();
      final sucesso = await tagViewModel.deletarTag(tagId, userId);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              sucesso
                  ? 'Tag deletada com sucesso!'
                  : tagViewModel.errorMessage ?? 'Erro ao deletar tag',
            ),
            backgroundColor: sucesso ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }
}