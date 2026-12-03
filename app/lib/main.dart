import 'package:material_ui/material_ui.dart';

import 'screens/login_page.dart';
import 'screens/main_shell_page.dart';
import 'services/agro_repository.dart';
import 'services/weather_api_service.dart';
import 'state/agro_controller.dart';
import 'widgets/agro_theme.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AgroController(
    repository: createDefaultRepository(),
    weatherService: WeatherApiService(),
  )..init();

  runApp(AgroCampoApp(controller: controller));
}

/// Widget raiz da aplicação AgroCampo.
class AgroCampoApp extends StatelessWidget {
  const AgroCampoApp({super.key, required this.controller});

  final AgroController controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AgroTheme.themeNotifier,
      builder: (context, currentMode, _) {
        return MaterialApp(
          title: 'AgroCampo MVP',
          debugShowCheckedModeBanner: false,
          theme: AgroTheme.buildTheme(),
          darkTheme: AgroTheme.buildDarkTheme(),
          themeMode: currentMode,
          scrollBehavior: AgroScrollBehavior(),
          builder: (context, child) {
            return Focus(
              autofocus: true,
              onKeyEvent: (node, event) {
                if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
                  return KeyEventResult.ignored;
                }
                // Não interfere quando o usuário está digitando em algum campo
                final focusedWidget = FocusManager.instance.primaryFocus?.context?.widget;
                if (focusedWidget is EditableText) {
                  return KeyEventResult.ignored;
                }

                final key = event.logicalKey;
                double delta = 0;
                if (key == LogicalKeyboardKey.arrowDown) {
                  delta = 90;
                } else if (key == LogicalKeyboardKey.arrowUp) {
                  delta = -90;
                } else if (key == LogicalKeyboardKey.pageDown ||
                    key == LogicalKeyboardKey.space) {
                  delta = 360;
                } else if (key == LogicalKeyboardKey.pageUp) {
                  delta = -360;
                } else {
                  return KeyEventResult.ignored;
                }

                final controller = PrimaryScrollController.maybeOf(context);
                if (controller != null && controller.hasClients) {
                  final target = (controller.offset + delta).clamp(
                    controller.position.minScrollExtent,
                    controller.position.maxScrollExtent,
                  );
                  controller.animateTo(
                    target,
                    duration: const Duration(milliseconds: 120),
                    curve: Curves.easeOut,
                  );
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              },
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              if (controller.isInitializing) {
                return const Scaffold(
                  body: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text('Carregando dados agrícolas...'),
                      ],
                    ),
                  ),
                );
              }

              if (controller.currentUser == null) {
                return LoginPage(controller: controller);
              }

              return MainShellPage(controller: controller);
            },
          ),
        );
      },
    );
  }
}
class AgroScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
      };
}