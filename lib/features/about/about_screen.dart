import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('О приложении')),
      body: FutureBuilder<PackageInfo>(
        future: _info,
        builder: (context, snapshot) {
          final info = snapshot.data;
          final version = info == null
              ? '…'
              : '${info.version} (${info.buildNumber})';
          return ListView(
            children: [
              _row('Версия', version),
              _row('Режим', Env.buildMode),
              _row('Окружение', Env.name),
              _row('Данные', Env.useFakes ? 'фейковые' : 'настоящие'),
              _row('Рецепты', Env.mealsHost),
              _row('План', Env.plansHost),
              _row('Вход', Env.authHost),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Лицензии'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Meal Planner',
                  applicationVersion: version,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(String label, String value) =>
      ListTile(title: Text(label), trailing: Text(value));
}
