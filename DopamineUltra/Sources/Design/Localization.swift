import Foundation

enum AppLanguage: String, CaseIterable, Codable, Identifiable {
    case system
    case russian = "ru"
    case english = "en"

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .system: return "common.system"
        case .russian: return "lang.ru"
        case .english: return "lang.en"
        }
    }

    var shortTitle: String {
        switch self {
        case .system: return "SYS"
        case .russian: return "РУ"
        case .english: return "EN"
        }
    }
}

enum Localized {
    static func effectiveCode(for preference: AppLanguage) -> String {
        switch preference {
        case .russian:
            return "ru"
        case .english:
            return "en"
        case .system:
            let preferred = Locale.preferredLanguages.first?.lowercased() ?? "en"
            return preferred.hasPrefix("ru") ? "ru" : "en"
        }
    }

    static func text(_ key: String, languageCode: String) -> String {
        let table = languageCode == "ru" ? ru : en
        return table[key] ?? en[key] ?? key
    }

    static let en: [String: String] = [
        // Common
        "common.close": "Close",
        "common.cancel": "Cancel",
        "common.continue": "Continue",
        "common.retry": "Retry",
        "common.done": "Done",
        "common.system": "System",
        "common.reset": "Reset",
        "common.copy": "Copy",
        "common.on": "On",
        "common.off": "Off",
        "common.back": "Back",

        // App
        "app.title": "Dopamine Ultra",
        "app.subtitle": "Visual jailbreak simulator",

        // Launch
        "launch.kicker": "VISUAL DEMO",
        "launch.heading": "Choose a scenario",
        "launch.hint": "You can change these later in Settings.",
        "launch.open": "Open simulator",
        "launch.disclaimer": "Visual simulation only. This app does not modify your device, install packages, or gain system access.",
        "launch.version": "Version %@ (%@)",
        "launch.dismiss": "Return without changes",

        // Demo modes
        "mode.full.title": "Full run",
        "mode.full.subtitle": "From kernel loading to a ready environment.",
        "mode.quick.title": "Quick start",
        "mode.quick.subtitle": "The environment is already prepared for a demo.",
        "mode.failure.title": "Failure test",
        "mode.failure.subtitle": "A deterministic error followed by a retry.",

        // Language
        "lang.ru": "Russian",
        "lang.en": "English",
        "lang.system": "System",
        "lang.title": "Language",

        // Main
        "main.subtitle.version": "iOS 16+ · visual demo",
        "main.subtitle.author": "Independent simulator by kyuuriq",
        "main.button.jailbreak": "Jailbreak",
        "main.button.jailbroken": "Jailbroken",
        "main.button.retry": "Retry jailbreak",
        "main.simulatorBadge": "SIMULATOR",

        // Actions
        "actions.settings": "Settings",
        "actions.respring": "Restart SpringBoard",
        "actions.reboot": "Reboot Userspace",
        "actions.credits": "Credits",

        // Status
        "status.root": "ROOT",
        "status.bootstrap": "BOOTSTRAP",
        "status.environment": "ENVIRONMENT",
        "status.root.idle": "Not mounted",
        "status.root.working": "Mounting",
        "status.root.ready": "Mounted",
        "status.root.failed": "Error",
        "status.bootstrap.idle": "Missing",
        "status.bootstrap.working": "Installing",
        "status.bootstrap.ready": "Ready",
        "status.bootstrap.failed": "Error",
        "status.environment.idle": "Idle",
        "status.environment.working": "Starting",
        "status.environment.ready": "Active",
        "status.environment.failed": "Error",
        "status.accessibility": "Environment status. Tap for details.",
        "status.accessibilityHint": "Shows the simulated Root, Bootstrap, and Environment details.",

        // Simulation
        "sim.title.running": "Jailbreaking",
        "sim.title.done": "Done",
        "sim.title.failed": "Failed",
        "sim.demoError": "DEMO ERROR",
        "sim.failureMessage": "The simulation stopped at “%@”. This is a deliberate demo error — retry to complete the scenario.",
        "sim.retry": "Retry",
        "sim.continue": "Continue",
        "sim.close": "Close",
        "sim.copyLog": "Copy log",
        "sim.copied": "Log copied to the clipboard",
        "sim.cancelA11y": "Stop simulation",
        "sim.cancelTitle": "Stop the simulation?",
        "sim.cancelMessage": "The demo will stop and the environment will return to its initial state.",
        "sim.cancelConfirm": "Stop",
        "sim.keepRunning": "Keep running",
        "sim.percent": "%d%%",
        "sim.successMessage": "The demo environment is ready. No system changes were made.",
        "sim.eventLog": "Event log",
        "sim.simulated": "Simulation only",

        // Simulation log
        "log.demoInit": "Starting demo environment",
        "log.demoNote": "Visual simulation: no commands are executed",
        "log.kernel": "Loading kernel image",
        "log.kexploit": "Launching kexploitd",
        "log.oobpci": "Launching oobPCI",
        "log.rw": "Gaining r/w",
        "log.patch": "Patchfinding",
        "log.pac": "Bypassing PAC",
        "log.ppl": "Bypassing PPL",
        "log.env": "Initializing jailbreak environment",
        "log.bind": "Applying bind mount",
        "log.trustcache": "Loading BaseBin TrustCache",
        "log.iconcache": "Rebuilding icon cache",
        "log.managers": "Registering package managers",
        "log.reboot": "Rebooting userspace",
        "log.springboard": "Starting SpringBoard",
        "log.done": "Done",
        "log.retry": "Retrying after failure",
        "log.verbose.mount": "Checking mount points",
        "log.verbose.memory": "Reserving demo sandbox memory",
        "log.verbose.sync": "Syncing Sileo and Zebra selections",
        "log.fail": "Error: failed to bypass PPL (demo)",

        // Settings
        "settings.title": "Settings",
        "settings.a11yClose": "Close settings",
        "settings.section.demo": "Demo",
        "settings.section.appearance": "Appearance",
        "settings.section.jailbreak": "Simulation settings",
        "settings.section.data": "Data",
        "settings.demoMode": "Demo mode",
        "settings.speed": "Speed",
        "settings.showPercent": "Show percentage",
        "settings.verbose": "Verbose logs",
        "settings.theme": "Theme",
        "settings.appearance": "Appearance",
        "settings.language": "Language",
        "settings.tweaks": "Tweak Injection",
        "settings.jit": "Allow JIT in Apps",
        "settings.jetsam": "Jetsam Multiplier",
        "settings.managers": "Package Managers",
        "settings.managersNote": "Choose at least one manager to start the demo.",
        "settings.recommended": "Recommended",
        "settings.resetSimulation": "Reset simulation",
        "settings.resetSettings": "Reset settings",
        "settings.versionFooter": "Dopamine Ultra %@ (%@) · simulator",
        "settings.disclaimer": "This simulator does not modify the system, install packages, or request passwords.",
        "settings.resetSimMessage": "Reset the Root, Bootstrap, and Environment states? The event log will be cleared.",
        "settings.resetSettingsMessage": "Restore all defaults? Theme, language, demo mode, and simulation state will be reset.",
        "settings.appliedQuick": "Quick start enabled: environment ready (demo).",
        "settings.appliedMode": "Demo mode applied.",
        "settings.appearance.system": "System",
        "settings.appearance.dark": "Dark",
        "settings.appearance.light": "Light",
        "settings.noManagers": "None selected",

        // Package managers
        "pkg.title": "Select Package Manager(s)",
        "pkg.message": "If unsure, choose Sileo. This is a visual choice only — no packages are installed.",
        "pkg.continue": "Continue",
        "pkg.cancel": "Cancel",
        "pkg.required": "Select at least one package manager.",
        "pkg.recommended": "Recommended",
        "pkg.selectedCount": "%d selected",

        // Credits
        "credits.title": "Credits",
        "credits.about": "About",
        "credits.developer": "Developer",
        "credits.project": "Project",
        "credits.version": "Version",
        "credits.description": "Independent visual simulator inspired by Dopamine.",
        "credits.sourceCode": "Source Code",
        "credits.links": "Links",
        "credits.opensInSafari": "Opens in Safari.",
        "credits.license": "Dopamine License (MIT)",
        "credits.original": "Original Dopamine",
        "credits.originalCredits": "Original credits",
        "credits.uiDesign": "UI and Design",
        "credits.disclaimer": "This is an independent project. It is not affiliated with or endorsed by opa334 and is not an official Dopamine app. The Dopamine name is used only to credit inspiration. The interface and some visual assets are used under the MIT License (© 2023–2024 Lars Fröder).",
        "credits.thanks": "Special thanks",
        "credits.thanksBody": "opa334 — Dopamine; tomt000, sourcelocation, and xerus — UI and design; évelyne — ElleKit; and all Dopamine contributors.",
        "credits.docs": "Documentation",

        // License
        "license.title": "Dopamine License",
        "license.note": "Visual assets and interface inspiration come from Dopamine, distributed under the MIT License.",
        "license.footer": "The full MIT text is included in the application bundle as THIRD_PARTY_DOPAMINE_LICENSE.md.",

        // Environment
        "env.title": "Environment",
        "env.subtitle": "Demo values",
        "env.active": "Environment active. Root, Bootstrap, and Environment are ready.",
        "env.idle": "The simulation has not been started yet.",
        "env.failed": "The last simulation ended with an error.",
        "env.retry": "Retry simulation",
        "env.recentRuns": "Recent runs",
        "env.noRuns": "No runs yet",
        "env.run": "Run simulation",
        "env.root.note": "Simulated root filesystem mount.",
        "env.bootstrap.note": "Simulated bootstrap installation.",
        "env.environment.note": "Simulated jailbreak environment.",
        "env.success": "Success",
        "env.failure": "Failed",
        "env.stopped": "Stopped",
        "env.packageManagers": "Package Managers",
        "env.noneSelected": "None selected",
        "env.jetsam": "Jetsam",
        "env.disclaimer": "All values are visual and stored only inside the app.",
        "env.close": "Close environment details",

        // Alerts
        "alert.respring.title": "Restart SpringBoard?",
        "alert.respring.message": "This is a visual simulation. SpringBoard and your device will not actually restart.",
        "alert.respring.confirm": "Restart",
        "alert.reboot.title": "Reboot Userspace?",
        "alert.reboot.message": "This is a visual simulation. Your device will not reboot and no data will be changed.",
        "alert.reboot.confirm": "Reboot",
        "alert.resetSimulation.title": "Reset simulation?",
        "alert.resetSettings.title": "Reset settings?",

        // Transient states
        "transient.respring": "Restarting SpringBoard…",
        "transient.reboot": "Rebooting userspace…",
        "transient.respringDone": "SpringBoard restarted (simulation)",
        "transient.rebootDone": "Userspace rebooted (simulation)",
        "transient.note": "Simulation only — nothing will restart.",

        // Toasts
        "toast.needJailbreak": "Run the jailbreak demo first.",
        "toast.copied": "Copied to the clipboard",
        "toast.scenarioReset": "Simulation reset",
        "toast.settingsReset": "Settings restored",
        "toast.simulationStopped": "Simulation stopped"
    ]

