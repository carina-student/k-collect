import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/colecao_model.dart';
import '../../viewmodels/colecao_viewmodel.dart';

class FormularioColecaoScreen extends StatefulWidget {
  final String userId;
  final Colecao? colecao; // Se for null, é criação; se não, é edição

  const FormularioColecaoScreen({
    super.key,
    required this.userId,
    this.colecao,
  });

  @override
  State<FormularioColecaoScreen> createState() => _FormularioColecaoScreenState();
}

class _FormularioColecaoScreenState extends State<FormularioColecaoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _descricaoController = TextEditingController();

  bool get _isEdicao => widget.colecao != null;

  @override
  void initState() {
    super.initState();
    // Se for edição, preencher os campos
    if (_isEdicao) {
      _nomeController.text = widget.colecao!.nomeColecao;
      _descricaoController.text = widget.colecao!.descricaoColecao ?? '';
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  Future<void> _salvarColecao() async {
    if (_formKey.currentState!.validate()) {
      final colecaoViewModel = context.read<ColecaoViewModel>();

      bool sucesso;
      
      if (_isEdicao) {
        // Atualizar coleção existente
        sucesso = await colecaoViewModel.atualizarColecao(
          colecaoId: widget.colecao!.id!,
          userId: widget.userId,
          nomeColecao: _nomeController.text.trim(),
          descricaoColecao: _descricaoController.text.trim().isEmpty
              ? null
              : _descricaoController.text.trim(),
          dataCriacao: widget.colecao!.dataCriacao,
        );
      } else {
        // Criar nova coleção
        sucesso = await colecaoViewModel.criarColecao(
          userId: widget.userId,
          nomeColecao: _nomeController.text.trim(),
          descricaoColecao: _descricaoController.text.trim().isEmpty
              ? null
              : _descricaoController.text.trim(),
        );
      }

      if (mounted) {
        if (sucesso) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _isEdicao
                    ? 'Coleção atualizada com sucesso!'
                    : 'Coleção criada com sucesso!',
              ),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop(); // Voltar para a tela anterior
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                colecaoViewModel.errorMessage ??
                    (_isEdicao
                        ? 'Erro ao atualizar coleção'
                        : 'Erro ao criar coleção'),
              ),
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
        title: Text(_isEdicao ? 'Editar Coleção' : 'Nova Coleção'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Ícone
              Center(
                child: Icon(
                  Icons.collections,
                  size: 80,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 32),

              // Campo Nome da Coleção
              TextFormField(
                controller: _nomeController,
                decoration: InputDecoration(
                  labelText: 'Nome da Coleção *',
                  hintText: 'Ex: Coleção BTS, BlackPink, etc.',
                  prefixIcon: const Icon(Icons.label),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Por favor, insira o nome da coleção';
                  }
                  if (value.trim().length < 3) {
                    return 'Nome muito curto (mínimo 3 caracteres)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Campo Descrição (opcional)
              TextFormField(
                controller: _descricaoController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Descrição (opcional)',
                  hintText: 'Descreva sua coleção...',
                  prefixIcon: const Icon(Icons.description),
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Botão Salvar
              Consumer<ColecaoViewModel>(
                builder: (context, colecaoViewModel, child) {
                  return SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: colecaoViewModel.isLoading ? null : _salvarColecao,
                      icon: colecaoViewModel.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(_isEdicao ? Icons.save : Icons.add),
                      label: Text(
                        colecaoViewModel.isLoading
                            ? 'Salvando...'
                            : (_isEdicao ? 'Salvar Alterações' : 'Criar Coleção'),
                        style: const TextStyle(fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Botão Cancelar
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}