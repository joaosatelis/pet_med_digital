import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../prontuario/prontuario_screen.dart';
import '../pets/add_pet_screen.dart';
import '../lembretes/lembretes_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _auth = AuthService();
  final _firestore = FirestoreService();
  int _tabIndex = 0;

  User get user => _auth.currentUser!;

  @override
  Widget build(BuildContext context) {
    final tabs = [
      _PetsTab(uid: user.uid, firestore: _firestore),
      LembretesScreen(uid: user.uid, firestore: _firestore),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.pets, size: 20),
            const SizedBox(width: 8),
            const Text('PetMed Digital'),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: PopupMenuButton(
              icon: CircleAvatar(
                backgroundColor: Colors.white24,
                child: Text(
                  (user.displayName ?? user.email ?? 'U')[0].toUpperCase(),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              itemBuilder: (_) => [
                PopupMenuItem(
                  child: Text(user.displayName ?? user.email ?? ''),
                  enabled: false,
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(value: 'logout', child: Text('Sair')),
              ],
              onSelected: (v) async {
                if (v == 'logout') await _auth.logout();
              },
            ),
          ),
        ],
      ),
      body: tabs[_tabIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.pets), label: 'Meus Pets'),
          NavigationDestination(
              icon: Icon(Icons.notifications_outlined), label: 'Lembretes'),
        ],
      ),
    );
  }
}

// ─── Aba de Pets ────────────────────────────────────────────

class _PetsTab extends StatelessWidget {
  final String uid;
  final FirestoreService firestore;

  const _PetsTab({required this.uid, required this.firestore});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<List<Pet>>(
        stream: firestore.streamPets(uid),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Erro: ${snap.error}'));
          }
          final pets = snap.data ?? [];

          if (pets.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.pets, size: 72, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('Nenhum pet cadastrado ainda.',
                      style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _irParaAddPet(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Adicionar pet'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: pets.length,
            itemBuilder: (context, i) {
              final pet = pets[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFe1f5ee),
                    child: Text(pet.emoji, style: const TextStyle(fontSize: 24)),
                  ),
                  title: Text(pet.nome,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                      '${pet.raca} · ${pet.sexo} · ${pet.idade} ano${pet.idade != 1 ? 's' : ''}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProntuarioScreen(
                            pet: pet, uid: uid, firestore: firestore),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _irParaAddPet(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _irParaAddPet(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddPetScreen(uid: uid, firestore: firestore),
      ),
    );
  }
}
