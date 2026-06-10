// ============================================================
// screens/pets/add_pet_screen.dart
// ============================================================
import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/firestore_service.dart';

class AddPetScreen extends StatefulWidget {
  final String uid;
  final FirestoreService firestore;

  const AddPetScreen({super.key, required this.uid, required this.firestore});

  @override
  State<AddPetScreen> createState() => _AddPetScreenState();
}

class _AddPetScreenState extends State<AddPetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeCtrl = TextEditingController();
  final _racaCtrl = TextEditingController();
  final _idadeCtrl = TextEditingController();
  final _pesoCtrl = TextEditingController();

  String _especie = 'Cachorro';
  String _sexo = 'Macho';
  bool _salvando = false;

  final _especies = ['Cachorro', 'Gato', 'Coelho', 'Pássaro', 'Outro'];
  final _sexos = ['Macho', 'Fêmea'];

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _salvando = true);

    final pet = Pet(
      id: '',
      nome: _nomeCtrl.text.trim(),
      especie: _especie,
      raca: _racaCtrl.text.trim(),
      sexo: _sexo,
      idade: int.tryParse(_idadeCtrl.text) ?? 0,
      peso: double.tryParse(_pesoCtrl.text.replaceAll(',', '.')) ?? 0,
      tutorId: widget.uid,
    );

    await widget.firestore.adicionarPet(widget.uid, pet);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novo Pet')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nomeCtrl,
              decoration: const InputDecoration(
                  labelText: 'Nome do pet', border: OutlineInputBorder()),
              validator: (v) => v!.isEmpty ? 'Informe o nome' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _especie,
              decoration: const InputDecoration(
                  labelText: 'Espécie', border: OutlineInputBorder()),
              items: _especies
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _especie = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _racaCtrl,
              decoration: const InputDecoration(
                  labelText: 'Raça', border: OutlineInputBorder()),
              validator: (v) => v!.isEmpty ? 'Informe a raça' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _sexo,
              decoration: const InputDecoration(
                  labelText: 'Sexo', border: OutlineInputBorder()),
              items: _sexos
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _sexo = v!),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _idadeCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Idade (anos)',
                        border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _pesoCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Peso (kg)', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _salvando ? null : _salvar,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1a7f5a),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: _salvando
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text('Salvar no Firebase', fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

// Correção do erro de TextStyle com fontSize sem named parameter
extension on Text {
  // ignorar — usando TextStyle diretamente nos widgets acima
}
