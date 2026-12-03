import '../models/alerta.dart';
import '../models/atividade.dart';
import '../models/registro_campo.dart';
import '../models/talhao.dart';
import 'id_generator.dart';

class AlertEvaluationResult {
  const AlertEvaluationResult({
    required this.novosAlertas,
    required this.alertasResolvidosIds,
    this.deveColocarEmAtencao = false,
  });

  final List<Alerta> novosAlertas;
  final List<String> alertasResolvidosIds;
  final bool deveColocarEmAtencao;
}

class AlertEngine {
  static const double umidadeLimiteMinimo = 35.0;
  static const int diasProximidadeColheita = 7;

  static AlertEvaluationResult avaliar({
    required Talhao talhao,
    required List<Alerta> alertasExistentes,
    List<Atividade> atividadesDoTalhao = const [],
    RegistroCampo? novoRegistro,
    DateTime? referencia,
  }) {
    final agora = referencia ?? DateTime.now();
    final ativosDoTalhao = alertasExistentes
        .where((a) => a.talhaoId == talhao.id && a.ativo)
        .toList();

    final novos = <Alerta>[];
    final resolvidosIds = <String>[];
    bool colocarEmAtencao = false;

    bool possuiAtivo(RegraAlerta regra) =>
        ativosDoTalhao.any((a) => a.regra == regra);

    void marcarResolvido(RegraAlerta regra) {
      for (final a in ativosDoTalhao.where((item) => item.regra == regra)) {
        resolvidosIds.add(a.id);
      }
    }

    // Regra 1: Umidade abaixo do limite mínimo
    if (talhao.situacao != SituacaoTalhao.colhido &&
        talhao.umidade < umidadeLimiteMinimo) {
      if (!possuiAtivo(RegraAlerta.umidadeBaixa)) {
        novos.add(
          Alerta(
            id: IdGenerator.uuidV4(),
            talhaoId: talhao.id,
            propriedadeId: talhao.propriedadeId,
            regra: RegraAlerta.umidadeBaixa,
            severidade:
                talhao.umidade < 25.0 ? Severidade.alta : Severidade.media,
            titulo: 'Umidade baixa em ${talhao.identificacao}',
            mensagem:
                'A cultura ${talhao.cultura} atingiu ${talhao.umidade.toStringAsFixed(1)}% de umidade, abaixo do mínimo operacional de ${umidadeLimiteMinimo.toStringAsFixed(0)}%. Avaliar irrigação.',
            parametroDisparo:
                'Umidade atual: ${talhao.umidade.toStringAsFixed(1)}% (< ${umidadeLimiteMinimo.toStringAsFixed(0)}%)',
            ativo: true,
            criadoEm: agora,
          ),
        );
      }
    } else {
      marcarResolvido(RegraAlerta.umidadeBaixa);
    }

    // Regra 2: Ocorrência de praga ou doença
    if (novoRegistro != null &&
        novoRegistro.tipo == TipoRegistroCampo.ocorrencia &&
        (novoRegistro.categoriaOcorrencia == CategoriaOcorrencia.praga ||
            novoRegistro.categoriaOcorrencia == CategoriaOcorrencia.doenca)) {
      final categoria = novoRegistro.categoriaOcorrencia!.label;
      final severidadeOcorrencia = novoRegistro.severidade ?? Severidade.media;
      novos.add(
        Alerta(
          id: IdGenerator.uuidV4(),
          talhaoId: talhao.id,
          propriedadeId: talhao.propriedadeId,
          regra: RegraAlerta.ocorrenciaPragaDoenca,
          severidade: severidadeOcorrencia,
          titulo: '$categoria detectada em ${talhao.identificacao}',
          mensagem:
              '${novoRegistro.titulo}: ${novoRegistro.descricao.isEmpty ? "Requer vistoria agronômica." : novoRegistro.descricao}',
          parametroDisparo:
              'Ocorrência: $categoria | Severidade: ${severidadeOcorrencia.label}',
          ativo: true,
          criadoEm: agora,
        ),
      );
    }

    // Regra 3: Proximidade ou atraso na colheita
    if (talhao.situacao == SituacaoTalhao.colhido) {
      marcarResolvido(RegraAlerta.proximidadeColheita);
      marcarResolvido(RegraAlerta.colheitaAtrasada);
    } else {
      final dias = talhao.diasParaColheita(agora);
      if (dias < 0) {
        marcarResolvido(RegraAlerta.proximidadeColheita);
        if (!possuiAtivo(RegraAlerta.colheitaAtrasada)) {
          final atraso = dias.abs();
          novos.add(
            Alerta(
              id: IdGenerator.uuidV4(),
              talhaoId: talhao.id,
              propriedadeId: talhao.propriedadeId,
              regra: RegraAlerta.colheitaAtrasada,
              severidade: Severidade.alta,
              titulo: 'Colheita em atraso: ${talhao.identificacao}',
              mensagem:
                  'A previsão de colheita de ${talhao.cultura} venceu há $atraso dia(s) e o talhão ainda não foi marcado como colhido.',
              parametroDisparo: 'Atraso de $atraso dia(s) sobre a previsão',
              ativo: true,
              criadoEm: agora,
            ),
          );
        }
      } else if (dias <= diasProximidadeColheita) {
        marcarResolvido(RegraAlerta.colheitaAtrasada);
        if (!possuiAtivo(RegraAlerta.proximidadeColheita)) {
          novos.add(
            Alerta(
              id: IdGenerator.uuidV4(),
              talhaoId: talhao.id,
              propriedadeId: talhao.propriedadeId,
              regra: RegraAlerta.proximidadeColheita,
              severidade: dias <= 2 ? Severidade.alta : Severidade.media,
              titulo: 'Colheita próxima em ${talhao.identificacao}',
              mensagem: dias == 0
                  ? 'A colheita de ${talhao.cultura} está prevista para hoje.'
                  : 'Faltam $dias dia(s) para a colheita prevista de ${talhao.cultura}.',
              parametroDisparo:
                  'Prazo restante: $dias dia(s) (janela <= $diasProximidadeColheita dias)',
              ativo: true,
              criadoEm: agora,
            ),
          );
        }
      } else {
        marcarResolvido(RegraAlerta.proximidadeColheita);
        marcarResolvido(RegraAlerta.colheitaAtrasada);
      }
    }

    // Regra 4: Atividades agendadas em atraso -> coloca talhão em Atenção e gera alerta
    final atrasadas =
        atividadesDoTalhao.where((a) => a.estaAtrasada(agora)).toList();
    if (atrasadas.isNotEmpty) {
      if (talhao.situacao == SituacaoTalhao.saudavel) {
        colocarEmAtencao = true;
      }
      if (!possuiAtivo(RegraAlerta.atividadeAtrasada)) {
        final primeira = atrasadas.first;
        final diasAtraso = primeira.diasAtraso(agora);
        novos.add(
          Alerta(
            id: IdGenerator.uuidV4(),
            talhaoId: talhao.id,
            propriedadeId: talhao.propriedadeId,
            regra: RegraAlerta.atividadeAtrasada,
            severidade: diasAtraso >= 3 ? Severidade.alta : Severidade.media,
            titulo: 'Atividade atrasada em ${talhao.identificacao}',
            mensagem: atrasadas.length == 1
                ? 'A atividade "${primeira.titulo}" (${primeira.tipo.label}) está atrasada há $diasAtraso dia(s).'
                : 'Existem ${atrasadas.length} atividades pendentes em atraso neste talhão (ex.: "${primeira.titulo}").',
            parametroDisparo:
                '${atrasadas.length} atividade(s) vencida(s) | Maior atraso: $diasAtraso dia(s)',
            ativo: true,
            criadoEm: agora,
          ),
        );
      }
    } else {
      marcarResolvido(RegraAlerta.atividadeAtrasada);
    }

    return AlertEvaluationResult(
      novosAlertas: novos,
      alertasResolvidosIds: resolvidosIds,
      deveColocarEmAtencao: colocarEmAtencao,
    );
  }
}