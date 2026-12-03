enum TipoAtividade {
  verificacao('verificacao', 'Verificação / Vistoria'),
  agrotoxico('agrotoxico', 'Aplicação de Agrotóxico / Defensivo'),
  adubacao('adubacao', 'Adubação / Fertilização'),
  irrigacao('irrigacao', 'Irrigação'),
  manejo('manejo', 'Manejo / Capina'),
  outro('outro', 'Outra Atividade');

  const TipoAtividade(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static TipoAtividade fromApiValue(String? value) {
    return TipoAtividade.values.firstWhere(
      (t) => t.apiValue == value,
      orElse: () => TipoAtividade.verificacao,
    );
  }
}

enum StatusAtividade {
  pendente('pendente', 'Pendente'),
  concluida('concluida', 'Concluída'),
  cancelada('cancelada', 'Cancelada');

  const StatusAtividade(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static StatusAtividade fromApiValue(String? value) {
    return StatusAtividade.values.firstWhere(
      (s) => s.apiValue == value,
      orElse: () => StatusAtividade.pendente,
    );
  }
}

class Atividade {
  const Atividade({
    required this.id,
    required this.talhaoId,
    required this.propriedadeId,
    required this.tipo,
    required this.titulo,
    required this.descricao,
    required this.dataPrevista,
    required this.status,
    required this.criadoEm,
    this.concluidaEm,
    this.concluidaPor,
    this.criadoPor,
  });

  final String id;
  final String talhaoId;
  final String propriedadeId;
  final TipoAtividade tipo;
  final String titulo;
  final String descricao;
  final DateTime dataPrevista;
  final StatusAtividade status;
  final DateTime criadoEm;
  final DateTime? concluidaEm;
  final String? concluidaPor;
  final String? criadoPor;

  bool estaAtrasada([DateTime? referencia]) {
    if (status != StatusAtividade.pendente) return false;
    final ref = referencia ?? DateTime.now();
    final hoje = DateTime(ref.year, ref.month, ref.day);
    final prevista = DateTime(dataPrevista.year, dataPrevista.month, dataPrevista.day);
    return prevista.isBefore(hoje);
  }

  int diasAtraso([DateTime? referencia]) {
    if (!estaAtrasada(referencia)) return 0;
    final ref = referencia ?? DateTime.now();
    final hoje = DateTime(ref.year, ref.month, ref.day);
    final prevista = DateTime(dataPrevista.year, dataPrevista.month, dataPrevista.day);
    return hoje.difference(prevista).inDays;
  }

  Atividade copyWith({
    StatusAtividade? status,
    DateTime? concluidaEm,
    String? concluidaPor,
  }) {
    return Atividade(
      id: id,
      talhaoId: talhaoId,
      propriedadeId: propriedadeId,
      tipo: tipo,
      titulo: titulo,
      descricao: descricao,
      dataPrevista: dataPrevista,
      status: status ?? this.status,
      criadoEm: criadoEm,
      concluidaEm: concluidaEm ?? this.concluidaEm,
      concluidaPor: concluidaPor ?? this.concluidaPor,
      criadoPor: criadoPor,
    );
  }

  factory Atividade.fromMap(Map<String, dynamic> map) {
    return Atividade(
      id: map['id']?.toString() ?? '',
      talhaoId: map['talhao_id']?.toString() ?? '',
      propriedadeId: map['propriedade_id']?.toString() ?? '',
      tipo: TipoAtividade.fromApiValue(map['tipo']?.toString()),
      titulo: map['titulo']?.toString() ?? '',
      descricao: map['descricao']?.toString() ?? '',
      dataPrevista: DateTime.tryParse(map['data_prevista']?.toString() ?? '') ??
          DateTime.now(),
      status: StatusAtividade.fromApiValue(map['status']?.toString()),
      criadoEm: DateTime.tryParse(map['criado_em']?.toString() ?? '') ??
          DateTime.now(),
      concluidaEm: DateTime.tryParse(map['concluida_em']?.toString() ?? ''),
      concluidaPor: map['concluida_por']?.toString(),
      criadoPor: map['criado_por']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    final dataStr =
        '${dataPrevista.year.toString().padLeft(4, '0')}-${dataPrevista.month.toString().padLeft(2, '0')}-${dataPrevista.day.toString().padLeft(2, '0')}';
    return {
      'id': id,
      'talhao_id': talhaoId,
      'propriedade_id': propriedadeId,
      'tipo': tipo.apiValue,
      'titulo': titulo,
      'descricao': descricao,
      'data_prevista': dataStr,
      'status': status.apiValue,
      'criado_em': criadoEm.toUtc().toIso8601String(),
      if (concluidaEm != null)
        'concluida_em': concluidaEm!.toUtc().toIso8601String(),
      if (concluidaPor != null) 'concluida_por': concluidaPor,
      if (criadoPor != null) 'criado_por': criadoPor,
    };
  }
}