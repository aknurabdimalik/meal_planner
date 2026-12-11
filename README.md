# Meal Planner

Студентка находит рецепт, добавляет его в план на нужный день и перед походом в магазин получает общий список покупок.

| Рецепты | Рецепт | Мой план | Покупки |
|---|---|---|---|
| ![](docs/screenshots/catalogue.png) | ![](docs/screenshots/detail.png) | ![](docs/screenshots/plan.png) | ![](docs/screenshots/shopping.png) |

## Запуск

```bash
flutter pub get
flutter run                                          # настоящие API, окружение dev
flutter run --dart-define=USE_FAKES=true             # без сети, фейковые данные
flutter run --dart-define-from-file=env/prod.json    # окружение prod
flutter test
```

Вход с настоящими API: `emilys` / `emilyspass` (тестовый пользователь dummyjson).
Вход с фейками: `demo` / `demo1234`.

## Сборка релиза

```bash
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=symbols/<версия> --dart-define-from-file=env/prod.json
```

Нужен свой `android/key.properties` с ключом; в репозитории его нет.

## Архитектура

1. Экраны (`features/*/…_screen.dart`) только рисуют состояние и вызывают методы notifier'а.
2. Один `ChangeNotifier` на фичу: состояние sealed (Loading / Loaded / Failed), без `BuildContext`.
3. Репозитории за `abstract interface`: `Http…` ходит в сеть, `Fake…` для тестов и защиты; выбор только в `main.dart`.
4. `ApiClient` (`core/api`) — единственное место с `http`: таймаут, Bearer-токен, лог, коды → sealed `ApiException`.
5. Хранение: токен — `flutter_secure_storage`, настройки — `shared_preferences`, кэш каталога и фото — папка документов.

## Данные

| Что | Откуда |
|---|---|
| Рецепты (каталог) | TheMealDB, `www.themealdb.com` |
| Мой план (CRUD) | MockAPI, `6b182e7e130972d84bdd18be.mockapi.io/plans` |
| Вход | dummyjson, `dummyjson.com/auth/login` |

## Качество

- Тесты: **65**, без сети, ~5 секунд.
- `flutter analyze`: `No issues found!`
- `dart format --output=none --set-exit-if-changed .`: `0 changed`
- `tool/check_layers.sh`: пустой вывод

## Команда

| Область | Владелец | Ревьюер |
|---|---|---|
| Все фичи, `core/`, тесты, релиз | Акнур | — (сдаю одна) |

## Решения

Полный список с отвергнутыми вариантами — [docs/decisions.md](docs/decisions.md).

Состояние хранится в `ChangeNotifier` через `provider`, потому что этого достаточно и так учили в курсе (Акнур).
Ошибки сети — sealed-класс, чтобы компилятор заставил каждый экран обработать каждую ошибку (Акнур).
У каждого репозитория есть фейк, поэтому приложение запускается без сети с `USE_FAKES=true` (Акнур).
План хранится на MockAPI: один адрес работает и с эмулятора, и с телефона без настройки (Акнур).
Токен лежит в защищённом хранилище, а не в настройках, потому что он равен паролю (Акнур).
Последний список рецептов кэшируется в файл и показывается с плашкой, когда нет сети (Акнур).
Поиск ждёт паузу 400 мс, чтобы слово из пяти букв отправило один запрос, а не пять (Акнур).
Ответ 401 возвращает на вход через функцию, которую получает `ApiClient`, поэтому `core` не зависит от фич (Акнур).
Список покупок собирается в чистой функции `ShoppingList.build`, чтобы соединение плана и каталога можно было проверить тестом (Акнур).

## Чек-лист перед релизом

- [x] `flutter analyze` — 0 замечаний (раздел «Качество»)
- [x] `dart format` — без изменений
- [x] `tool/check_layers.sh` — пусто
- [x] Все тесты зелёные без сети
- [x] `applicationId = kz.aknur.meal_planner` — `android/app/build.gradle.kts`
- [x] Версия поднята: `1.1.0+2` — `pubspec.yaml`
- [x] Свой ключ; `key.properties` и `*.jks` не в Git — `git check-ignore android/key.properties`
- [x] Релиз подписан моим ключом — `docs/release_cert.txt`
- [x] `--obfuscate --split-debug-info`, символы приложены к релизу на GitHub
- [x] `INTERNET` в основном манифесте; только нужные разрешения (INTERNET, CAMERA); текст для iOS
- [x] Своя адаптивная иконка и заставка Android 12
- [x] Имя приложения «Meal Planner»
- [x] «О приложении» показывает release / prod — `docs/screenshot_about_release.png`
- [ ] Установлено из APK на настоящий телефон через мобильный интернет

## Видео

`docs/demo.mp4` — 2 минуты: вход → поиск → рецепт → в план → список покупок → профиль.