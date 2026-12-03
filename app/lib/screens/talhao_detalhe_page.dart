import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../models/atividade.dart';
import '../models/registro_campo.dart';
import '../models/talhao.dart';
import '../services/permission_service.dart';
import '../state/agro_controller.dart';
import '../utils/formatters.dart';
import '../widgets/agro_theme.dart';
import '../widgets/alerta_card.dart';
import '../widgets/clima_card.dart';
import '../widgets/status_badge.dart';
import 'atividades_page.dart';
import 'registro_campo_page.dart';
import 'talhao_form_page.dart';

/// Tela de detalhes do talhão: visão completa, mapa de satélite, clima Open-Meteo, ações e histórico.
class TalhaoDetalhePage extends StatefulWidget {
  const TalhaoDetalhePage({
    super.key,
    required this.controller,
    required this.talhaoId,
  });

  final AgroController controller;
  final String talhaoId;

  @override
  State<TalhaoDetalhePage> createState() => _TalhaoDetalhePageState();
}

class _TalhaoDetalhePageState extends State<TalhaoDetalhePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final talhao = widget.controller.talhaoPorId(widget.talhaoId);
      if (talhao != null) {
        final prop = widget.controller.propriedadePorId(talhao.propriedadeId);
        if (prop != null) {
          widget.controller.carregarClimaPropriedade(prop);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final talhao = ctrl.talhaoPorId(widget.talhaoId);

        if (talhao == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detalhes do Talhão')),
            body: const Center(
              child: Text('Talhão não encontrado.'),
            ),
          );
        }

        final prop = ctrl.propriedadePorId(talhao.propriedadeId);
        final historico = ctrl.registrosDoTalhao(talhao.id);
        final alertasAtivos = ctrl.alertasAtivosDoTalhao(talhao.id);
        final atividadesTalhao = ctrl.atividadesDoTalhao(talhao.id);

        final podeEditarPlantio = ctrl.can(PermissionAction.editarPlantioTalhao);
        final podeAtualizarCondicao =
            ctrl.can(PermissionAction.atualizarCondicaoTalhao);
        final podeRegistrarOcorrencia =
            ctrl.can(PermissionAction.registrarOcorrencia);
        final podeAgendarAtividade =
            ctrl.can(PermissionAction.agendarAtividade);
        final podeResolverAlerta = ctrl.can(PermissionAction.resolverAlerta);

        final diasColheita = talhao.diasParaColheita();
        final colheitaResumo = talhao.situacao == SituacaoTalhao.colhido
            ? 'Colhido'
            : diasColheita < 0
                ? 'Atrasada em ${diasColheita.abs()} dia(s)'
                : diasColheita == 0
                    ? 'Prevista para hoje'
                    : 'Em $diasColheita dia(s)';

        final corSituacao = AgroTheme.corSituacao(talhao.situacao);

        return Scaffold(
          appBar: AppBar(
            title: Text(talhao.identificacao),
            actions: [
              if (podeEditarPlantio)
                IconButton(
                  tooltip: 'Editar plantio e talhão',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TalhaoFormPage(
                          controller: ctrl,
                          talhao: talhao,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_outlined),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              prop?.nome ?? 'Propriedade não informada',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          StatusBadge(
                            label: talhao.situacao.label,
                            color: corSituacao,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _DetalheLinha(
                        titulo: 'O que está plantado',
                        valor:
                            '${talhao.cultura} (${talhao.areaHa.toStringAsFixed(1)} ha)',
                      ),
                      _DetalheLinha(
                        titulo: 'Data do plantio',
                        valor: AgroFormatters.formatDate(talhao.dataPlantio),
                      ),
                      _DetalheLinha(
                        titulo: 'Previsão de colheita',
                        valor:
                            '${AgroFormatters.formatDate(talhao.previsaoColheita)} • $colheitaResumo',
                      ),
                      _DetalheLinha(
                        titulo: 'Umidade atual do solo',
                        valor: '${talhao.umidade.toStringAsFixed(1)}%',
                      ),
                      _DetalheLinha(
                        titulo: 'Última atualização',
                        valor: AgroFormatters.formatDateTime(
                          talhao.ultimaAtualizacao,
                        ),
                      ),
                      if (talhao.observacoes.isNotEmpty) ...[
                        const Divider(height: 18),
                        const Text(
                          'Observações',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(talhao.observacoes),
                      ],
                    ],
                  ),
                ),
              ),
              if (talhao.latitude != null && talhao.longitude != null) ...[
                const SizedBox(height: 12),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.satellite_alt,
                              size: 18,
                              color: Color(0xFF1B5E20),
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Localização no Satélite',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            Text(
                              '${talhao.latitude!.toStringAsFixed(5)}, ${talhao.longitude!.toStringAsFixed(5)}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 220,
                        child: FlutterMap(
                          options: MapOptions(
                            initialCenter: LatLng(
                              talhao.latitude!,
                              talhao.longitude!,
                            ),
                            initialZoom: 16.0,
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
                              userAgentPackageName: 'com.agrocampo.app',
                            ),
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: LatLng(
                                    talhao.latitude!,
                                    talhao.longitude!,
                                  ),
                                  width: 210,
                                  height: 72,
                                  alignment: Alignment.topCenter,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: corSituacao,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 1.5,
                                          ),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Colors.black45,
                                              blurRadius: 4,
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          '${talhao.identificacao} • ${talhao.cultura}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Icon(
                                        Icons.location_pin,
                                        color: corSituacao,
                                        size: 36,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  if (podeAtualizarCondicao)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RegistroCampoPage(
                                controller: ctrl,
                                talhao: talhao,
                                modo: RegistroModo.condicao,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.water_drop_outlined, size: 18),
                        label: const Text('Atualizar Condição'),
                      ),
                    ),
                  if (podeAtualizarCondicao && podeRegistrarOcorrencia)
                    const SizedBox(width: 8),
                  if (podeRegistrarOcorrencia)
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          foregroundColor: isDark
                              ? Colors.orange.shade300
                              : Colors.orange.shade900,
                          side: BorderSide(
                            color: isDark
                                ? Colors.orange.shade400
                                : Colors.orange.shade700,
                            width: 1.4,
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RegistroCampoPage(
                                controller: ctrl,
                                talhao: talhao,
                                modo: RegistroModo.ocorrencia,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.bug_report_outlined, size: 18),
                        label: const Text('Ocorrência'),
                      ),
                    ),
                ],
              ),
              if (podeAgendarAtividade) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                    ),
                    onPressed: () => abrirModalAgendarAtividade(
                      context: context,
                      controller: ctrl,
                      talhaoFixo: talhao,
                    ),
                    icon: const Icon(Icons.event_available_outlined, size: 18),
                    label:
                        const Text('Agendar Atividade (Vistoria / Defensivo)'),
                  ),
                ),
              ],
              if (prop != null) ...[
                const SizedBox(height: 12),
                ClimaCard(
                  propriedade: prop,
                  clima: ctrl.climaDaPropriedade(prop.id),
                  carregando: ctrl.carregandoClimaDaPropriedade(prop.id),
                  erro: ctrl.erroClimaDaPropriedade(prop.id),
                  onAtualizar: () =>
                      ctrl.carregarClimaPropriedade(prop, force: true),
                ),
              ],
              if (atividadesTalhao.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Atividades Agendadas (${atividadesTalhao.length})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...atividadesTalhao.map((atv) {
                  final atrasada = atv.estaAtrasada();
                  final concluida = atv.status == StatusAtividade.concluida;
                  final cor = concluida
                      ? (isDark
                          ? const Color(0xFF66BB6A)
                          : const Color(0xFF2E7D32))
                      : atrasada
                          ? (isDark ? Colors.red.shade300 : Colors.red.shade700)
                          : (isDark
                              ? Colors.orange.shade300
                              : Colors.orange.shade800);
                  final label = concluida
                      ? 'Concluída'
                      : atrasada
                          ? 'Atrasada (${atv.diasAtraso()}d)'
                          : 'Agendada';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    atv.titulo,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                StatusBadge(label: label, color: cor),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${atv.tipo.label} • Prevista: ${AgroFormatters.formatDate(atv.dataPrevista)}',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: atrasada
                                    ? (isDark
                                        ? Colors.red.shade300
                                        : Colors.red.shade800)
                                    : (isDark
                                        ? Colors.grey.shade400
                                        : Colors.grey.shade700),
                                fontWeight: atrasada
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            if (atv.descricao.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                atv.descricao,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ],
                            if (podeAgendarAtividade && !concluida) ...[
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    await ctrl.concluirAtividade(atv);
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Atividade concluída com sucesso.',
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.check, size: 18),
                                  label: const Text('Concluir'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
              if (alertasAtivos.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Alertas Ativos do Talhão (${alertasAtivos.length})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...alertasAtivos.map(
                  (alerta) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AlertaCard(
                      alerta: alerta,
                      talhao: talhao,
                      propriedade: prop,
                      podeResolver: podeResolverAlerta,
                      onAbrirTalhao: null,
                      onResolver: () async {
                        try {
                          await ctrl.resolverAlerta(alerta.id);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Alerta marcado como resolvido.'),
                            ),
                          );
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(e.toString()),
                              backgroundColor: Colors.red.shade700,
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                'Histórico de Campo (${historico.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              if (historico.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Nenhuma atividade registrada ainda.'),
                  ),
                )
              else
                ...historico.map((reg) => _HistoricoItemCard(registro: reg)),
            ],
          ),
        );
      },
    );
  }
}

