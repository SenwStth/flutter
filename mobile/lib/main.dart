import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controllers/students_controller.dart';
import 'screens/future_demo_page.dart';
import 'theme.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const details = '/details';
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? initError;
  if (databaseUrl.isNotEmpty) {
    try {
      if (kIsWeb) {
        await Firebase.initializeApp(options: webFirebaseOptions);
      } else {
        try {
          await Firebase.initializeApp();
        } catch (_) {
          await Firebase.initializeApp(options: webFirebaseOptions);
        }
      }
    } catch (error) {
      initError = error.toString();
    }
  }
  runApp(StudentsApp(initError: initError));
}

class StudentsApp extends StatelessWidget {
  const StudentsApp({super.key, this.initError});

  final String? initError;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Студенты · Firebase',
      debugShowCheckedModeBanner: false,
      initialBinding: BindingsBuilder(() {
        Get.put(StudentsController(initError: initError));
      }),
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: AppColors.background,
      ),
      initialRoute: AppRoutes.home,
      routes: {
        AppRoutes.home: (_) => const StudentsPage(),
        AppRoutes.details: (_) => const FutureDemoPage(),
      },
    );
  }
}

class StudentsPage extends GetView<StudentsController> {
  const StudentsPage({super.key});

  static const _providerIcons = {
    'github': Icons.code,
    'google': Icons.mail_outline,
    'anonymous': Icons.person_outline,
  };

