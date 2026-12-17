# Архітектура

## Шари

```mermaid
flowchart TD
    main["main.dart: ShopApp"] --> scope["AppScope (InheritedNotifier)"]
    scope --> state["AppState (ChangeNotifier)"]
    scope --> app["MaterialApp + AppThemes"]
    app --> home["HomeScreen + NavigationBar"]
    home --> showcase["ShowcaseTab"]
    home --> products["ProductsScreen"]
    home --> profile["ProfileScreen"]
    showcase --> w1["ProfileWidget"]
    showcase --> w2["CustomButton"]
    showcase --> w3["AnimatedCounter"]
    products --> w4["ProductCard"]
    products --> sk["ProductCardSkeleton + Shimmer"]
    profile --> w1
    profile --> w2
    state --> m1["User"]
    state --> m2["Product"]
```

## Потік стану: додати в обране

```mermaid
sequenceDiagram
    participant U as Користувач
    participant C as ProductCard
    participant S as ProductsScreen
    participant A as AppState
    participant P as ProfileScreen
    U->>C: свайп або тап на сердечку
    C->>S: onFavoriteToggle()
    S->>A: toggleFavorite(product)
    A->>A: нова копія списку _favoriteProducts
    A-->>S: notifyListeners()
    A-->>P: notifyListeners()
    S->>C: перебудова з isFavorite = true
    P->>P: "Обране (N)" оновлюється
```

## Потік стану: кошик

```mermaid
flowchart LR
    tap["тап на кошику"] --> add["AppState.addToCart"]
    add --> full{"кошик < 20?"}
    full -- так --> inc["cartItemsCount++"] --> notify["notifyListeners"] --> badge["бейдж у AppBar"]
    full -- ні --> false["return false"] --> snack["SnackBar «Кошик повний»"]
```

## Дерево віджетів

```
ShopApp
└─ AppScope
   └─ MaterialApp
      └─ HomeScreen
         ├─ AppBar (Badge з кількістю в кошику)
         ├─ IndexedStack
         │  ├─ ShowcaseTab: ProfileWidget, SegmentedButton, CustomButton, AnimatedCounter
         │  ├─ ProductsScreen: FutureBuilder -> ProductCardSkeleton | ListView(ProductCard)
         │  └─ ProfileScreen: ProfileWidget, форма редагування, список обраного
         └─ NavigationBar
```

## Контракт "API" (мокований)

Справжнього сервера немає, дані лежать у `lib/utils/constants.dart`. Форма, у якій вони описані:

| Сутність | Поля |
|---|---|
| User | `id: String`, `name: String`, `email: String` |
| Product | `id: String`, `title: String`, `description: String`, `price: double`, `emoji: String` |

`ProductsScreen._load()` імітує `GET /products` із затримкою 1,5 с і повертає `List<Product>`. Якщо сервер з'явиться, міняти треба лише цей метод.

## Рішення, які варто пояснити

- **InheritedNotifier замість пакета provider.** Завдання не забороняє пакети, але для трьох полів стану вистачає свого `AppScope`, а залежностей менше.
- **Immutable-оновлення.** `_favoriteProducts` ніколи не змінюється через `add/remove`, а підміняється новим списком.
- **Свайп не видаляє картку.** `Dismissible.confirmDismiss` повертає `false`, тому картка пружинить назад, а обране перемикається.
- **Емодзі замість картинок.** Застосунок не залежить від мережі, і тести не чекають завантаження зображень.
