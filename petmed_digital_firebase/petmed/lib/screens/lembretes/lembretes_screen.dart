import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/firestore_service.dart';

class LembretesScreen extends StatelessWidget {
  final String uid;
  final FirestoreService firestore;

  const LembretesScreen({super.key, required this.uid, required this.firestore});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Pet>>(
      stream: firestore.streamPets(uid),
      builder: (context, snap) {
        final pets = snap.data ?? [];

        if (pets.isEmpty) {
          return const Center(
            child: Text('Cadastre um pet para ver lembretes.',
                style: TextStyle(color: Colors.grey)),
          );
        }

        // Busca todos os registros com "proxima" data
        return FutureBuilder<List<_Lembrete>>(
          future: _buscarLembretes(pets),
          builder: (context, snapL) {
            final lembretes = snapL.data ?? [];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  color: const Color(0xFF1a7f5a),
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  child: const Text(
                    'Próximos compromissos',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
                if (lembretes.isEmpty)
                  const Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle_outline,
                              size: 64, color: Colors.green),
                          SizedBox(height: 12),
                          Text('Nenhum lembrete pendente!'),
                        ],
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: lembretes.length,
                      itemBuilder: (context, i) {
                        final l = lembretes[i];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFFe1f5ee),
                              child: Text(l.petEmoji),
                            ),
                            title: Text(l.titulo),
                            subtitle: Text(
                                '${l.petNome} · ${l.proxima}'),
                            trailing: const Icon(Icons.notifications_outlined,
                                color: Color(0xFF1a7f5a)),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  Future<List<_Lembrete>> _buscarLembretes(List<Pet> pets) async {
    final result = <_Lembrete>[];
    for (final pet in pets) {
      final registros =
          await firestore.streamRegistros(uid, pet.id).first;
      for (final r in registros) {
        if (r.proxima != null && r.proxima!.isNotEmpty) {
          result.add(_Lembrete(
            petNome: pet.nome,
            petEmoji: pet.emoji,
            titulo: r.titulo,
            proxima: r.proxima!,
          ));
        }
      }
    }
    return result;
  }
}

class _Lembrete {
  final String petNome;
  final String petEmoji;
  final String titulo;
  final String proxima;

  _Lembrete({
    required this.petNome,
    required this.petEmoji,
    required this.titulo,
    required this.proxima,
  });
}
