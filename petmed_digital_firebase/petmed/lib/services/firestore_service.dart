import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─────────────────────────────────────────
  // PETS
  // ─────────────────────────────────────────

  // Estrutura no Firestore:
  //   usuarios/{uid}/pets/{petId}
  //   usuarios/{uid}/pets/{petId}/registros/{registroId}

  CollectionReference _petsRef(String uid) =>
      _db.collection('usuarios').doc(uid).collection('pets');

  // Stream em tempo real dos pets do tutor
  Stream<List<Pet>> streamPets(String uid) {
    return _petsRef(uid).snapshots().map((snap) {
      return snap.docs
          .map((doc) => Pet.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  // Adicionar pet
  Future<void> adicionarPet(String uid, Pet pet) async {
    await _petsRef(uid).add(pet.toMap());
  }

  // Atualizar pet
  Future<void> atualizarPet(String uid, Pet pet) async {
    await _petsRef(uid).doc(pet.id).update(pet.toMap());
  }

  // Remover pet (e todos os registros)
  Future<void> removerPet(String uid, String petId) async {
    // Remove registros primeiro
    final registros = await _registrosRef(uid, petId).get();
    for (final doc in registros.docs) {
      await doc.reference.delete();
    }
    await _petsRef(uid).doc(petId).delete();
  }

  // ─────────────────────────────────────────
  // REGISTROS (prontuário)
  // ─────────────────────────────────────────

  CollectionReference _registrosRef(String uid, String petId) =>
      _petsRef(uid).doc(petId).collection('registros');

  // Stream em tempo real dos registros de um pet
  Stream<List<Registro>> streamRegistros(String uid, String petId) {
    return _registrosRef(uid, petId)
        .orderBy('data', descending: true)
        .snapshots()
        .map((snap) {
      return snap.docs
          .map((doc) =>
              Registro.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  // Adicionar registro ao prontuário
  Future<void> adicionarRegistro(
      String uid, String petId, Registro registro) async {
    await _registrosRef(uid, petId).add(registro.toMap());
  }

  // Remover registro
  Future<void> removerRegistro(
      String uid, String petId, String registroId) async {
    await _registrosRef(uid, petId).doc(registroId).delete();
  }
}
