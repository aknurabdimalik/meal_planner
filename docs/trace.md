# Разбор стека ошибки

Ошибка вызвана специально: в начало `build()` экрана «О приложении»
временно добавлена строка `throw StateError('planted crash');`.
После разбора строка удалена.

## Стек (начало)

```
StateError: Bad state: planted crash
#0  _AboutScreenState.build (package:meal_planner/features/about/about_screen.dart:18:5)
#1  StatefulElement.build (package:flutter/src/widgets/framework.dart:5944:27)
#2  ComponentElement.performRebuild (package:flutter/src/widgets/framework.dart:5830:15)
#3  StatefulElement.performRebuild (package:flutter/src/widgets/framework.dart:5995:11)
#4  Element.rebuild (package:flutter/src/widgets/framework.dart:5542:7)
```

## Разбор

| Что | Значение |
|---|---|
| Сообщение | `Bad state: planted crash` — исключение типа `StateError` |
| Первый свой кадр | `#0 _AboutScreenState.build` |
| Файл | `lib/features/about/about_screen.dart` |
| Строка и столбец | `18:5` — строка 18, символ 5 (начало `throw`) |
| Путь | Профиль → «О приложении» → `build()` экрана выбросил исключение, экран стал красным |

## Как читать стек

- Кадры идут сверху вниз: `#0` — где ошибка случилась, ниже — кто вызвал этот код.
- Кадры `package:flutter/...` — код самого Flutter, ошибку там искать не нужно.
- Нужен **первый кадр с `package:meal_planner/...`** — это наш код.
- Числа после имени файла — `строка:столбец`. По ним сразу открываем нужное место.