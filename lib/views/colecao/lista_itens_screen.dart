import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/colecao_model.dart';
import '../../models/item_colecao_model.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/item_colecao_viewmodel.dart';
import '../../viewmodels/tag_viewmodel.dart';
import 'formulario_item_screen.dart';
import 'detalhes_item_screen.dart';
import '../../widgets/item_card.dart';

class ListaItensScreen extends StatefulWidget {
  final Colecao colecao;

  const ListaItensScreen({
    super.key,
    required this.colecao,
  });

  @override
  State<ListaItensScreen> createState() => _ListaItensScreenState();
}

class _ListaItensScreenState extends State<ListaItensScreen> {
  final TextEditingController _pesquisaController = TextEditingController();
  String _textoPesquisa = '';
  String _categoriaFiltro = 'Todas';
  List<String> _tagsFiltradas = [];
  bool _mostrandoFiltros = false;

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  @override
  void dispose() {
    _pesquisaController.dispose();
    super.dispose();
  }

  Future<void> _carregarDados() async {
    final authViewModel = context.read<AuthViewModel>();
    final itemViewModel = context.read<ItemColecaoViewModel>();
    final tagViewModel = context.read<TagViewModel>();
    
    if (authViewModel.currentUser != null) {
      await itemViewModel.carregarItensPorColecao(widget.colecao.id!);
      await tagViewModel.carregarTags(authViewModel.currentUser!.uid);
    }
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

    // 🔥 V3 ULTRA RADICAL - PEGANDO TUDO
    final size = MediaQuery.of(context).size;
    final padding = MediaQuery.of(context).padding;
    final viewInsets = MediaQuery.of(context).viewInsets;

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
      // 🔥 V3: BODY = SINGLECHILDSCROLLVIEW DIRETO
      body: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: size.height - padding.top - padding.bottom - 56 - viewInsets.bottom - 80,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 🔥 PESQUISA - SUPER COMPACTO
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
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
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

              // 🔥 FILTROS - COM LIMITAÇÃO MÁXIMA
              if (_mostrandoFiltros)
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: size.height * 0.25),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: _buildFiltros(tagViewModel),
                  ),
                ),

              // 🔥 LISTA - DENTRO DO SCROLL
              if (itemViewModel.isLoading)
                const Padding(
                  padding: EdgeInsets.all(40.0),
                  child: CircularProgressIndicator(),
                )
              else if (itensFiltrados.isEmpty)
                _buildEstadoVazio()
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
                  itemCount: itensFiltrados.length,
                  itemBuilder: (context, index) {
                    final item = itensFiltrados[index];
                    return ItemCard(
                      item: item,
                      tagsDisponiveis: tagViewModel.tags,
                      onTap: () => _navegarParaDetalhes(item),
                      onEdit: () => _navegarParaFormulario(authViewModel.currentUser!.uid, item: item),
                      onDelete: () => _confirmarDelecao(item.id!, widget.colecao.id!),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
      // 🔥 FAB
      floatingActionButton: SizedBox(
        width: size.width * 0.5,
        height: 44,
        child: FloatingActionButton.extended(
          onPressed: () => _navegarParaFormulario(authViewModel.currentUser!.uid),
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

  Widget _buildEstadoVazio() {
    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        children: [
          Icon(Icons.inventory_2_outlined, size: 60, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            _textoPesquisa.isNotEmpty || _categoriaFiltro != 'Todas' || _tagsFiltradas.isNotEmpty
                ? 'Nenhum item encontrado'
                : 'Nenhum item',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            _textoPesquisa.isNotEmpty || _categoriaFiltro != 'Todas' || _tagsFiltradas.isNotEmpty
                ? 'Ajuste os filtros'
                : 'Adicione o primeiro!',
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _navegarParaFormulario(String userId, {ItemColecao? item}) {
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

  void _navegarParaDetalhes(ItemColecao item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetalhesItemScreen(item: item),
      ),
    );
  }

  Future<void> _confirmarDelecao(String itemId, String colecaoId) async {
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

    if (confirmar == true && mounted) {
      final itemViewModel = context.read<ItemColecaoViewModel>();
      final sucesso = await itemViewModel.deletarItem(itemId, colecaoId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(sucesso ? 'Item deletado!' : 'Erro ao deletar'),
            backgroundColor: sucesso ? Colors.green : Colors.red,
          ),
        );
      }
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
}