class _DetalheLinha extends StatelessWidget {
  const _DetalheLinha({required this.titulo, required this.valor});

  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 145,
            child: Text(
              titulo,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoricoItemCard extends StatelessWidget {
  const _HistoricoItemCard({required this.registro});

  final RegistroCampo registro;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (icone, cor) = switch (registro.tipo) {
      TipoRegistroCampo.plantio => (
          Icons.spa_outlined,
          isDark ? const Color(0xFF66BB6A) : const Color(0xFF1B5E20)
        ),
      TipoRegistroCampo.condicao => (
          Icons.water_drop_outlined,
          isDark ? const Color(0xFF4DA3FF) : const Color(0xFF1565C0)
        ),
      TipoRegistroCampo.ocorrencia => (
          Icons.report_problem_outlined,
          isDark ? Colors.orange.shade300 : Colors.orange.shade800
        ),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: cor.withValues(alpha: 0.16),
                child: Icon(icone, size: 18, color: cor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            registro.titulo,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Text(
                          registro.tipo.label,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: cor,
                          ),
                        ),
                      ],
                    ),
                    if (registro.categoriaOcorrencia != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Categoria: ${registro.categoriaOcorrencia!.label}'
                        '${registro.severidade != null ? ' • Severidade: ${registro.severidade!.label}' : ''}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? Colors.orange.shade300
                              : Colors.orange.shade900,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    if (registro.descricao.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        registro.descricao,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      '${registro.autorNome} (${registro.autorPerfil.label}) • ${AgroFormatters.formatDateTime(registro.criadoEm)}'
                      '${registro.umidadeRegistrada != null ? ' • Umid.: ${registro.umidadeRegistrada!.toStringAsFixed(0)}%' : ''}',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}