# flutter-widgets-kobzeva

Практична 5 («Віджети і компоненти»). Невеликий застосунок-вітрина з власними віджетами: профіль, кнопка, анімований лічильник і картка товару. Усе без бекенду, дані лежать у коді.

## Що в застосунку

Три вкладки внизу:

1. **Віджети** - демонстрація: перемикач компактного/розгорнутого профілю, вибір стилю кнопки (primary, secondary, danger, outline), імітація завантаження на кнопці й лічильник, максимум якого можна міняти слайдером.
2. **Товари** - список із шести карток. Спочатку 1,5 с показується shimmer-скелет, потім самі картки. Вниз можна потягнути для перезавантаження.
3. **Профіль** - дані користувача, редагування (з перевіркою імені й e-mail) і список обраних товарів.

У AppBar - значок кошика з кількістю доданих товарів, тап по ньому кошик очищає.

## Власні віджети

| Віджет | Тип | Що вміє |
|---|---|---|
| `CustomButton` | Stateless | 4 стилі, іконка, `isLoading`, кольори з `Theme` |
| `ProfileWidget` | Stateless | аватар з ініціалами, compact/expanded, менший аватар на екрані вужче 360 |
| `AnimatedCounter` | Stateful, `TickerProviderStateMixin` | scale-анімація числа, перехід кольору на максимумі, прогрес, кнопки, що «стискаються» |
| `ProductCard` | Stateful | свайп - обране, тап по картинці - зум, анімація сердечка й кнопки кошика |
| `Shimmer`, `ProductCardSkeleton` | Stateful / Stateless | мерехтлива заглушка на час завантаження |

Контролери анімацій закриваються в `dispose()`. Є тест, що знімає `AnimatedCounter` з екрана й перевіряє, що виняток не вилітає.

## Структура

```
lib/
  main.dart
  models/    user.dart, product.dart
  screens/   home_screen.dart (+ вітрина), products_screen.dart, profile_screen.dart
  widgets/   custom_button, profile_widget, animated_counter, product_card, shimmer
  utils/     constants.dart, themes.dart, app_state.dart
test/        тести віджетів, стану і двох-трьох наскрізних сценаріїв
docs/        architecture.md (діаграми Mermaid)
```

Від переліку в завданні відрізняється тим, що вітрина віджетів живе в `home_screen.dart` (як `ShowcaseTab`), а не в окремому файлі, і є `shimmer.dart`.

## Архітектура

Розкладка за фактичними імпортами в `lib/`. Докладніші схеми потоків є в [docs/architecture.md](docs/architecture.md).

```mermaid
flowchart TD
    main["main.dart: ShopApp"] --> scope["AppScope (InheritedNotifier)"]
    main --> themes["AppThemes"]
    main --> consts["AppConstants"]
    scope --> state["AppState (ChangeNotifier)"]
    main --> home["HomeScreen"]
    home --> showcase["ShowcaseTab"]
    home --> products["ProductsScreen"]
    home --> profile["ProfileScreen"]
    showcase --> counter["AnimatedCounter"]
    showcase --> button["CustomButton"]
    showcase --> pw["ProfileWidget"]
    products --> card["ProductCard"]
    products --> shimmer["Shimmer / ProductCardSkeleton"]
    profile --> pw
    profile --> button
    state --> product["Product"]
    state --> user["User"]
    state --> consts
    consts --> product
    consts --> user
    card --> product
    pw --> user
```

Та сама схема у форматі Draw.io: [docs/architecture.drawio](docs/architecture.drawio), готова картинка - [docs/architecture.png](docs/architecture.png). Файл `.drawio` можна відкрити на публічному сайті [diagrams.net](https://app.diagrams.net/) (File - Open from - Device), входити в акаунт для цього не треба. На картинці й у `.drawio` прибрано лише лінії від `AppState` та `AppConstants` до моделей `Product` і `User`, щоб вони не перетинали решту; замість них там підпис.

![Схема архітектури](docs/architecture.png)

`HomeScreen`, `ProductsScreen` і `ProfileScreen` беруть стан через `AppScope.of(context)`; при `notifyListeners()` перебудовуються лише ті, хто на нього підписаний.

## Стан

`AppState` (`ChangeNotifier`) тримає обране, лічильник кошика і користувача. До дерева він підключений через `AppScope` - це власний `InheritedNotifier`, пакет `provider` не потрібен. Списки в стані не змінюються на місці, а підміняються новими. Схеми потоків і дерево віджетів - у [docs/architecture.md](docs/architecture.md).

## Запуск

```
flutter pub get
flutter run            # на підключеному пристрої або емуляторі
flutter run -d chrome  # у браузері
```

Перевірка:

```
flutter analyze
flutter test
flutter test --coverage
```

`flutter analyze` - без зауважень, `flutter test` - 31 тест, усі проходять. Покриття рядків за `lcov` - 91,8 % (425 з 463). Найменше в `shimmer.dart` і `home_screen.dart`: там багато гілок, які зав'язані на таймери та слайдер.

Web-збірка: `flutter build web` проходить (перевірила локально).

На моїй версії Flutter `package:flutter/material.dart` вже позначений застарілим, тому всюди імпортую `package:material_ui/material_ui.dart` (залежність у `pubspec.yaml`).

## Деплой

У `.github/workflows/pages.yml` налаштована збірка й публікація web-версії на GitHub Pages при пуші в `main`. Щоб воно запрацювало, у репозиторії треба ввімкнути Settings - Pages - Source: GitHub Actions. Жива версія: https://yuliaforweb.github.io/flutter-widgets-kobzeva/

## Відео і APK

Демо-запис (2-3 хв, web-збірка в браузері: віджети, лічильник, товари й обране, профіль) і готовий APK у git не лежать, бо файли великі. Вони додаються у Classroom окремим файлом разом із посиланням на репозиторій. APK збирається командою `flutter build apk --release`, результат лежить у `build/app/outputs/flutter-apk/app-release.apk`.

## Скріншоти

Знімки зі збірки для web у вузькому вікні.

- [Вкладка «Віджети»](docs/screenshots/01-widgets-top.png)
- [Лічильник](docs/screenshots/02-counter.png)
- [Список товарів](docs/screenshots/03-products.png)
- [Товари з обраним](docs/screenshots/04-products-favorites.png)
- [Профіль і обрані товари](docs/screenshots/05-profile-favorites.png)

## Труднощі

- Клас `WidgetsApp` збігається з назвою з самого Flutter, і тест не компілювався (`ambiguous_import`). Перейменувала в `ShopApp`.
- `Dismissible` за замовчуванням прибирає елемент зі списку. Мені треба було лише перемкнути обране, тому `confirmDismiss` повертає `false`, і картка просто повертається на місце.
- Для shimmer не хотіла брати пакет, тож зробила на `ShaderMask` з градієнтом, який зсувається за `AnimationController`.

## Що ще не зроблено

- Посилання на Figma-дизайн-систему (потрібен мій акаунт у Figma, поки не створювала).
- Публічне посилання на Miro/Draw.io: сама діаграма є в репозиторії (`docs/architecture.drawio`), але публічного посилання на неї в хмарі немає.
- Публічне посилання на відео (YouTube/Vimeo): відео додаю у Classroom файлом.

## Декларація використання ШІ

Під час роботи користувалася ШІ (Claude): для налагодження коду і як довідником.
