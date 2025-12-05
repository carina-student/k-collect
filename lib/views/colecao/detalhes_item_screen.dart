import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/item_colecao_model.dart';
import '../../models/tag_model.dart';
import '../../viewmodels/item_colecao_viewmodel.dart';
import '../../viewmodels/tag_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import 'formulario_item_screen.dart';

class DetalhesItemScreen extends StatefulWidget {
  final ItemColecao item;

  const DetalhesItemScreen({
    super.key,
    required this.item,
  });

  @override
  State<DetalhesItemScreen> createState() => _DetalhesItemScreenState();
}

class _DetalhesItemScreenState extends State<DetalhesItemScreen> {
  final PageController _pageController = PageController();
  int _currentPhotoIndex = 0;

  @override
  void initState() {
    super.initState();
    // Carregar tags
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authViewModel = context.read<AuthViewModel>();
      if (authViewModel.currentUser != null) {
        context.read<TagViewModel>().carregarTags(authViewModel.currentUser!.uid);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tagViewModel = context.watch<TagViewModel>();
    final authViewModel = context.watch<AuthViewModel>();
    
    // Filtrar tags do item
    final tagsDoItem = tagViewModel.tags
        .where((tag) => tag.id != null && widget.item.tags.contains(tag.id!))
        .toList();
    
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // AppBar com foto
          _buildSliverAppBar(context, authViewModel),
          
          // Conteúdo
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Título e categoria
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nome do item
                      Text(
                        widget.item.nome,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      
                      // Artista
                      if (widget.item.artista != null && widget.item.artista!.isNotEmpty)
                        Text(
                          widget.item.artista!,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                      const SizedBox(height: 16),
                      
                      // Badge de categoria
                      _buildCategoryBadge(),
                    ],
                  ),
                ),
                
                const Divider(),
                
                // Tags
                if (tagsDoItem.isNotEmpty) _buildSecaoTags(tagsDoItem),
                
                // Descrição
                if (widget.item.descricao != null && widget.item.descricao!.isNotEmpty)
                  _buildSecaoDescricao(),
                
                // Informações adicionais
                _buildSecaoInformacoes(),
                
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
      // Botões de ação
      bottomNavigationBar: _buildBottomBar(context, authViewModel),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, AuthViewModel authViewModel) {
    final temFotos = widget.item.fotos.isNotEmpty;
    
    return SliverAppBar(
      expandedHeight: temFotos ? 300 : 200,
      pinned: true,
      backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      flexibleSpace: FlexibleSpaceBar(
        background: temFotos
            ? Stack(
                children: [
                  // Galeria de fotos
                  PageView.builder(
                    controller: _pageController,
                    itemCount: widget.item.fotos.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPhotoIndex = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () => _mostrarGaleriaCompleta(context, index),
                        child: Image.network(
                          widget.item.fotos[index],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: Colors.grey[300],
                            child: const Center(
                              child: Icon(Icons.broken_image, size: 50),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  
                  // Indicador de fotos
                  if (widget.item.fotos.length > 1)
                    Positioned(
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            '${_currentPhotoIndex + 1} / ${widget.item.fotos.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  
                  // Gradiente
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 100,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.7),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Container(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Center(
                  child: Icon(
                    _getCategoryIcon(widget.item.categoria ?? 'Outro'),
                    size: 80,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildCategoryBadge() {
    final categoria = widget.item.categoria ?? 'Outro';
    final color = _getCategoryColor(categoria);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_getCategoryIcon(categoria), size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            categoria,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecaoTags(List<Tag> tagsDoItem) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
          child: Row(
            children: [
              const Icon(Icons.local_offer, size: 20),
              const SizedBox(width: 8),
              Text(
                'Tags',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: tagsDoItem.map((tag) => _buildTagChip(tag)).toList(),
          ),
        ),
        const SizedBox(height: 16),
        const Divider(),
      ],
    );
  }

  Widget _buildTagChip(Tag tag) {
    final tagColor = _parseColor(tag.cor ?? '#2196F3');
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: tagColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tagColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: tagColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            tag.nomeTag,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: tagColor.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecaoDescricao() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
          child: Row(
            children: [
              const Icon(Icons.description, size: 20),
              const SizedBox(width: 8),
              Text(
                'Descrição',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            widget.item.descricao!,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey[700],
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Divider(),
      ],
    );
  }

  Widget _buildSecaoInformacoes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
          child: Row(
            children: [
              const Icon(Icons.info_outline, size: 20),
              const SizedBox(width: 8),
              Text(
                'Informações',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              _buildInfoRow(
                Icons.calendar_today,
                'Adicionado em',
                _formatarData(widget.item.dataAdicao),
              ),
              const SizedBox(height: 12),
              _buildInfoRow(
                Icons.photo_library,
                'Fotos',
                widget.item.fotos.isEmpty
                    ? 'Nenhuma foto'
                    : '${widget.item.fotos.length} foto${widget.item.fotos.length > 1 ? 's' : ''}',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(BuildContext context, AuthViewModel authViewModel) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          // Botão Editar
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _editarItem(context, authViewModel),
              icon: const Icon(Icons.edit),
              label: const Text('Editar'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          
          // Botão Deletar
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _deletarItem(context),
              icon: const Icon(Icons.delete),
              label: const Text('Deletar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _mostrarGaleriaCompleta(BuildContext context, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GaleriaCompletaScreen(
          fotos: widget.item.fotos,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  void _editarItem(BuildContext context, AuthViewModel authViewModel) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FormularioItemScreen(
          userId: authViewModel.currentUser!.uid,
          colecaoId: widget.item.colecaoId,
          item: widget.item,
        ),
      ),
    );
  }

  Future<void> _deletarItem(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Deletar Item'),
        content: Text('Tem certeza que deseja deletar "${widget.item.nome}"?'),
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
      final itemViewModel = context.read<ItemColecaoViewModel>();
      final sucesso = await itemViewModel.deletarItem(widget.item.id!, widget.item.colecaoId);

      if (context.mounted) {
        if (sucesso) {
          Navigator.of(context).pop(); // Voltar para lista
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Item deletado com sucesso!'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(itemViewModel.errorMessage ?? 'Erro ao deletar item'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  IconData _getCategoryIcon(String categoria) {
    switch (categoria) {
      case 'Álbum':
        return Icons.album;
      case 'Photocard':
        return Icons.photo;
      case 'Poster':
        return Icons.image;
      case 'Lightstick':
        return Icons.lightbulb;
      case 'Revista':
        return Icons.menu_book;
      case 'DVD':
      case 'Pelúcia':
        return Icons.album;
      default:
        return Icons.star;
    }
  }

  Color _getCategoryColor(String categoria) {
    switch (categoria) {
      case 'Álbum':
        return Colors.purple;
      case 'Photocard':
        return Colors.pink;
      case 'Poster':
        return Colors.orange;
      case 'Lightstick':
        return Colors.amber;
      case 'Revista':
        return Colors.teal;
      case 'DVD':
      case 'Pelúcia':
        return Colors.indigo;
      default:
        return Colors.blue;
    }
  }

  Color _parseColor(String colorString) {
    try {
      String hexColor = colorString.replaceAll('#', '');
      if (hexColor.length == 6) {
        hexColor = 'FF$hexColor';
      }
      return Color(int.parse(hexColor, radix: 16));
    } catch (e) {
      return Colors.blue;
    }
  }

  String _formatarData(DateTime data) {
    final meses = [
      'jan', 'fev', 'mar', 'abr', 'mai', 'jun',
      'jul', 'ago', 'set', 'out', 'nov', 'dez'
    ];
    return '${data.day} de ${meses[data.month - 1]} de ${data.year}';
  }
}

// Tela de galeria completa
class GaleriaCompletaScreen extends StatefulWidget {
  final List<String> fotos;
  final int initialIndex;

  const GaleriaCompletaScreen({
    super.key,
    required this.fotos,
    this.initialIndex = 0,
  });

  @override
  State<GaleriaCompletaScreen> createState() => _GaleriaCompletaScreenState();
}

class _GaleriaCompletaScreenState extends State<GaleriaCompletaScreen> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text('${_currentIndex + 1} / ${widget.fotos.length}'),
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.fotos.length,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        itemBuilder: (context, index) {
          return InteractiveViewer(
            child: Center(
              child: Image.network(
                widget.fotos[index],
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Center(
                  child: Icon(Icons.broken_image, color: Colors.white, size: 50),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}