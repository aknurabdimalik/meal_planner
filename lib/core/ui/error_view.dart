import 'package:flutter/material.dart';

import '../api/api_exception.dart';

String errorText(ApiException error) => switch (error) {
  NoConnectionException() => 'Нет интернета. Проверьте подключение.',
  UnauthorizedException() => 'Нужно войти заново.',
  NotFoundException() => 'Не найдено.',
  RequestException(:final statusCode) => 'Запрос отклонён ($statusCode).',
  ServerException(:final statusCode) => 'Ошибка сервера ($statusCode).',
  BadResponseException() => 'Сервер прислал непонятные данные.',
};

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(errorText(error), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Повторить')),
          ],
        ),
      ),
    );
  }
}