  /// Карточка раздела: иконка, заголовок и содержимое.
  Widget _card({
    required IconData icon,
    required String title,
    required Widget child,
  }) =>
      Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(20),
        decoration: appCardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.soft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 20, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      );

  Widget _header() => Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.accent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ПРАКТИКА ПО МОБИЛЬНОЙ И ВЕБ-РАЗРАБОТКЕ',
              style: TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.w700,
                fontSize: 12,
                letterSpacing: 1.2,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Студенты',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 40,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Добавьте студента и сравните HTTP-обновление (REST API + GetX) со списком, который синхронизируется в реальном времени через Firebase Realtime Database.',
              style: TextStyle(color: Color(0xE6FFFFFF), height: 1.4),
            ),
          ],
        ),
      );

  Widget _modeCard() => _card(
        icon: Icons.storage_outlined,
        title: 'Вариант работы с базой',
        child: Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InputDecorator(
                decoration: appInput('Режим', Icons.sync_alt),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: controller.mode.value,
                    isExpanded: true,
                    borderRadius: BorderRadius.circular(14),
                    items: List.generate(
                      StudentsController.modes.length,
                      (i) => DropdownMenuItem(
                        value: i,
                        child: Text(StudentsController.modes[i]),
                      ),
                    ),
                    onChanged:
                        controller.busy.value ? null : controller.changeMode,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                StudentsController.modeDescriptions[controller.mode.value],
                style: const TextStyle(color: AppColors.muted, height: 1.4),
              ),
              const SizedBox(height: 6),
              const Text(
                'Для проверки Realtime откройте две вкладки. Добавьте запись в одной и сравните списки.',
                style: TextStyle(color: AppColors.muted, height: 1.4),
              ),
            ],
          ),
        ),
      );

  Widget _authCard() => _card(
        icon: Icons.lock_outline,
        title: 'Авторизация',
        child: Obx(() {
          final currentAccount = controller.account.value;
          final isBusy = controller.busy.value;
          final currentMessage = controller.message.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!controller.configured)
                const Text(
                  'Добавьте настройки подключения Firebase согласно README.',
                  style: TextStyle(color: AppColors.muted),
                ),
              if (controller.configured && currentAccount == null)
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final entry in StudentsController.providers.entries)
                      OutlinedButton.icon(
                        style: appOutlinedStyle(),
                        onPressed: isBusy
                            ? null
                            : () => controller.run(
                                  () => controller.login(entry.key),
                                ),
                        icon: Icon(
                          _providerIcons[entry.key] ?? Icons.login,
                          size: 18,
                        ),
                        label: Text(entry.value),
                      ),
                  ],
                ),
              if (currentAccount != null)
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircleAvatar(
                          radius: 16,
                          backgroundColor: AppColors.primary,
                          child: Icon(
                            Icons.person,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          currentAccount,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                    if (kIsWeb &&
                        !controller.githubLinked.value &&
                        !controller.isAnonymousUser.value)
                      OutlinedButton(
                        style: appOutlinedStyle(),
                        onPressed: isBusy
                            ? null
                            : () => controller.run(controller.linkGithub),
                        child: const Text('Привязать GitHub'),
                      ),
                    OutlinedButton(
                      style: appOutlinedStyle(),
                      onPressed: isBusy
                          ? null
                          : () =>
                              controller.run(() => controller.auth.signOut()),
                      child: const Text('Выйти'),
                    ),
                  ],
                ),
              if (isBusy) ...[
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: const LinearProgressIndicator(minHeight: 6),
                ),
              ],
              if (currentMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.dangerSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    currentMessage,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ),
              ] else if (controller.configured) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.successSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Подключено к Firebase (Реальная БД · GetX + HTTP)',
                    style: TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ],
          );
        }),
      );

  Widget _studentTile(Map<String, dynamic> row) {
    final name = '${row['name'] ?? ''}';
    final initial = name.trim().isEmpty
        ? '?'
        : String.fromCharCode(name.trim().runes.first).toUpperCase();
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            child: Text(initial),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${row['major'] ?? ''}',
                  style: const TextStyle(color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              'Выпуск ${row['gradYear'] ?? ''}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _studentsCard() => Obx(() {
        if (controller.account.value == null) {
          return const SizedBox.shrink();
        }
        final isBusy = controller.busy.value;
        final status = controller.dataStatus.value;
        final httpInfo = controller.httpStatus.value;
        final studentRows = controller.rows.toList();
        return _card(
          icon: Icons.groups_outlined,
          title: 'Список студентов',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Form(
                key: controller.form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: controller.nameController,
                      maxLength: 100,
                      decoration: appInput('Имя', Icons.badge_outlined),
                      validator: controller.requiredText,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: controller.majorController,
                      maxLength: 120,
                      decoration:
                          appInput('Специальность', Icons.school_outlined),
                      validator: controller.requiredText,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: controller.yearController,
                      keyboardType: TextInputType.number,
                      decoration:
                          appInput('Год выпуска', Icons.calendar_today_outlined),
                      validator: (text) {
                        final value = int.tryParse(text?.trim() ?? '');
                        return value == null || value < 1900 || value > 2200
                            ? 'От 1900 до 2200'
                            : null;
                      },
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      style: appFilledStyle(),
                      onPressed: isBusy
                          ? null
                          : () => controller.run(controller.insert),
                      icon: const Icon(Icons.person_add_alt_1, size: 18),
                      label: const Text('Добавить студента'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                style: appOutlinedStyle(),
                onPressed: isBusy
                    ? null
                    : () => controller.run(controller.refreshViaHttp),
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Обновить список (HTTP GET)'),
              ),
              if (httpInfo != null) ...[
                const SizedBox(height: 10),
                Text(
                  httpInfo,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
              if (status != null) ...[
                const SizedBox(height: 6),
                Text(status, style: const TextStyle(color: AppColors.muted)),
              ],
              for (final row in studentRows) _studentTile(row),
            ],
          ),
        );
      });

  Widget _toolsCard(BuildContext context) => _card(
        icon: Icons.notifications_none,
        title: 'Уведомления и навигация',
        child: Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  OutlinedButton(
                    style: appOutlinedStyle(),
                    onPressed: controller.sendTestNotification,
                    child: const Text('Отправить пуш-уведомление'),
                  ),
                  FilledButton.tonal(
                    style: appFilledStyle(),
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRoutes.details),
                    child: const Text('Экран FutureBuilder (pushNamed)'),
                  ),
                ],
              ),
              if (controller.notificationStatus.value != null) ...[
                const SizedBox(height: 12),
                Text(
                  controller.notificationStatus.value!,
                  style: const TextStyle(color: AppColors.muted),
                ),
              ],
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _header(),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 900;
                    if (!wide) {
                      return Column(
                        children: [
                          _modeCard(),
                          _authCard(),
                          _studentsCard(),
                          _toolsCard(context),
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              _modeCard(),
                              _authCard(),
                              _toolsCard(context),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(child: _studentsCard()),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
