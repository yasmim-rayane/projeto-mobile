import 'package:material_ui/material_ui.dart';

import '../services/permission_service.dart';
import '../state/agro_controller.dart';
import '../widgets/agro_logo.dart';
import '../widgets/agro_theme.dart';
import '../widgets/status_badge.dart';

/// Tela de perfil exibindo usuário logado, configurações de tema, modo de persistência e permissões.
class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key, required this.controller});

  final AgroController controller;

  @override
  Widget build(BuildContext context) {
    final user = controller.currentUser;
    if (user == null) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            AgroLogo(size: 26, showText: false),
            SizedBox(width: 10),
            Text('Perfil e Configurações'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: isDark
                        ? const Color(0xFF233829)
                        : const Color(0xFFE8F5E9),
                    child: Icon(
                      Icons.person,
                      size: 38,
                      color: isDark
                          ? const Color(0xFF66BB6A)
                          : const Color(0xFF1B5E20),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user.nome,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email,
                    style: TextStyle(
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  StatusBadge(
                    label: user.perfil.label,
                    color: isDark
                        ? const Color(0xFF66BB6A)
                        : const Color(0xFF1B5E20),
                    icon: Icons.verified_user_outlined,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    controller.isRemoteMode
                        ? 'Persistência: Supabase Remoto (RLS ativo)'
                        : 'Persistência: Local em dispositivo (configure SUPABASE_URL para remoto)',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: ValueListenableBuilder<ThemeMode>(
              valueListenable: AgroTheme.themeNotifier,
              builder: (context, mode, _) {
                final darkEnabled = mode == ThemeMode.dark;
                return SwitchListTile(
                  secondary: Icon(
                    darkEnabled
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    color: darkEnabled
                        ? const Color(0xFF4DA3FF)
                        : const Color(0xFF388E3C),
                  ),
                  title: const Text(
                    'Modo Escuro',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    darkEnabled
                        ? 'Tema escuro ativado (conforto visual no campo à noite)'
                        : 'Tema claro ativado',
                  ),
                  value: darkEnabled,
                  activeThumbColor: const Color(0xFF66BB6A),
                  onChanged: (value) {
                    AgroTheme.themeNotifier.value =
                        value ? ThemeMode.dark : ThemeMode.light;
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Permissões do seu perfil',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...PermissionAction.values.map((action) {
                    final allowed = PermissionService.can(user.perfil, action);
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        allowed ? Icons.check_circle : Icons.block,
                        color: allowed
                            ? (isDark
                                ? const Color(0xFF66BB6A)
                                : Colors.green.shade700)
                            : Colors.grey,
                      ),
                      title: Text(action.descricao),
                      subtitle: Text(
                        allowed ? 'Permitido' : 'Bloqueado para este perfil',
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: controller.logout,
            icon: const Icon(Icons.logout),
            label: const Text('Sair da conta'),
          ),
        ],
      ),
    );
  }
}