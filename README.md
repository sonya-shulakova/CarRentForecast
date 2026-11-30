# CarRentForecast

**CarRentForecast** — настольное приложение для Windows, предназначенное для прогнозирования спроса на автомобили в сервисе проката и оценки загрузки автопарка.

Приложение построено на Flutter/Dart, а вычисления выполняет C++-ядро. Взаимодействие между Dart и C++ реализовано через Dart FFI.

## 1. Используемые технологии

- **Flutter** — пользовательский интерфейс Windows-приложения.
- **Dart** — логика приложения и подготовка данных для расчёта.
- **C++** — математическое ядро прогнозирования.
- **Dart FFI** — вызов экспортируемой функции C++ из Dart.
- **CMake** — автоматическая сборка C++ DLL и подключение её к Windows-приложению.
- **Visual Studio Community (MSVC)** — компилятор и инструменты сборки Windows-приложения.

## 2. Структура проекта

```text
CarRentForecast/
├── README.md
├── carrent_forecast/                  # Flutter-приложение
│   ├── lib/
│   │   ├── main.dart                  # интерфейс приложения
│   │   └── forecast_service.dart      # вызов C++-ядра через Dart FFI
│   ├── windows/
│   │   ├── CMakeLists.txt             # подключение C++-ядра к сборке Flutter
│   │   └── runner/
│   │       └── CMakeLists.txt         # сборка приложения и копирование DLL
│   └── pubspec.yaml                   # зависимости Flutter/Dart
└── cpp/
    └── CarRentCore/
        ├── CarRentCore.cpp            # исходный код C++-ядра
        ├── CMakeLists.txt             # правила сборки DLL
        └── ...
```

## 3. Что необходимо установить

Для сборки и запуска проекта на новом компьютере с Windows потребуются следующие инструменты.

### 3.1. Visual Studio Code

1. Скачать Visual Studio Code: https://code.visualstudio.com/
2. Установить и запустить программу.
3. В разделе **Extensions** установить расширение **Flutter** от Dart Code. Расширение Dart устанавливается вместе с Flutter extension.

### 3.2. Flutter SDK

1. Открыть официальную инструкцию для Windows: https://docs.flutter.dev/get-started/install/windows/desktop
2. Скачать Flutter SDK и распаковать его, например, в `C:\src\flutter`.
3. Добавить `C:\src\flutter\bin` в системную переменную `Path` согласно инструкции Flutter.
4. Открыть новый терминал и выполнить:

```powershell
flutter --version
flutter doctor
```

Flutter SDK включает Dart SDK отдельно устанавливать Dart не требуется. Команда `flutter doctor` проверяет окружение и сообщает, каких компонентов не хватает.

### 3.3. Visual Studio Community с поддержкой C++

1. Скачать Visual Studio Community: https://visualstudio.microsoft.com/vs/community/
2. Запустить Visual Studio Installer.
3. При выборе компонентов отметить рабочую нагрузку **Desktop development with C++** («Разработка классических приложений на C++»).
4. Установить выбранные компоненты.

Эта рабочая нагрузка предоставляет компилятор MSVC и инструменты, необходимые CMake для сборки Windows-приложения и C++ DLL. **Visual Studio Code не заменяет Visual Studio Community и компилятор C++.**

## 4. Получение проекта

### Вариант 1. Клонирование через Git

Открыть PowerShell или терминал и выполнить:

```powershell
git clone https://github.com/sonya-shulakova/CarRentForecast.git
cd CarRentForecast
```

### Вариант 2. Скачивание ZIP

1. Открыть страницу репозитория: https://github.com/sonya-shulakova/CarRentForecast
2. Нажать **Code → Download ZIP**.
3. Распаковать архив в удобную папку.

## 5. Открытие и запуск приложения

1. Запустить Visual Studio Code.
2. Выбрать **File → Open Folder**.
3. Открыть папку `carrent_forecast` внутри репозитория. Важно открыть именно её: в ней находится файл `pubspec.yaml`.
4. Открыть терминал VS Code через **Terminal → New Terminal**.
5. Установить зависимости Flutter:

```powershell
flutter pub get
```

6. Проверить настройки окружения:

```powershell
flutter doctor
```

7. Запустить приложение в режиме разработки:

```powershell
flutter run -d windows
```

Для создания Release-сборки выполнить:

```powershell
flutter build windows
```

## 6. Автоматическая сборка и подгрузка C++ DLL

**В проекте настроена автоматическая сборка и подгрузка динамической библиотеки `CarRentCore.dll`. Отдельно открывать `CarRentCore.sln`, вручную собирать DLL или копировать её в папку приложения не требуется.**

Автоматизация реализована средствами CMake и состоит из следующих этапов:

1. C++-проект из `cpp/CarRentCore` подключён к Windows-сборке Flutter через `add_subdirectory`.
2. При выполнении `flutter run -d windows` или `flutter build windows` CMake собирает исходный файл `CarRentCore.cpp` в динамическую библиотеку `CarRentCore.dll`.
3. После сборки Windows-приложения команда `POST_BUILD` автоматически копирует созданную DLL в тот же каталог, где находится исполняемый файл приложения.
4. При запуске Dart-код из `forecast_service.dart` загружает библиотеку по имени `CarRentCore.dll` с помощью `DynamicLibrary.open(...)` и вызывает экспортируемую функцию C++ через FFI.

Таким образом, в настройках проекта **не используется абсолютный путь к DLL на компьютере разработчика**. Библиотека собирается из исходного кода, входящего в репозиторий, и автоматически размещается рядом с `.exe`.

### Где проверить результат сборки

После команды `flutter build windows` исполняемый файл и DLL должны находиться в каталоге:

```text
carrent_forecast/build/windows/x64/runner/Release/
```

В этой папке должны присутствовать:

```text
carrent_forecast.exe
CarRentCore.dll
```

Для проверки наличия DLL в PowerShell из папки `carrent_forecast` можно выполнить:

```powershell
Test-Path .\build\windows\x64\runner\Release\CarRentCore.dll
```

Результат `True` означает, что файл DLL находится в указанном каталоге.

## 7. Общая схема работы приложения

1. Пользователь взаимодействует с интерфейсом Flutter.
2. Dart подготавливает данные для прогнозирования.
3. `forecast_service.dart` загружает `CarRentCore.dll` и вызывает экспортируемую функцию `calculateForecast()` через Dart FFI.
4. C++-ядро выполняет расчёты и возвращает результаты.
5. Flutter отображает результаты прогноза в интерфейсе.

## 8. Примечание об исходных данных

C++-ядро получает подготовленные приложением данные в виде массивов дней начала аренды и продолжительности аренды. В текущей реализации не заявлена самостоятельная загрузка данных из CSV-файла, базы данных или внешнего API: данные формируются приложением и передаются в C++-модуль.

## 9. Репозиторий

GitHub: https://github.com/sonya-shulakova/CarRentForecast
