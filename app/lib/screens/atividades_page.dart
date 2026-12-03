import 'package:material_ui/material_ui.dart';

import '../models/atividade.dart';
import '../models/talhao.dart';
import '../services/permission_service.dart';
import '../state/agro_controller.dart';
import '../utils/formatters.dart';
import '../widgets/status_badge.dart';
import 'talhao_detalhe_page.dart';

/// Abre o diálogo para agendar ou editar uma atividade (verificação, agrotóxico, etc.).
Future<void> abrirModalAgendarAtividade({
  required BuildContext context,
  required AgroController controller,
  Talhao? talhaoFixo,
  Atividade? atividadeParaEditar,
}) async {
  final talhoes = controller.talhoes;
  if (talhoes.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Cadastre ao menos um talhão antes de agendar atividades.'),
      ),
    );
    return;
  }

  final isEdit = atividadeParaEditar != null;
  Talhao talhaoSelecionado = talhaoFixo ??
      (isEdit
          ? (controller.talhaoPorId(atividadeParaEditar.talhaoId) ??
              talhoes.first)
          : talhoes.first);
  TipoAtividade tipoSelecionado =
      isEdit ? atividadeParaEditar.tipo : TipoAtividade.verificacao;
  DateTime dataPrevista = isEdit
      ? atividadeParaEditar.dataPrevista
      : DateTime.now().add(const Duration(days: 1));
  final tituloCtrl = TextEditingController(
    text: isEdit ? atividadeParaEditar.titulo : '',
  );
  final descCtrl = TextEditingController(
    text: isEdit ? atividadeParaEditar.descricao : '',
  );
  final formKey = GlobalKey<FormState>();

  await showDialog<void>(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          return AlertDialog(
            title: Text(isEdit ? 'Editar Agendamento' : 'Agendar Atividade'),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (talhaoFixo == null) ...[
                      DropdownButtonFormField<String>(
                        value: talhaoSelecionado.id,
                        decoration: const InputDecoration(
                          labelText: 'Talhão',
                          border: OutlineInputBorder(),
                        ),
                        items: talhoes
                            .map(
                              (t) => DropdownMenuItem(
                                value: t.id,
                                child: Text('${t.identificacao} (${t.cultura})'),
                              ),
                            )
                            .toList(),
                        onChanged: (id) {
                          if (id == null) return;
                          final found = controller.talhaoPorId(id);
                          if (found != null) {
                            setModalState(() => talhaoSelecionado = found);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                    DropdownButtonFormField<TipoAtividade>(
                      value: tipoSelecionado,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de atividade',
                        border: OutlineInputBorder(),
                      ),
                      items: TipoAtividade.values
                          .map(
                            (t) => DropdownMenuItem(
                              value: t,
                              child: Text(t.label),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => tipoSelecionado = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: tituloCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Título da atividade',
                        hintText: 'Ex.: Aplicação de fungicida ou vistoria',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().length < 2)
                          ? 'Informe um título válido'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: dataPrevista,
                          firstDate:
                              DateTime.now().subtract(const Duration(days: 60)),
                          lastDate:
                              DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          setModalState(() => dataPrevista = picked);
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Data prevista',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                        child: Text(AgroFormatters.formatDate(dataPrevista)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: descCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Detalhes / Produto / Dosagem (opcional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (!(formKey.currentState?.validate() ?? false)) return;
                  try {
                    if (isEdit) {
                      await controller.editarAtividade(
                        original: atividadeParaEditar,
                        talhao: talhaoSelecionado,
                        tipo: tipoSelecionado,
                        titulo: tituloCtrl.text,
                        descricao: descCtrl.text,
                        dataPrevista: dataPrevista,
                      );
                    } else {
                      await controller.agendarAtividade(
                        talhao: talhaoSelecionado,
                        tipo: tipoSelecionado,
                        titulo: tituloCtrl.text,
                        descricao: descCtrl.text,
                        dataPrevista: dataPrevista,
                      );
                    }
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isEdit
                              ? 'Agendamento atualizado com sucesso!'
                              : 'Atividade agendada com sucesso!',
                        ),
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
                child: Text(
                  isEdit ? 'Salvar Alterações' : 'Salvar Agendamento',
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

class AtividadesPage extends StatelessWidget {
  const AtividadesPage({super.key, required this.controller});

  final AgroController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final pendentes = controller.atividadesPendentes;
        final concluidas = controller.atividades
            .where((a) => a.status == StatusAtividade.concluida)
            .toList();
        final podeGerenciar = controller.can(PermissionAction.agendarAtividade);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Agenda de Atividades'),
            actions: [
              IconButton(
                tooltip: 'Atualizar',
                onPressed: controller.refreshData,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          floatingActionButton: podeGerenciar
              ? FloatingActionButton.extended(
                  onPressed: () => abrirModalAgendarAtividade(
                    context: context,
                    controller: controller,
                  ),
                  icon: const Icon(Icons.event_available),
                  label: const Text('Agendar'),
                )
              : null,
          body: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              Text(
                'Pendentes (${pendentes.length})',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (pendentes.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Nenhuma atividade pendente agendada.'),
                  ),
                )
              else
                ...pendentes.map(
                  (atv) => _AtividadeCard(
                    atividade: atv,
                    controller: controller,
                    podeGerenciar: podeGerenciar,
                  ),
                ),
              if (concluidas.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Concluídas (${concluidas.length})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...concluidas.map(
                  (atv) => _AtividadeCard(
                    atividade: atv,
                    controller: controller,
                    podeGerenciar: podeGerenciar,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _AtividadeCard extends StatelessWidget {
  const _AtividadeCard({
    required this.atividade,
    required this.controller,
    required this.podeGerenciar,
  });

  final Atividade atividade;
  final AgroController controller;
  final bool podeGerenciar;

  Future<void> _confirmarExclusao(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir atividade'),
        content: Text(
          'Deseja realmente excluir "${atividade.titulo}" da agenda?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await controller.excluirAtividade(atividade.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Atividade excluída da agenda.')),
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
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final talhao = controller.talhaoPorId(atividade.talhaoId);
    final atrasada = atividade.estaAtrasada();
    final concluida = atividade.status == StatusAtividade.concluida;

    final statusLabel = concluida
        ? 'Concluída'
        : atrasada
            ? 'Atrasada (${atividade.diasAtraso()}d)'
            : 'Agendada';
    final statusCor = concluida
        ? (isDark ? const Color(0xFF66BB6A) : const Color(0xFF2E7D32))
        : atrasada
            ? (isDark ? Colors.red.shade300 : Colors.red.shade700)
            : (isDark ? Colors.orange.shade300 : Colors.orange.shade800);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      atividade.titulo,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(label: statusLabel, color: statusCor),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${atividade.tipo.label} • ${talhao?.identificacao ?? 'Talhão'}',
                style: TextStyle(
                  fontSize: 12.5,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Data prevista: ${AgroFormatters.formatDate(atividade.dataPrevista)}',
                style: TextStyle(
                  fontSize: 12.5,
                  color: atrasada
                      ? (isDark ? Colors.red.shade300 : Colors.red.shade800)
                      : (isDark ? Colors.grey.shade300 : Colors.grey.shade800),
                  fontWeight: atrasada ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              if (atividade.descricao.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(atividade.descricao, style: const TextStyle(fontSize: 13)),
              ],
              if (concluida && atividade.concluidaPor != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Concluída por ${atividade.concluidaPor}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.end,
                children: [
                  if (talhao != null)
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TalhaoDetalhePage(
                              controller: controller,
                              talhaoId: talhao.id,
                            ),
                          ),
                        );
                      },
                      child: const Text('Ver Talhão'),
                    ),
                  if (podeGerenciar && !concluida)
                    IconButton(
                      tooltip: 'Editar agendamento',
                      onPressed: () => abrirModalAgendarAtividade(
                        context: context,
                        controller: controller,
                        atividadeParaEditar: atividade,
                      ),
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 20,
                        color: isDark
                            ? const Color(0xFF4DA3FF)
                            : const Color(0xFF1565C0),
                      ),
                    ),
                  if (podeGerenciar)
                    IconButton(
                      tooltip: 'Excluir atividade',
                      onPressed: () => _confirmarExclusao(context),
                      icon: Icon(
                        Icons.delete_outline,
                        size: 20,
                        color:
                            isDark ? Colors.red.shade300 : Colors.red.shade700,
                      ),
                    ),
                  if (podeGerenciar && !concluida)
                    ElevatedButton.icon(
                      onPressed: () async {
                        await controller.concluirAtividade(atividade);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Atividade marcada como concluída.'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Concluir'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}