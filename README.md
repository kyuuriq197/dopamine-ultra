# Dopamine Ultra 4.1

Независимый **визуальный симулятор** в стиле Dopamine, написанный на SwiftUI.
Приложение воспроизводит интерфейс и демонстрационные сценарии, но **не выполняет
джейлбрейк**, не получает root-доступ, не устанавливает пакеты и не изменяет
устройство.

> Это неофициальный проект. Он не связан с opa334 / Dopamine и не одобрен ими.

## Что внутри

- Выбор сценария при запуске: полный прогон, быстрый старт и демонстрационная ошибка.
- Пошаговая симуляция загрузки ядра с процентами и журналом событий.
- Статусы Root, Bootstrap и Environment, экран подробностей и история запусков.
- Панель выбора Sileo / Zebra перед первым полным запуском.
- Настройки: тема, светлое/тёмное оформление, язык (RU/EN), скорость, проценты,
  подробный журнал, множитель Jetsam, твики, JIT, сброс данных.
- Оригинальная визуальная база Dopamine (aurora-фоны, логотип, прозрачные карточки)
  используется по лицензии MIT с указанием авторства.
- Все действия имитационные: respring и reboot userspace показывают только
  анимированный оверлей.

## Требования

- iOS 16.0 или новее.
- iPhone (портретная ориентация).
- Для сборки: macOS, Xcode 16+, [XcodeGen](https://github.com/yonaskolb/XcodeGen).

## Сборка

```bash
brew install xcodegen
xcodegen generate
open DopamineUltra.xcodeproj
```

Либо из терминала:

```bash
xcodebuild \
  -project DopamineUltra.xcodeproj \
  -scheme DopamineUltra \
  -configuration Release \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  build
```

## Неподписанная IPA

GitHub Actions собирает `DopamineUltra-4.1-unsigned.ipa` без подписи:
[Actions → Build Dopamine Ultra](../../actions/workflows/build.yml).

Неподписанную IPA **нельзя установить напрямую**. Её нужно подписать своим
Apple ID, например через AltStore, Sideloadly или Xcode. Приложение никогда не
запрашивает и не сохраняет пароль Apple ID. Бесплатная подпись обычно действует
7 дней и требует повторной переподписи.

## Языки

Интерфейс переключается между русским и английским в настройках или кнопкой
языка на стартовом экране. Язык «Системный» следует языку iOS.

## Структура

```
DopamineUltra/
  Sources/
    App/          точка входа, фон, корневой экран
    Design/       темы, компоненты, контролы, локализация
    Models/       состояние приложения и модели данных
    Views/        стартовый экран, главный экран, симуляция, настройки, кредиты
  Resources/      ассеты, AppIcon, PrivacyInfo, лицензия Dopamine
  Support/        Info.plist
project.yml       проект XcodeGen
```

## Авторы и лицензии

- Разработчик: **kyuuriq**
- Проект: **Dopamine Ultra**, версия **4.1**
- Вдохновение и часть визуальных ресурсов: [Dopamine](https://github.com/opa334/Dopamine)
  by Lars Fröder (opa334), лицензия MIT. Полный текст:
  [`THIRD_PARTY_DOPAMINE_LICENSE.md`](THIRD_PARTY_DOPAMINE_LICENSE.md).
- Sileo и Zebra — иконки соответствующих проектов; права принадлежат их авторам.

Dopamine Ultra не является официальным приложением Dopamine и не претендует на
связь с его авторами.
