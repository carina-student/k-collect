import 'package:flutter/material.dart';
import 'package:k_collect/models/item_colecao_model.dart';
import 'package:provider/provider.dart';
import '../../models/colecao_model.dart';
import '../../models/tag_model.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/item_colecao_viewmodel.dart';
import '../../viewmodels/tag_viewmodel.dart';
import 'formulario_item_screen.dart';
import 'detalhes_item_screen.dart';

class DetalhesColecaoScreen extends StatefulWidget {
  final Colecao colecao;

  const DetalhesColecaoScreen({
    super.key,
    required this.colecao,
  });

  @override
  State<DetalhesColecaoScreen> createState() => _DetalhesColecaoScreenState();
}

class _DetalhesColecaoScreenState extends State<DetalhesColecaoScreen> {
  final TextEditingController _pesquisaController = TextEditingController();
  String _textoPesquisa = '';
  String _categoriaFiltro = 'Todas';
  List<String> _tagsFiltradas = [];
  bool _mostrandoFiltros = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authViewModel = context.read<AuthViewModel>();
      final itemViewModel = context.read<ItemColecaoViewModel>();
      final tagViewModel = context.read<TagViewModel>();
      
      if (authViewModel.currentUser != null) {
        itemViewModel.carregarItensPorColecao(widget.colecao.id!);
        tagViewModel.carregarTags(authViewModel.currentUser!.uid);
      }
    });
  }

  @override
  void dispose() {
    _pesquisaController.dispose();
    super.dispose();
  }

  List<ItemColecao> _filtrarItens(List<ItemColecao> itens) {
    List<ItemColecao> itensFiltrados = itens;

    if (_textoPesquisa.isNotEmpty) {
      itensFiltrados = itensFiltrados.where((item) {
        final nomeLower = item.nome.toLowerCase();
        final artistaLower = (item.artista ?? '').toLowerCase();
        final pesquisaLower = _textoPesquisa.toLowerCase();
        return nomeLower.contains(pesquisaLower) || artistaLower.contains(pesquisaLower);
      }).toList();
    }

    if (_categoriaFiltro != 'Todas') {
      itensFiltrados = itensFiltrados.where((item) => item.categoria == _categoriaFiltro).toList();
    }

    if (_tagsFiltradas.isNotEmpty) {
      itensFiltrados = itensFiltrados.where((item) {
        return _tagsFiltradas.every((tagId) => item.tags.contains(tagId));
      }).toList();
    }

    return itensFiltrados;
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    final itemViewModel = context.watch<ItemColecaoViewModel>();
    final tagViewModel = context.watch<TagViewModel>();
    final itensFiltrados = _filtrarItens(itemViewModel.itens);

    // 🔥 MEDIAQUERY
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.colecao.nomeColecao,
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: Icon(_mostrandoFiltros ? Icons.filter_alt : Icons.filter_alt_outlined),
            tooltip: 'Filtros',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () {
              setState(() {
                _mostrandoFiltros = !_mostrandoFiltros;
              });
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      // 🔥 SINGLECHILDSCROLLVIEW NO BODY
      body: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Descrição da coleção
            if (widget.colecao.descricaoColecao != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                child: Text(
                  widget.colecao.descricaoColecao!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 13,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

            // 🔥 BARRA DE PESQUISA COMPACTA
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: SizedBox(
                height: 40,
                child: TextField(
                  controller: _pesquisaController,
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: 'Pesquisar...',
                    hintStyle: const TextStyle(fontSize: 12),
                    prefixIcon: const Icon(Icons.search, size: 18),
                    suffixIcon: _textoPesquisa.isNotEmpty
                        ? IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: const Icon(Icons.clear, size: 16),
                            onPressed: () {
                              setState(() {
                                _pesquisaController.clear();
                                _textoPesquisa = '';
                              });
                            },
                          )
                        : null,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    isDense: true,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _textoPesquisa = value;
                    });
                  },
                ),
              ),
            ),

            // 🔥 FILTROS COM LIMITAÇÃO
            if (_mostrandoFiltros)
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: size.height * 0.25),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: _buildFiltros(tagViewModel),
                ),
              ),

            // 🔥 GRID COM SHRINKWRAP
            if (itemViewModel.isLoading)
              const Padding(
                padding: EdgeInsets.all(40.0),
                child: CircularProgressIndicator(),
              )
            else if (itensFiltrados.isEmpty)
              _buildEstadoVazio(context, authViewModel)
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: itensFiltrados.length,
                itemBuilder: (context, index) {
                  final item = itensFiltrados[index];
                  final tagsDoItem = tagViewModel.tags
                      .where((tag) => tag.id != null && item.tags.contains(tag.id!))
                      .take(2)
                      .toList();

                  return Card(
                    elevation: 2,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetalhesItemScreen(item: item),
                          ),
                        );
                      },
                      child: Stack(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 3,
                                child: Container(
                                  width: double.infinity,
                                  color: Theme.of(context).colorScheme.primaryContainer,
                                  child: item.fotos.isNotEmpty
                                      ? Image.network(
                                          item.fotos.first,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return _buildPlaceholderImagem(context);
                                          },
                                        )
                                      : _buildPlaceholderImagem(context),
                                ),
                              ),
                              
                              Expanded(
                                flex: 2,
                                child: Padding(
                                  padding: const EdgeInsets.all(6.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        item.nome,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      
                                      if (item.artista != null) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          item.artista!,
                                          style: const TextStyle(fontSize: 10, color: Colors.grey),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                      
                                      if (item.categoria != null) ...[
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: _getCategoryColor(item.categoria!).withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: _getCategoryColor(item.categoria!), width: 0.5),
                                          ),
                                          child: Text(
                                            item.categoria!,
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                              color: _getCategoryColor(item.categoria!),
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                      
                                      if (tagsDoItem.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: Row(
                                            children: tagsDoItem.map((tag) => Padding(
                                              padding: const EdgeInsets.only(right: 4),
                                              child: _buildTagChip(tag),
                                            )).toList(),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          
                          Positioned(
                            top: 4,
                            right: 4,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                shape: BoxShape.circle,
                              ),
                              child: PopupMenuButton(
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.more_vert, size: 16),
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'editar',
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.edit, size: 14),
                                        SizedBox(width: 6),
                                        Text('Editar', style: TextStyle(fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'deletar',
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.delete, size: 14, color: Colors.red),
                                        SizedBox(width: 6),
                                        Text('Deletar', style: TextStyle(fontSize: 12, color: Colors.red)),
                                      ],
                                    ),
                                  ),
                                ],
                                onSelected: (value) {
                                  if (value == 'editar') {
                                    _navegarParaFormularioItem(context, authViewModel.currentUser!.uid, item: item);
                                  } else if (value == 'deletar') {
                                    _confirmarDelecaoItem(context, item.id!, widget.colecao.id!);
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
      floatingActionButton: SizedBox(
        width: size.width * 0.5,
        height: 44,
        child: FloatingActionButton.extended(
          onPressed: () => _navegarParaFormularioItem(context, authViewModel.currentUser!.uid),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Adicionar', style: TextStyle(fontSize: 12)),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildFiltros(TagViewModel tagViewModel) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Categoria:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: ['Todas', 'Álbum', 'Photocard', 'Poster', 'Lightstick', 'Revista', 'DVD', 'Pelúcia', 'Outro']
                  .map((cat) => ChoiceChip(
                        label: Text(cat, style: const TextStyle(fontSize: 10)),
                        selected: _categoriaFiltro == cat,
                        onSelected: (sel) => setState(() => _categoriaFiltro = cat),
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                        labelPadding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                      ))
                  .toList(),
            ),
            
            if (tagViewModel.tags.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text('Tags:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: tagViewModel.tags.where((tag) => tag.id != null).map((tag) {
                  final isSelected = _tagsFiltradas.contains(tag.id!);
                  final tagColor = _parseColor(tag.cor ?? '#2196F3');

                  return FilterChip(
                    label: Text(tag.nomeTag, style: const TextStyle(fontSize: 10)),
                    selected: isSelected,
                    onSelected: (sel) {
                      setState(() {
                        if (sel) {
                          _tagsFiltradas.add(tag.id!);
                        } else {
                          _tagsFiltradas.remove(tag.id!);
                        }
                      });
                    },
                    backgroundColor: tagColor.withOpacity(0.1),
                    selectedColor: tagColor.withOpacity(0.3),
                    checkmarkColor: tagColor,
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                    labelPadding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  );
                }).toList(),
              ),
            ],
            
            if (_categoriaFiltro != 'Todas' || _tagsFiltradas.isNotEmpty) ...[
              const SizedBox(height: 8),
              Center(
                child: TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _categoriaFiltro = 'Todas';
                      _tagsFiltradas.clear();
                    });
                  },
                  icon: const Icon(Icons.clear_all, size: 14),
                  label: const Text('Limpar', style: TextStyle(fontSize: 11)),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    minimumSize: Size.zero,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEstadoVazio(BuildContext context, AuthViewModel authViewModel) {
    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        children: [
          Icon(Icons.inventory_2_outlined, size: 60, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            _textoPesquisa.isNotEmpty || _categoriaFiltro != 'Todas' || _tagsFiltradas.isNotEmpty
                ? 'Nenhum item encontrado'
                : 'Nenhum Item Ainda',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            _textoPesquisa.isNotEmpty || _categoriaFiltro != 'Todas' || _tagsFiltradas.isNotEmpty
                ? 'Ajuste os filtros'
                : 'Adicione o primeiro!',
            style: const TextStyle(fontSize: 13, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderImagem(BuildContext context) {
    return Center(
      child: Icon(
        Icons.image_outlined,
        size: 40,
        color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
      ),
    );
  }

  Widget _buildTagChip(Tag tag) {
    final tagColor = _parseColor(tag.cor ?? '#2196F3');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      constraints: const BoxConstraints(maxWidth: 60),
      decoration: BoxDecoration(
        color: tagColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: tagColor.withOpacity(0.3), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: tagColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              tag.nomeTag,
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w600,
                color: tagColor.withOpacity(0.9),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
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

  void _navegarParaFormularioItem(BuildContext context, String userId, {ItemColecao? item}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FormularioItemScreen(
          userId: userId,
          colecaoId: widget.colecao.id!,
          item: item,
        ),
      ),
    );
  }

  Future<void> _confirmarDelecaoItem(BuildContext context, String itemId, String colecaoId) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Deletar Item'),
        content: const Text('Tem certeza que deseja deletar este item?'),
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
      final sucesso = await itemViewModel.deletarItem(itemId, colecaoId);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(sucesso ? 'Item deletado!' : itemViewModel.errorMessage ?? 'Erro ao deletar'),
            backgroundColor: sucesso ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }
}