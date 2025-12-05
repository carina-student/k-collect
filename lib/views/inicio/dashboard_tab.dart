import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/colecao_viewmodel.dart';
import '../../viewmodels/item_colecao_viewmodel.dart';
import '../../viewmodels/tag_viewmodel.dart';
import '../colecao/detalhes_item_screen.dart';

class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  int _totalItens = 0;
  List<dynamic> _todosOsItens = []; //  Lista para todos os itens
  
  // 💖 FRASES MOTIVACIONAIS ALEATÓRIAS
  final List<String> _frasesMotivacionais = [
    'Continue colecionando suas memórias! 💖',
    'Cada item conta uma história especial! ✨',
    'Sua coleção está incrível! 🌟',
    'Organize com amor e dedicação! 💕',
    'Seus tesouros merecem brilhar! 🎉',
    'A paixão move colecionadores! 🔥',
    'Sua coleção é única como você! 🦄',
    'Preserve suas lembranças favoritas! 📸',
    'Cada peça tem seu valor especial! 💎',
    'Continue expandindo sua coleção! 🚀',
    'Sua dedicação vale a pena! 🏆',
    'Registre cada momento especial! 📝',
    'Sua coleção cresce com você! 🌱',
    'Organize e aprecie suas conquistas! 🎯',
    'Suas memórias são preciosas! 💝',
  ];
  
  late String _fraseAtual;

  @override
  void initState() {
    super.initState();
    // Escolhe uma frase aleatória ao iniciar
    _fraseAtual = _frasesMotivacionais[Random().nextInt(_frasesMotivacionais.length)];
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    final authViewModel = context.read<AuthViewModel>();
    if (authViewModel.currentUser != null) {
      final userId = authViewModel.currentUser!.uid;
      
      // Carregar coleções
      await context.read<ColecaoViewModel>().carregarColecoes(userId);
      
      // Carregar tags
      await context.read<TagViewModel>().carregarTags(userId);
      
      // Carregar TODOS os itens de TODAS as coleções
      final colecaoViewModel = context.read<ColecaoViewModel>();
      final itemViewModel = context.read<ItemColecaoViewModel>();
      
      List<dynamic> todosOsItens = []; //  Lista local temporária
      int totalItens = 0;
      
      // Para cada coleção, carregar seus itens
      for (var colecao in colecaoViewModel.colecoes) {
        if (colecao.id != null) {
          await itemViewModel.carregarItensPorColecao(colecao.id!);
          
          //  Adicionar itens à lista local
          todosOsItens.addAll(itemViewModel.itens);
          
          // Contar itens desta coleção
          final itensDestaColecao = itemViewModel.itens.length; 
          totalItens += itensDestaColecao;
          print('📦 Coleção ${colecao.nomeColecao}: $itensDestaColecao itens');
        }
      }
      
      //  Atualizar estado com total de itens E lista completa
      if (mounted) {
        setState(() {
          _totalItens = totalItens;
          _todosOsItens = todosOsItens;
          _fraseAtual = _frasesMotivacionais[Random().nextInt(_frasesMotivacionais.length)];
        });
      }
      
      print('✅ Total de itens carregados: $_totalItens');
      print('✅ Itens únicos na lista: ${todosOsItens.length}'); 
    }
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    final colecaoViewModel = context.watch<ColecaoViewModel>();
    final itemViewModel = context.watch<ItemColecaoViewModel>();
    final tagViewModel = context.watch<TagViewModel>();

    final userName = authViewModel.currentUser?.email?.split('@')[0] ?? 'Colecionador';

    if (colecaoViewModel.isLoading || tagViewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _carregarDados,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header com gatinho e bem-vindo
            _buildWelcomeHeader(context, userName),
            const SizedBox(height: 24),

            // Dashboard title
            _buildDashboardTitle(context),
            const SizedBox(height: 16),

            // Cards de estatísticas
            _buildStatsCards(colecaoViewModel, tagViewModel),
            const SizedBox(height: 24),

          
            if (_todosOsItens.isNotEmpty) ...[
              _buildCategorySection(itemViewModel),
              const SizedBox(height: 24),
            ],

            // Estado vazio se não tiver nada
            if (colecaoViewModel.colecoes.isEmpty && 
                _totalItens == 0 && 
                tagViewModel.tags.isEmpty)
              _buildEmptyState(context),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader(BuildContext context, String userName) {
    return Card(
      elevation: 3,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              Theme.of(context).colorScheme.primaryContainer,
              Theme.of(context).colorScheme.secondaryContainer,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            // Gatinho - IMAGEM
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/gato.jpeg',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    // Fallback para emoji se a imagem não carregar
                    print('❌ Erro ao carregar imagem do gatinho: $error');
                    return const Center(
                      child: Text(
                        '😺',
                        style: TextStyle(fontSize: 50),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Texto
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ✅ TEXTO MENOR para caber em uma linha
                  Text(
                    'Bem-vindo ao K-Collect!',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 18, // ✅ Reduzido de titleLarge
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Olá, $userName! 👋',
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // ✅ FRASE MOTIVACIONAL ALEATÓRIA
                  Text(
                    _fraseAtual,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardTitle(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.dashboard_rounded,
          size: 24,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 8),
        Text(
          'Dashboard',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  Widget _buildStatsCards(
    ColecaoViewModel colecaoViewModel,
    TagViewModel tagViewModel,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            context: context,
            icon: Icons.collections,
            title: 'Coleções',
            value: colecaoViewModel.colecoes.length.toString(),
            color: Colors.purple,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context: context,
            icon: Icons.inventory_2,
            title: 'Itens',
            value: _totalItens.toString(),
            color: Colors.pink,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context: context,
            icon: Icons.local_offer,
            title: 'Tags',
            value: tagViewModel.tags.length.toString(),
            color: Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  
  Widget _buildCategorySection(ItemColecaoViewModel itemViewModel) {
    final categorias = _contarPorCategoria(_todosOsItens);

    if (categorias.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '📊 Itens por Categoria',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: categorias.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: _buildCategoryBar(entry.key, entry.value, _todosOsItens.length),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryBar(String categoria, int count, int total) {
    final percentage = total > 0 ? (count / total * 100).toInt() : 0;
    final color = _getCategoryColor(categoria);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(_getCategoryIcon(categoria), size: 16, color: color),
                const SizedBox(width: 8),
                Text(
                  categoria,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
            Text(
              '$count ($percentage%)',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: total > 0 ? count / total : 0,
            minHeight: 8,
            backgroundColor: color.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              '📦',
              style: TextStyle(fontSize: 80),
            ),
            const SizedBox(height: 16),
            Text(
              'Comece sua coleção!',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Adicione coleções, itens e tags para ver suas estatísticas aqui!',
              style: TextStyle(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Helpers
  Map<String, int> _contarPorCategoria(List itens) {
    final Map<String, int> categorias = {};
    for (var item in itens) {
      final categoria = item.categoria ?? 'Outro';
      categorias[categoria] = (categorias[categoria] ?? 0) + 1;
    }
    return categorias;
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
        return Icons.movie; 
      case 'Pelúcia':
        return Icons.pets;
      default:
        return Icons.star;
    }
  }
}