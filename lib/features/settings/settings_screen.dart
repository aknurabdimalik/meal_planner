import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../auth/auth_notifier.dart';
import 'settings_notifier.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _queries = ['chicken', 'pasta', 'beef', 'soup', 'cake'];

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        children: [
          Center(
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _takePhoto(context),
              child: _avatar(settings.photoPath),
            ),
          ),
          const SizedBox(height: 8),
          const Center(child: Text('Нажмите на фото, чтобы сделать новое')),
          const SizedBox(height: 24),
          SwitchListTile(
            title: const Text('Тёмная тема'),
            value: settings.darkMode,
            onChanged: (value) =>
                context.read<SettingsNotifier>().setDarkMode(value),
          ),
          ListTile(
            title: const Text('Поиск по умолчанию'),
            subtitle: const Text('Что показывать при запуске'),
            trailing: DropdownButton<String>(
              value: settings.defaultQuery,
              items: [
                for (final query in _queries)
                  DropdownMenuItem(value: query, child: Text(query)),
              ],
              onChanged: (value) {
                if (value != null) {
                  context.read<SettingsNotifier>().setDefaultQuery(value);
                }
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('О приложении'),
            onTap: () => Navigator.pushNamed(context, Routes.about),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Выйти'),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }

  Widget _avatar(String? path) {
    const placeholder = Icon(Icons.person, size: 48);
    return ClipOval(
      child: SizedBox.square(
        dimension: 96,
        child: ColoredBox(
          color: Colors.black12,
          child: path == null
              ? placeholder
              : Image.file(
                  File(path),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => placeholder,
                ),
        ),
      ),
    );
  }

  Future<void> _takePhoto(BuildContext context) async {
    final status = await Permission.camera.request();
    if (!context.mounted) return;

    if (status.isPermanentlyDenied) {
      await _askToOpenSettings(context);
      return;
    }
    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Без доступа к камере фото не сделать.')),
      );
      return;
    }

    final picked = await ImagePicker().pickImage(
      source: ImageSource.camera,
      maxWidth: 600,
    );
    if (picked == null || !context.mounted) return;

    final ok = await context.read<SettingsNotifier>().savePhoto(picked.path);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось сохранить фото.')),
      );
    }
  }

  Future<void> _askToOpenSettings(BuildContext context) async {
    final open = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Нет доступа к камере'),
        content: const Text(
          'Вы запретили доступ к камере. Разрешите его в настройках телефона.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Открыть настройки'),
          ),
        ],
      ),
    );
    if (open == true) await openAppSettings();
  }

  Future<void> _signOut(BuildContext context) async {
    await context.read<AuthNotifier>().signOut();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, Routes.login, (_) => false);
  }
}
