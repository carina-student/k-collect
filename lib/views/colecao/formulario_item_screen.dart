import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/item_colecao_model.dart';
import '../../models/tag_model.dart';
import '../../viewmodels/item_colecao_viewmodel.dart';
import '../../viewmodels/tag_viewmodel.dart';
import '../../services/image_upload_service.dart';

class FormularioItemScreen extends StatefulWidget {
  final String userId;
  final String colecaoId;
  final ItemColecao? item;

  const FormularioItemScreen({
    super.key,
    required this.userId,
    required this.colecaoId,
    this.item,
  });

  @override
  State<FormularioItemScreen> createState() => _FormularioItemScreenState();
}

class _FormularioItemScreenState extends State<FormularioItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _artistaController = TextEditingController();
  final _descricaoController = TextEditingController();
  
  String _categoriaSelecionada = 'Álbum';
  bool get _isEdicao => widget.item != null;
  
  // Fotos
  final ImagePicker _picker = ImagePicker();
  final ImageUploadService _uploadService = ImageUploadService();
  List<String> _fotosExistentes = [];
  List<XFile> _novasFotos = [];
  bool _isUploading = false;
  
  // Tags
  List<String> _tagsSelecionadas = [];

  @override
  void initState() {
    super.initState();
    if (_isEdicao) {
      _nomeController.text = widget.item!.nome;
      _artistaController.text = widget.item!.artista ?? '';
      _categoriaSelecionada = widget.item!.categoria ?? 'Álbum';
      _descricaoController.text = widget.item!.descricao ?? '';
      _fotosExistentes = List.from(widget.item!.fotos);
      _tagsSelecionadas = List.from(widget.item!.tags);
    }
    
    // Carregar tags disponíveis
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TagViewModel>().carregarTags(widget.userId);
    });
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _artistaController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  Future<void> _escolherDaGaleria() async {
    if (_fotosExistentes.length + _novasFotos.length >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Máximo de 5 fotos permitidas')),
      );
      return;
    }

    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );

    if (image != null) {
      setState(() {
        _novasFotos.add(image);
      });
    }
  }

  Future<void> _tirarFoto() async {
    if (_fotosExistentes.length + _novasFotos.length >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Máximo de 5 fotos permitidas')),
      );
      return;
    }

    final XFile? image = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );

    if (image != null) {
      setState(() {
        _novasFotos.add(image);
      });
    }
  }

  void _mostrarOpcoesFoto() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Escolher da Galeria'),
              onTap: () {
                Navigator.pop(context);
                _escolherDaGaleria();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Tirar Foto'),
              onTap: () {
                Navigator.pop(context);
                _tirarFoto();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<List<String>> _fazerUploadNovasFotos() async {
    if (_novasFotos.isEmpty) return [];

    setState(() {
      _isUploading = true;
    });

    final List<String> urlsNovasFotos = [];

    for (int i = 0; i < _novasFotos.length; i++) {
      final file = _novasFotos[i];
      
      try {
        final fileName = 'foto_${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
        
        final url = await _uploadService.uploadImage(
          userId: widget.userId,
          itemId: widget.item?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
          imageFile: await file.readAsBytes(),
          fileName: fileName,
        );
        
        if (url != null) {
          urlsNovasFotos.add(url);
        }
      } catch (e) {
        print('Erro ao fazer upload da foto $i: $e');
      }
    }

    setState(() {
      _isUploading = false;
    });

    return urlsNovasFotos;
  }

  Future<void> _salvarItem() async {
    if (_formKey.currentState!.validate()) {
      final itemViewModel = context.read<ItemColecaoViewModel>();

      List<String> todasFotos = List.from(_fotosExistentes);
      
      if (_novasFotos.isNotEmpty) {
        final novasUrls = await _fazerUploadNovasFotos();
        todasFotos.addAll(novasUrls);
      }

      bool sucesso;

      if (_isEdicao) {
        sucesso = await itemViewModel.atualizarItem(
          itemId: widget.item!.id!,
          userId: widget.userId,
          colecaoId: widget.colecaoId,
          nome: _nomeController.text.trim(),
          categoria: _categoriaSelecionada,
          artista: _artistaController.text.trim().isEmpty ? null : _artistaController.text.trim(),
          descricao: _descricaoController.text.trim().isEmpty ? null : _descricaoController.text.trim(),
          fotos: todasFotos,
          tags: _tagsSelecionadas,
          dataAdicao: widget.item!.dataAdicao,
        );
      } else {
        // Criar novo item
        sucesso = await itemViewModel.criarItem(
          userId: widget.userId,
          colecaoId: widget.colecaoId,
          nome: _nomeController.text.trim(),
          categoria: _categoriaSelecionada,
          artista: _artistaController.text.trim().isEmpty ? null : _artistaController.text.trim(),
          descricao: _descricaoController.text.trim().isEmpty ? null : _descricaoController.text.trim(),
          fotos: todasFotos,
          tags: _tagsSelecionadas,
        );
      }

      if (mounted) {
        if (sucesso) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_isEdicao ? 'Item atualizado!' : 'Item criado!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(itemViewModel.errorMessage ?? 'Erro ao salvar item'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tagViewModel = context.watch<TagViewModel>();
    
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdicao ? 'Editar Item' : 'Novo Item'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nomeController,
                decoration: InputDecoration(
                  labelText: 'Nome do Item *',
                  prefixIcon: const Icon(Icons.label),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Insira o nome do item';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _artistaController,
                decoration: InputDecoration(
                  labelText: 'Artista/Grupo',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              
              DropdownButtonFormField<String>(
                value: _categoriaSelecionada,
                decoration: InputDecoration(
                  labelText: 'Categoria *',
                  prefixIcon: const Icon(Icons.category),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: ['Álbum', 'Photocard', 'Poster', 'Lightstick', 'Revista', 'DVD', 'Pelúcia', 'Outro']
                    .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                    .toList(),
                onChanged: (value) => setState(() => _categoriaSelecionada = value!),
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _descricaoController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Descrição',
                  prefixIcon: const Icon(Icons.description),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 24),
              
              // Seção de Fotos
              _buildSecaoFotos(),
              const SizedBox(height: 24),
              
              // Seção de Tags
              _buildSecaoTags(tagViewModel),
              const SizedBox(height: 32),
              
              Consumer<ItemColecaoViewModel>(
                builder: (context, vm, child) {
                  return SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: (vm.isLoading || _isUploading) ? null : _salvarItem,
                      icon: (vm.isLoading || _isUploading)
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Icon(_isEdicao ? Icons.save : Icons.add),
                      label: Text(
                        (vm.isLoading || _isUploading) ? 'Salvando...' : (_isEdicao ? 'Salvar' : 'Adicionar Item'),
                        style: const TextStyle(fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSecaoFotos() {
    final totalFotos = _fotosExistentes.length + _novasFotos.length;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.photo_camera),
                    SizedBox(width: 8),
                    Text('Fotos', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
                Text('$totalFotos/5', style: TextStyle(color: Colors.grey[600])),
              ],
            ),
            const SizedBox(height: 16),
            
            if (totalFotos > 0)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: totalFotos,
                itemBuilder: (context, index) {
                  if (index < _fotosExistentes.length) {
                    return _buildFotoExistente(_fotosExistentes[index], index);
                  } else {
                    return _buildNovaFoto(_novasFotos[index - _fotosExistentes.length], index - _fotosExistentes.length);
                  }
                },
              ),
            
            if (totalFotos > 0) const SizedBox(height: 16),
            
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: totalFotos < 5 ? _mostrarOpcoesFoto : null,
                icon: const Icon(Icons.add_photo_alternate),
                label: const Text('Adicionar Foto'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFotoExistente(String url, int index) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            url,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: Colors.grey[300],
              child: const Icon(Icons.broken_image),
            ),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: () {
              setState(() {
                _fotosExistentes.removeAt(index);
              });
            },
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNovaFoto(XFile file, int index) {
    return FutureBuilder<Uint8List>(
      future: file.readAsBytes(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(child: CircularProgressIndicator()),
          );
        }
        
        return Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.memory(
                snapshot.data!,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _novasFotos.removeAt(index);
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 16),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSecaoTags(TagViewModel tagViewModel) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.local_offer),
                SizedBox(width: 8),
                Text('Tags', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            
            if (tagViewModel.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (tagViewModel.tags.isEmpty)
              Text(
                'Nenhuma tag disponível. Crie tags na aba Tags!',
                style: TextStyle(color: Colors.grey[600]),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: tagViewModel.tags
                    .where((tag) => tag.id != null)
                    .map((tag) {
                  final isSelected = _tagsSelecionadas.contains(tag.id!);
                  final tagColor = _parseColor(tag.cor ?? '#2196F3');
                  
                  return FilterChip(
                    label: Text(tag.nomeTag),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _tagsSelecionadas.add(tag.id!);
                        } else {
                          _tagsSelecionadas.remove(tag.id!);
                        }
                      });
                    },
                    avatar: isSelected ? const Icon(Icons.check, size: 16) : null,
                    backgroundColor: tagColor.withOpacity(0.1),
                    selectedColor: tagColor.withOpacity(0.3),
                    checkmarkColor: tagColor,
                    labelStyle: TextStyle(
                      color: isSelected ? tagColor : Colors.grey[700],
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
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