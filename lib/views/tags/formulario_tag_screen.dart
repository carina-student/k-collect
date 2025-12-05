import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/tag_model.dart';  
import '../../viewmodels/tag_viewmodel.dart';

class FormularioTagScreen extends StatefulWidget {
  final String userId;
  final Tag? tag; // Se for null, é criação; se não, é edição

  const FormularioTagScreen({
    super.key,
    required this.userId,
    this.tag,
  });

  @override
  State<FormularioTagScreen> createState() => _FormularioTagScreenState();
}

class _FormularioTagScreenState extends State<FormularioTagScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();

  bool get _isEdicao => widget.tag != null;
  
  // Cor selecionada
  Color _corSelecionada = Colors.blue;

  // Cores predefinidas
  final List<Color> _coresPredefinidas = [
    Colors.red,
    Colors.pink,
    Colors.purple,
    Colors.deepPurple,
    Colors.indigo,
    Colors.blue,
    Colors.lightBlue,
    Colors.cyan,
    Colors.teal,
    Colors.green,
    Colors.lightGreen,
    Colors.lime,
    Colors.yellow,
    Colors.amber,
    Colors.orange,
    Colors.deepOrange,
    Colors.brown,
    Colors.grey,
    Colors.blueGrey,
    Colors.black,
  ];

  @override
  void initState() {
    super.initState();
    // Se for edição, preencher os campos
    if (_isEdicao) {
      _nomeController.text = widget.tag!.nomeTag;  // Mudou de nome para nomeTag
      _corSelecionada = _parseColor(widget.tag!.cor ?? '#2196F3');
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    super.dispose();
  }

  // Converter string de cor para Color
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

  // Converter Color para string HEX
  String _colorToHex(Color color) {
    return '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
  }

  // Salvar tag
  Future<void> _salvarTag() async {
    if (_formKey.currentState!.validate()) {
      final tagViewModel = context.read<TagViewModel>();

      bool sucesso;

      if (_isEdicao) {
        // Atualizar tag existente
        sucesso = await tagViewModel.atualizarTag(
          tagId: widget.tag!.id!,
          userId: widget.userId,
          nomeTag: _nomeController.text.trim(),  // Mudou de nome: para nomeTag:
          cor: _colorToHex(_corSelecionada),
        );
      } else {
        // Criar nova tag
        sucesso = await tagViewModel.criarTag(
          userId: widget.userId,
          nomeTag: _nomeController.text.trim(),  // Mudou de nome: para nomeTag:
          cor: _colorToHex(_corSelecionada),
        );
      }

      if (mounted) {
        if (sucesso) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _isEdicao
                    ? 'Tag atualizada com sucesso!'
                    : 'Tag criada com sucesso!',
              ),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                tagViewModel.errorMessage ??
                    (_isEdicao ? 'Erro ao atualizar tag' : 'Erro ao criar tag'),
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
        title: Text(_isEdicao ? 'Editar Tag' : 'Nova Tag'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Preview da tag
              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: _corSelecionada,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.local_offer,
                    color: Colors.white,
                    size: 50,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Campo Nome da Tag
              TextFormField(
                controller: _nomeController,
                decoration: InputDecoration(
                  labelText: 'Nome da Tag *',
                  hintText: 'Ex: Favoritos, Autografado, Raro',
                  prefixIcon: const Icon(Icons.label),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Por favor, insira o nome da tag';
                  }
                  if (value.trim().length < 2) {
                    return 'O nome deve ter pelo menos 2 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Seletor de Cores
              Text(
                'Escolha uma Cor:',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),

              // Grid de cores
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: _coresPredefinidas.length,
                itemBuilder: (context, index) {
                  final cor = _coresPredefinidas[index];
                  final isSelected = _corSelecionada.value == cor.value;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _corSelecionada = cor;
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: cor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? Colors.black : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 30,
                            )
                          : null,
                    ),
                  );
                },
              ),
              const SizedBox(height: 32),

              // Botão Salvar
              Consumer<TagViewModel>(
                builder: (context, tagViewModel, child) {
                  return SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: tagViewModel.isLoading ? null : _salvarTag,
                      icon: tagViewModel.isLoading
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
                        tagViewModel.isLoading
                            ? 'Salvando...'
                            : (_isEdicao ? 'Salvar Alterações' : 'Criar Tag'),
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