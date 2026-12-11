#!/usr/bin/env bash
# Пакет http можно подключать только в lib/core/api/ и в *_repository.dart.
# Скрипт печатает файлы-нарушители. Пустой вывод — всё в порядке.
grep -rl "package:http" lib/ \
  | grep -v '^lib/core/api/' \
  | grep -v '_repository\.dart$' \
  || true