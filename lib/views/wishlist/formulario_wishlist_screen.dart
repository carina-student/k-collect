import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/wishlist_model.dart';
import '../../viewmodels/wishlist_viewmodel.dart';

class FormularioWishlistScreen extends StatefulWidget {
  final String userId;
  final WishlistItem? item;

  const FormularioWishlistScreen({
    super.key,
    required this.userId,
    this.item,
  });

  @override
  State<FormularioWishlistScreen> createState() => _FormularioWishlistScreenState();
}

class _FormularioWishlistScreenState extends State<FormularioWishlistScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _categoriaController = TextEditingController();
  final _artistaController = TextEditingController();
  final _observacoesController = TextEditingController();

  bool get _isEdicao => widget.item != null;
  bool _adquirido = false;

  @override
  void initState() {
    super.initState();
    if (_isEdicao) {
      _nomeController.text = widget.item!.nome;
      _descricaoController.text = widget.item!.descricao ?? '';
      _categoriaController.text = widget.item!.categoria ?? '';
      _artistaController.text = widget.item!.artista ?? '';
      _observacoesController.text = widget.item!.observacoes ?? '';
      _adquirido = widget.item!.adquirido;
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _descricaoController.dispose();
    _categoriaController.dispose();
    _artistaController.dispose();
    _observacoesController.dispose();
    super.dispose();
  }

  Future<void> _salvarItem() async {
    if (_formKey.currentState!.validate()) {
      final wishlistViewModel = context.read<WishlistViewModel>();

      bool sucesso;

      if (_isEdicao) {
        sucesso = await wishlistViewModel.atualizarItem(
          itemId: widget.item!.id!,
          userId: widget.userId,
          nome: _nomeController.text.trim(),
          descricao: _descricaoController.text.trim().isEmpty ? null : _descricaoController.text.trim(),
          categoria: _categoriaController.text.trim().isEmpty ? null : _categoriaController.text.trim(),
          artista: _artistaController.text.trim().isEmpty ? null : _artistaController.text.trim(),
          observacoes: _observacoesController.text.trim().isEmpty ? null : _observacoesController.text.trim(),
          tags: widget.item!.tags,
          dataAdicao: widget.item!.dataAdicao,
          adquirido: _adquirido,
        );
      } else {
        sucesso = await wishlistViewModel.adicionarItem(
          userId: widget.userId,
          nome: _nomeController.text.trim(),
          descricao: _descricaoController.text.trim().isEmpty ? null : _descricaoController.text.trim(),
          categoria: _categoriaController.text.trim().isEmpty ? null : _categoriaController.text.trim(),
          artista: _artistaController.text.trim().isEmpty ? null : _artistaController.text.trim(),
          observacoes: _observacoesController.text.trim().isEmpty ? null : _observacoesController.text.trim(),
          tags: [],
        );
      }

      if (mounted) {
        if (sucesso) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_isEdicao ? 'Item atualizado!' : 'Item adicionado!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(wishlistViewModel.errorMessage ?? 'Erro ao salvar'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  hintText: 'Ex: Album MAXIDENT',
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
                  hintText: 'Ex: Stray Kids',
                  prefixIcon: const Icon(Icons.people),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _categoriaController,
                decoration: InputDecoration(
                  labelText: 'Categoria',
                  hintText: 'Ex: Álbum, Photocard',
                  prefixIcon: const Icon(Icons.category),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _descricaoController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Descrição',
                  hintText: 'Detalhes do item...',
                  prefixIcon: const Icon(Icons.description),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _observacoesController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Observações',
                  hintText: 'Preço, onde comprar, etc...',
                  prefixIcon: const Icon(Icons.note),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              
              SwitchListTile(
                title: const Text('Item Adquirido'),
                subtitle: const Text('Marque se já comprou este item'),
                value: _adquirido,
                onChanged: (value) {
                  setState(() {
                    _adquirido = value;
                  });
                },
                secondary: Icon(
                  _adquirido ? Icons.check_circle : Icons.favorite,
                  color: _adquirido ? Colors.green : Colors.pink,
                ),
              ),
              const SizedBox(height: 32),
              
              Consumer<WishlistViewModel>(
                builder: (context, vm, child) {
                  return SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: vm.isLoading ? null : _salvarItem,
                      icon: vm.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Icon(_isEdicao ? Icons.save : Icons.add),
                      label: Text(
                        vm.isLoading ? 'Salvando...' : (_isEdicao ? 'Salvar' : 'Adicionar'),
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
              
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}