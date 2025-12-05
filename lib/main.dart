import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'firebase_options.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/colecao_viewmodel.dart';
import 'viewmodels/item_colecao_viewmodel.dart';
import 'viewmodels/wishlist_viewmodel.dart';
import 'viewmodels/tag_viewmodel.dart';
import 'views/auth/login_screen.dart';
import 'views/auth/register_screen.dart';
import 'views/auth/forgot_password_screen.dart';
import 'views/colecao/colecao_tab.dart';
import 'views/colecao/formulario_colecao_screen.dart';
import 'views/tags/tags_tab.dart';
import 'views/wishlist/wishlist_tab.dart';  
import 'views/inicio/dashboard_tab.dart';
import 'themes/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => ColecaoViewModel()),
        ChangeNotifierProvider(create: (_) => ItemColecaoViewModel()),
        ChangeNotifierProvider(create: (_) => WishlistViewModel()),
        ChangeNotifierProvider(create: (_) => TagViewModel()),
      ],
      child: MaterialApp(
        title: 'K-Collect',
        debugShowCheckedModeBanner: false,
        theme: KCollectTheme.lightTheme,
        darkTheme: KCollectTheme.darkTheme,
        themeMode: ThemeMode.light, 
        home: Consumer<AuthViewModel>(
          builder: (context, authViewModel, child) {
            if (authViewModel.isLoading) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            
            if (authViewModel.currentUser != null) {
              return const HomeScreen();
            }
            
            return const LoginScreen();
          },
        ),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/forgot-password': (context) => const ForgotPasswordScreen(),
          '/home': (context) => const HomeScreen(),
        },
      ),
    );
  }
}

// Tela Home com navegação inferior
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  // Lista de telas para cada aba
  final List<Widget> _screens = [
    const DashboardTab(),
    const ColecaoTab(),
    const TagsTab(),
    const WishlistTab(),
    const PerfilTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(6),
              child: Image.asset(
                'assets/images/patinha.jpeg',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Text('🐾', style: TextStyle(fontSize: 16)),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            const Text('K-Collect'),
          ],
        ),
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.collections_outlined),
            selectedIcon: Icon(Icons.collections),
            label: 'Coleções',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_offer_outlined),
            selectedIcon: Icon(Icons.local_offer),
            label: 'Tags',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Wishlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
      floatingActionButton: _buildContextualFAB(context, authViewModel),
    );
  }

  // FAB contextual - muda baseado na aba
  Widget? _buildContextualFAB(BuildContext context, AuthViewModel authViewModel) {
    if (authViewModel.currentUser == null) return null;

    switch (_currentIndex) {
      case 0: // Aba Início
        return null;

      case 1: // Aba Coleção
        return FloatingActionButton.extended(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => FormularioColecaoScreen(
                  userId: authViewModel.currentUser!.uid,
                ),
              ),
            );
          },
          icon: const Icon(Icons.add),
          label: const Text('Adicionar Coleção'),
        );

      case 2: // Aba Tags
        return null;

      case 3: // Aba Wishlist
        return null;

      case 4: // Aba Perfil
        return null;

      default:
        return null;
    }
  }
}

// ==================== ABA PERFIL CORRIGIDA ====================
class PerfilTab extends StatefulWidget {
  const PerfilTab({super.key});

  @override
  State<PerfilTab> createState() => _PerfilTabState();
}

class _PerfilTabState extends State<PerfilTab> {
  @override
  void initState() {
    super.initState();
  }

  // 🔥 CORRIGIDO: Escolher foto e fazer upload
  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      
      final escolha = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Escolher foto'),
          content: const Text('De onde você quer escolher a foto?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, 'camera'),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.camera_alt),
                  SizedBox(width: 8),
                  Text('Câmera'),
                ],
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, 'galeria'),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.photo_library),
                  SizedBox(width: 8),
                  Text('Galeria'),
                ],
              ),
            ),
          ],
        ),
      );

      if (escolha == null) return;

      final XFile? image = await picker.pickImage(
        source: escolha == 'camera' ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );

      if (image != null && mounted) {
        // 🔥 NOVO: Mostrar loading
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );

        // 🔥 NOVO: Fazer upload para Firebase
        final authViewModel = context.read<AuthViewModel>();
        final sucesso = await authViewModel.updateProfilePhoto(File(image.path));

        if (mounted) {
          Navigator.pop(context); // Fechar loading

          if (sucesso) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Foto atualizada com sucesso! 📸'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 2),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Erro ao salvar foto'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao escolher foto: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _mostrarTutorial() async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.help_outline, color: Colors.pink),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Como usar o K-Collect',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTutorialItem(
                  '📊 Início',
                  'Veja estatísticas da sua coleção e itens recentes',
                ),
                const SizedBox(height: 16),
                _buildTutorialItem(
                  '📚 Coleção',
                  'Organize seus itens em coleções. Toque no + para adicionar!',
                ),
                const SizedBox(height: 16),
                _buildTutorialItem(
                  '🏷️ Tags',
                  'Crie tags para organizar melhor seus itens',
                ),
                const SizedBox(height: 16),
                _buildTutorialItem(
                  '💖 Wishlist',
                  'Adicione itens que você deseja ter na sua coleção',
                ),
                const SizedBox(height: 16),
                _buildTutorialItem(
                  '👤 Perfil',
                  'Altere sua foto, escolha o tema e faça logout',
                ),
                const Divider(height: 32),
                const Text(
                  '💡 Dica: Toque no avatar para alterar sua foto de perfil!',
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendi! 💖'),
          ),
        ],
      ),
    );
  }

  Widget _buildTutorialItem(String titulo, String descricao) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          descricao,
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();

    final email = authViewModel.currentUser?.email ?? 'Usuário';
    final nome = email.split('@').first;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            
            // 🔥 AVATAR CORRIGIDO - Usa photoURL do Firebase
            GestureDetector(
              onTap: _pickImage,
              child: Stack(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      shape: BoxShape.circle,
                      image: authViewModel.currentUser?.photoURL != null
                          ? DecorationImage(
                              image: NetworkImage(authViewModel.currentUser!.photoURL!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: authViewModel.currentUser?.photoURL == null
                        ? Icon(
                            Icons.person,
                            size: 60,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Text(
              nome,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),

            Text(
              email,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),

            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.help),
                    title: const Text('Ajuda'),
                    subtitle: const Text('Como usar o app'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: _mostrarTutorial,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final confirmar = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Sair'),
                      content: const Text('Deseja realmente sair da sua conta?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('Cancelar'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.red,
                          ),
                          child: const Text('Sair'),
                        ),
                      ],
                    ),
                  );

                  if (confirmar == true && context.mounted) {
                    await authViewModel.signOut();
                    if (context.mounted) {
                      Navigator.of(context).pushReplacementNamed('/login');
                    }
                  }
                },
                icon: const Icon(Icons.logout),
                label: const Text(
                  'Sair',
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}