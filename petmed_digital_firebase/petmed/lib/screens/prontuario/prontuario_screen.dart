import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/firestore_service.dart';

class ProntuarioScreen extends StatelessWidget {
  final Pet pet;
  final String uid;
  final FirestoreService firestore;

  const ProntuarioScreen({
    super.key,
    required this.pet,
    required this.uid,
    required this.firestore,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${pet.nome} — Prontuário'),
      ),
      body: Column(
        children: [
          // Card do pet
          Container(
            color: const Color(0xFF1a7f5a),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Text(pet.emoji,
                        style: const TextStyle(fontSize: 48)),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(pet.nome,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('${pet.raca} · ${pet.sexo} · ${pet.idade} anos'),
                        Text('Peso: ${pet.peso} kg'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Lista de registros
          Expanded(
            child: StreamBuilder<List<Registro>>(
              stream: firestore.streamRegistros(uid, pet.id),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final registros = snap.data ?? [];

                if (registros.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.medical_information_outlined,
                            size: 64, color: Colors.grey),
                        SizedBox(height: 12),
                        Text('Nenhum registro ainda.',
                            style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: registros.length,
                  itemBuilder: (context, i) {
                    final r = registros[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(r.titulo,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15)),
                                Text(
                                  '${r.data.day.toString().padLeft(2, '0')}/${r.data.month.toString().padLeft(2, '0')}/${r.data.year}',
                                  style: const TextStyle(
                                      color: Colors.grey, fontSize: 12),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: r.tipoColor.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                r.tipoLabel,
                                style: TextStyle(
                                    fontSize: 11, color: r.tipoColor),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(r.descricao,
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 13)),
                            if (r.veterinario != null) ...[
                              const SizedBox(height: 4),
                              Text('Veterinário: ${r.veterinario}',
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.grey)),
                            ],
                            if (r.proxima != null) ...[
                              const SizedBox(height: 4),
                              Text('Próxima: ${r.proxima}',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF1a7f5a))),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarDialogRegistro(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _mostrarDialogRegistro(BuildContext context) {
    final tituloCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final vetCtrl = TextEditingController();
    final proximaCtrl = TextEditingController();
    TipoRegistro tipo = TipoRegistro.consulta;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
              16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Novo Registro',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              DropdownButtonFormField<TipoRegistro>(
                value: tipo,
                decoration: const InputDecoration(
                    labelText: 'Tipo', border: OutlineInputBorder()),
                items: TipoRegistro.values
                    .map((t) => DropdownMenuItem(
                        value: t, child: Text(t.name.toUpperCase())))
                    .toList(),
                onChanged: (v) => setModalState(() => tipo = v!),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: tituloCtrl,
                decoration: const InputDecoration(
                    labelText: 'Título', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                    labelText: 'Descrição', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: vetCtrl,
                decoration: const InputDecoration(
                    labelText: 'Veterinário (opcional)',
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: proximaCtrl,
                decoration: const InputDecoration(
                    labelText: 'Próxima data (opcional)',
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  final reg = Registro(
                    id: '',
                    petId: pet.id,
                    tipo: tipo,
                    titulo: tituloCtrl.text.trim(),
                    descricao: descCtrl.text.trim(),
                    data: DateTime.now(),
                    veterinario:
                        vetCtrl.text.isEmpty ? null : vetCtrl.text.trim(),
                    proxima: proximaCtrl.text.isEmpty
                        ? null
                        : proximaCtrl.text.trim(),
                  );
                  await firestore.adicionarRegistro(uid, pet.id, reg);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1a7f5a),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Salvar no Firestore'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