    static let ru: [String: String] = [
        // Common
        "common.close": "Закрыть",
        "common.cancel": "Отмена",
        "common.continue": "Продолжить",
        "common.retry": "Повторить",
        "common.done": "Готово",
        "common.system": "Системный",
        "common.reset": "Сбросить",
        "common.copy": "Копировать",
        "common.on": "Вкл.",
        "common.off": "Выкл.",
        "common.back": "Назад",

        // App
        "app.title": "Dopamine Ultra",
        "app.subtitle": "Визуальный симулятор джейлбрейка",

        // Launch
        "launch.kicker": "ВИЗУАЛЬНАЯ ДЕМОНСТРАЦИЯ",
        "launch.heading": "Выберите сценарий",
        "launch.hint": "Настройки можно изменить позже.",
        "launch.open": "Открыть симулятор",
        "launch.disclaimer": "Только визуальная симуляция. Приложение не изменяет устройство, не устанавливает пакеты и не получает доступ к системе.",
        "launch.version": "Версия %@ (%@)",
        "launch.dismiss": "Вернуться без изменений",

        // Demo modes
        "mode.full.title": "Полный прогон",
        "mode.full.subtitle": "От загрузки ядра до готовой среды.",
        "mode.quick.title": "Быстрый старт",
        "mode.quick.subtitle": "Среда уже подготовлена для показа.",
        "mode.failure.title": "Сценарий ошибки",
        "mode.failure.subtitle": "Детерминированный сбой и повторная попытка.",

        // Language
        "lang.ru": "Русский",
        "lang.en": "English",
        "lang.system": "Системный",
        "lang.title": "Язык",

        // Main
        "main.subtitle.version": "iOS 16+ · визуальная демонстрация",
        "main.subtitle.author": "Независимый симулятор от kyuuriq",
        "main.button.jailbreak": "Джейлбрейк",
        "main.button.jailbroken": "Джейлбрейк активен",
        "main.button.retry": "Повторить джейлбрейк",
        "main.simulatorBadge": "СИМУЛЯТОР",

        // Actions
        "actions.settings": "Настройки",
        "actions.respring": "Перезапустить SpringBoard",
        "actions.reboot": "Перезагрузить Userspace",
        "actions.credits": "Благодарности",

        // Status
        "status.root": "ROOT",
        "status.bootstrap": "BOOTSTRAP",
        "status.environment": "ENVIRONMENT",
        "status.root.idle": "Не смонтирован",
        "status.root.working": "Монтирование",
        "status.root.ready": "Смонтирован",
        "status.root.failed": "Ошибка",
        "status.bootstrap.idle": "Отсутствует",
        "status.bootstrap.working": "Установка",
        "status.bootstrap.ready": "Готов",
        "status.bootstrap.failed": "Ошибка",
        "status.environment.idle": "Ожидание",
        "status.environment.working": "Запуск",
        "status.environment.ready": "Активна",
        "status.environment.failed": "Ошибка",
        "status.accessibility": "Состояние среды. Нажмите, чтобы открыть подробности.",
        "status.accessibilityHint": "Показать подробности симулированных Root, Bootstrap и Environment.",

        // Simulation
        "sim.title.running": "Джейлбрейк",
        "sim.title.done": "Готово",
        "sim.title.failed": "Неудачно",
        "sim.demoError": "ДЕМО-ОШИБКА",
        "sim.failureMessage": "Симуляция прервалась на этапе «%@». Это демонстрационная ошибка — повторите попытку, чтобы пройти сценарий до конца.",
        "sim.retry": "Повторить",
        "sim.continue": "Продолжить",
        "sim.close": "Закрыть",
        "sim.copyLog": "Скопировать журнал",
        "sim.copied": "Журнал скопирован в буфер обмена",
        "sim.cancelA11y": "Прервать симуляцию",
        "sim.cancelTitle": "Прервать симуляцию?",
        "sim.cancelMessage": "Демонстрация остановится, среда вернётся в исходное состояние.",
        "sim.cancelConfirm": "Прервать",
        "sim.keepRunning": "Продолжить",
        "sim.percent": "%d%%",
        "sim.successMessage": "Демонстрационная среда готова. Изменения системы не вносились.",
        "sim.eventLog": "Журнал событий",
        "sim.simulated": "Только симуляция",

        // Simulation log
        "log.demoInit": "Запуск демонстрационного окружения",
        "log.demoNote": "Визуальная симуляция: команды не выполняются",
        "log.kernel": "Загрузка образа ядра",
        "log.kexploit": "Запуск kexploitd",
        "log.oobpci": "Запуск oobPCI",
        "log.rw": "Получение доступа r/w",
        "log.patch": "Поиск патчей (patchfinding)",
        "log.pac": "Обход PAC",
        "log.ppl": "Обход PPL",
        "log.env": "Инициализация среды джейлбрейка",
        "log.bind": "Применение bind mount",
        "log.trustcache": "Загрузка BaseBin TrustCache",
        "log.iconcache": "Пересборка кэша иконок",
        "log.managers": "Регистрация менеджеров пакетов",
        "log.reboot": "Перезапуск userspace",
        "log.springboard": "Запуск SpringBoard",
        "log.done": "Готово",
        "log.retry": "Повторная попытка после ошибки",
        "log.verbose.mount": "Проверка точек монтирования",
        "log.verbose.memory": "Резервирование памяти демо-песочницы",
        "log.verbose.sync": "Синхронизация выбора Sileo и Zebra",
        "log.fail": "Ошибка: не удалось обойти PPL (демо)",

        // Settings
        "settings.title": "Настройки",
        "settings.a11yClose": "Закрыть настройки",
        "settings.section.demo": "Демонстрация",
        "settings.section.appearance": "Оформление",
        "settings.section.jailbreak": "Параметры симуляции",
        "settings.section.data": "Данные",
        "settings.demoMode": "Режим демонстрации",
        "settings.speed": "Скорость",
        "settings.showPercent": "Показывать проценты",
        "settings.verbose": "Расширенные логи",
        "settings.theme": "Тема",
        "settings.appearance": "Оформление",
        "settings.language": "Язык",
        "settings.tweaks": "Внедрение твиков",
        "settings.jit": "Разрешить JIT в приложениях",
        "settings.jetsam": "Множитель Jetsam",
        "settings.managers": "Менеджеры пакетов",
        "settings.managersNote": "Выберите хотя бы один менеджер для запуска демонстрации.",
        "settings.recommended": "Рекомендуется",
        "settings.resetSimulation": "Сбросить симуляцию",
        "settings.resetSettings": "Сбросить настройки",
        "settings.versionFooter": "Dopamine Ultra %@ (%@) · симулятор",
        "settings.disclaimer": "Симулятор не изменяет систему, не устанавливает пакеты и не запрашивает пароли.",
        "settings.resetSimMessage": "Сбросить состояния Root, Bootstrap и Environment? Журнал событий будет очищен.",
        "settings.resetSettingsMessage": "Вернуть все настройки по умолчанию? Тема, язык, режим и состояние симуляции будут сброшены.",
        "settings.appliedQuick": "Быстрый старт включён: среда готова (демо).",
        "settings.appliedMode": "Режим демонстрации применён.",
        "settings.appearance.system": "Системное",
        "settings.appearance.dark": "Тёмное",
        "settings.appearance.light": "Светлое",
        "settings.noManagers": "Не выбраны",

        // Package managers
        "pkg.title": "Выберите менеджер пакетов",
        "pkg.message": "Если не уверены, выберите Sileo. Это только визуальный выбор — пакеты не устанавливаются.",
        "pkg.continue": "Продолжить",
        "pkg.cancel": "Отмена",
        "pkg.required": "Выберите хотя бы один менеджер пакетов.",
        "pkg.recommended": "Рекомендуется",
        "pkg.selectedCount": "Выбрано: %d",

        // Credits
        "credits.title": "Благодарности",
        "credits.about": "О проекте",
        "credits.developer": "Разработчик",
        "credits.project": "Проект",
        "credits.version": "Версия",
        "credits.description": "Независимый визуальный симулятор, вдохновлённый Dopamine.",
        "credits.sourceCode": "Исходный код",
        "credits.links": "Ссылки",
        "credits.opensInSafari": "Открывается в Safari.",
        "credits.license": "Лицензия Dopamine (MIT)",
        "credits.original": "Оригинальный Dopamine",
        "credits.originalCredits": "Оригинальные авторы",
        "credits.uiDesign": "UI и дизайн",
        "credits.disclaimer": "Это независимый проект. Он не связан с opa334, не одобрен им и не является официальным приложением Dopamine. Название Dopamine используется только для указания источника вдохновения. Интерфейс и часть визуальных ресурсов распространяются по лицензии MIT (© 2023–2024 Lars Fröder).",
        "credits.thanks": "Особая благодарность",
        "credits.thanksBody": "opa334 — Dopamine; tomt000, sourcelocation и xerus — UI и дизайн; évelyne — ElleKit; и все участники Dopamine.",
        "credits.docs": "Документация",

        // License
        "license.title": "Лицензия Dopamine",
        "license.note": "Визуальные ресурсы и вдохновение интерфейса — Dopamine, распространяется по лицензии MIT.",
        "license.footer": "Полный текст лицензии MIT включён в бандл приложения как THIRD_PARTY_DOPAMINE_LICENSE.md.",

        // Environment
        "env.title": "Состояние среды",
        "env.subtitle": "Демонстрационные значения",
        "env.active": "Среда активна. Root, Bootstrap и Environment готовы.",
        "env.idle": "Симуляция ещё не запускалась.",
        "env.failed": "Последняя симуляция завершилась ошибкой.",
        "env.retry": "Повторить симуляцию",
        "env.recentRuns": "Последние запуски",
        "env.noRuns": "Пока нет запусков",
        "env.run": "Запустить симуляцию",
        "env.root.note": "Симулированное монтирование корневой ФС.",
        "env.bootstrap.note": "Симулированная установка bootstrap.",
        "env.environment.note": "Симулированная среда джейлбрейка.",
        "env.success": "Успешно",
        "env.failure": "Ошибка",
        "env.stopped": "Прервано",
        "env.packageManagers": "Менеджеры пакетов",
        "env.noneSelected": "Не выбраны",
        "env.jetsam": "Jetsam",
        "env.disclaimer": "Все значения визуальные и хранятся только в приложении.",
        "env.close": "Закрыть подробности",

        // Alerts
        "alert.respring.title": "Перезапустить SpringBoard?",
        "alert.respring.message": "Это визуальная симуляция. SpringBoard и устройство не будут перезапущены.",
        "alert.respring.confirm": "Перезапустить",
        "alert.reboot.title": "Перезагрузить Userspace?",
        "alert.reboot.message": "Это визуальная симуляция. Устройство не будет перезагружено, данные не изменятся.",
        "alert.reboot.confirm": "Перезагрузить",
        "alert.resetSimulation.title": "Сбросить симуляцию?",
        "alert.resetSettings.title": "Сбросить настройки?",

        // Transient states
        "transient.respring": "Перезапуск SpringBoard…",
        "transient.reboot": "Перезагрузка userspace…",
        "transient.respringDone": "SpringBoard перезапущен (симуляция)",
        "transient.rebootDone": "Userspace перезапущен (симуляция)",
        "transient.note": "Только симуляция — ничего не перезапускается.",

        // Toasts
        "toast.needJailbreak": "Сначала запустите демонстрацию джейлбрейка.",
        "toast.copied": "Скопировано в буфер обмена",
        "toast.scenarioReset": "Симуляция сброшена",
        "toast.settingsReset": "Настройки восстановлены",
        "toast.simulationStopped": "Симуляция прервана"
    ]
}
