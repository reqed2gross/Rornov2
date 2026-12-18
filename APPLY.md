# Сборка и проверка Rorno

Корневой CMake-проект собирает нативное Windows-приложение на Qt 6.12.1 и C++17 с QML через `qt_add_qml_module`. Основной экран находится в `qml/Main.qml`; существующие модели и API-клиент сохраняются в `src/`.

## Требования

- Windows 10/11, Visual Studio 2026 с MSVC и CMake 3.21+.
- Qt 6.12.1 для `msvc2022_64` с Quick Controls 2, Network и Multimedia.

## Сборка (PowerShell из корня проекта)

```powershell
$Qt = "C:\Qt\6.12.1\msvc2022_64"
cmake -S . -B out\build\desktop -DCMAKE_PREFIX_PATH="$Qt" -DCMAKE_BUILD_TYPE=Release
cmake --build out\build\desktop --config Release
cmake --build out\build\desktop --target all_qmllint --config Release
.\out\build\desktop\Release\Rule34App.exe
```

Замените `$Qt` на каталог установленного desktop-комплекта Qt 6.12.1. Если генератор складывает exe непосредственно в каталог сборки, запускайте `out\build\desktop\Rule34App.exe`.

Настройки хранятся в `QStandardPaths::AppConfigLocation`, медиа-кэш — в `QStandardPaths::CacheLocation`, загрузки — в `QStandardPaths::DownloadLocation\Rorno`.

## Проверочный список

1. Окно запускается без QML parser/runtime errors; `all_qmllint` не выдаёт предупреждений.
2. Выполните поиск: пустая выдача показывает «Нет постов», сетевые ошибки показывают состояние ошибки.
3. Откройте изображения и видео. Видеоплеер использует `MediaPlayer`/`AudioOutput` и `VideoOutput`.
4. Проверьте вкладки, избранное, выбор папки загрузок и сохранение настроек после повторного запуска.

Сборка выполняется только корневым `CMakeLists.txt`; неиспользуемые и неработоспособные legacy-компоненты Qt Widgets удалены после проверки отсутствия зависимостей.
