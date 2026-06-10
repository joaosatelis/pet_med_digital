// ============================================================
// models/pet.dart
// ============================================================

class Pet {
  final String id;
  final String nome;
  final String especie;
  final String raca;
  final String sexo;
  final int idade;
  final double peso;
  final String tutorId; // uid do Firebase Auth

  Pet({
    required this.id,
    required this.nome,
    required this.especie,
    required this.raca,
    required this.sexo,
    required this.idade,
    required this.peso,
    required this.tutorId,
  });

  // Converte Firestore → objeto
  factory Pet.fromMap(String id, Map<String, dynamic> map) {
    return Pet(
      id: id,
      nome: map['nome'] ?? '',
      especie: map['especie'] ?? '',
      raca: map['raca'] ?? '',
      sexo: map['sexo'] ?? '',
      idade: map['idade'] ?? 0,
      peso: (map['peso'] ?? 0).toDouble(),
      tutorId: map['tutorId'] ?? '',
    );
  }

  // Converte objeto → Firestore
  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      'especie': especie,
      'raca': raca,
      'sexo': sexo,
      'idade': idade,
      'peso': peso,
      'tutorId': tutorId,
    };
  }

  String get emoji {
    switch (especie.toLowerCase()) {
      case 'cachorro':
        return '🐕';
      case 'gato':
        return '🐈';
      case 'coelho':
        return '🐇';
      case 'pássaro':
        return '🐦';
      default:
        return '🐾';
    }
  }
}

// ============================================================
// models/registro.dart
// ============================================================

enum TipoRegistro { consulta, vacina, medicamento, exame }

class Registro {
  final String id;
  final String petId;
  final TipoRegistro tipo;
  final String titulo;
  final String descricao;
  final DateTime data;
  final String? veterinario;
  final String? proxima; // próxima dose/consulta

  Registro({
    required this.id,
    required this.petId,
    required this.tipo,
    required this.titulo,
    required this.descricao,
    required this.data,
    this.veterinario,
    this.proxima,
  });

  factory Registro.fromMap(String id, Map<String, dynamic> map) {
    return Registro(
      id: id,
      petId: map['petId'] ?? '',
      tipo: TipoRegistro.values.firstWhere(
        (e) => e.name == map['tipo'],
        orElse: () => TipoRegistro.consulta,
      ),
      titulo: map['titulo'] ?? '',
      descricao: map['descricao'] ?? '',
      data: DateTime.parse(map['data']),
      veterinario: map['veterinario'],
      proxima: map['proxima'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'petId': petId,
      'tipo': tipo.name,
      'titulo': titulo,
      'descricao': descricao,
      'data': data.toIso8601String(),
      'veterinario': veterinario,
      'proxima': proxima,
    };
  }

  String get tipoLabel {
    switch (tipo) {
      case TipoRegistro.consulta:
        return 'Consulta';
      case TipoRegistro.vacina:
        return 'Vacina';
      case TipoRegistro.medicamento:
        return 'Medicamento';
      case TipoRegistro.exame:
        return 'Exame';
    }
  }

  Color get tipoColor {
    switch (tipo) {
      case TipoRegistro.consulta:
        return const Color(0xFF1a7f5a);
      case TipoRegistro.vacina:
        return const Color(0xFF185fa5);
      case TipoRegistro.medicamento:
        return const Color(0xFF854f0b);
      case TipoRegistro.exame:
        return const Color(0xFF3b6d11);
    }
  }
}

// Adicione o import no topo dos arquivos que usam Color:
// import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
