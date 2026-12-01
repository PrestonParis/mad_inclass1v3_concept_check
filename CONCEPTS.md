# In-Class 1 v3 Concept Notes

Preston Paris. These notes go through my own In-Class 01b `lib/main.dart`.

## 1. Widget Tree

My app's real tree (not the simplified one on the Concepts page):

```
MyApp (StatelessWidget)
└─ MaterialApp (restorationScopeId: 'app')
   └─ DefaultTabController (length: tabNames.length)
      └─ _TabsNonScrollableDemo (StatefulWidget)
         └─ Scaffold
            ├─ appBar: AppBar (title: 'Tabs Demo')
            │  └─ bottom: TabBar (controller: _tabController)
            │     └─ Tab x4 (text + icon, built with a for loop over tabNames)
            ├─ body: TabBarView (controller: _tabController)
            │  ├─ Container (lightBlue) → Center → Column → Text, Text, ElevatedButton → AlertDialog
            │  ├─ Container (purple) → SingleChildScrollView → Column
            │  │     ├─ Row → Column → Image.asset / Column → Image.network
            │  │     └─ TextField
            │  ├─ Container (orange) → Center → ElevatedButton → SnackBar
            │  └─ Container (green) → ListView → Card x6 → ListTile
            └─ bottomNavigationBar: BottomAppBar → Padding → Text
```

The deepest branches go 10+ levels (e.g. MaterialApp → … → ListView → Card → ListTile → Text).

- `TabBar` holds only the clickable **labels**.
- `TabBarView` holds the tab **content**. It is the direct parent of the four `Container`s.
- The number of tabs is owned by the `tabNames` const list at the top of the file. Both the `DefaultTabController` and my `TabController` take their `length` from it.

## 2. Stateless vs. Stateful

| Widget | Type | Why |
|---|---|---|
| `MyApp` | Stateless | Only wires `MaterialApp` + `DefaultTabController` together. It never changes after it is built. |
| `_TabsNonScrollableDemo` / `__TabsNonScrollableDemoState` | Stateful | Owns `_tabController` and `tabIndex` and has to remember the selected tab across rebuilds. |
| `Text`, `Card`, `ListTile`, `Image` | Stateless | Draw whatever they're given. |
| `TextField` | Stateful (inside Flutter) | Keeps the typed text and cursor in its own internal state. |

The **widget vs. State split**: `_TabsNonScrollableDemo` is the cheap, immutable blueprint. `__TabsNonScrollableDemoState` is the long-lived memory. Flutter can recreate the blueprint on every rebuild and keep the same State object, which is why `_tabController` has to live on the State class.

## 3. Controllers & Lifecycle

- `initState()` runs once, before the first `build()`. That's where I create `TabController(length: tabNames.length, vsync: this)` and attach the listener.
- `vsync: this` works because of `SingleTickerProviderStateMixin`.
- `dispose()` mirrors `initState()`. It disposes `_tabController` and `tabIndex`, then calls `super.dispose()` last.
- If cleanup is skipped, the controller's animation ticker and listener closure keep a reference to the State. So the State, its context, and the whole subtree can't be garbage collected: a memory leak.

## 4. Declarative UI

`build()` is basically `UI = f(state)`. I never "find the button and change its color." I describe the whole tree for the current state, and `setState()` tells Flutter to call `build()` again and diff the result.

The imperative version would be like `document.getElementById('label').textContent = 'Clicked!'` in JavaScript. Every change becomes a manual step that has to stay in sync with every other step.

## 5. main.dart layer map

| Layer | Where in my file | Concept |
|---|---|---|
| 1 · Entry point | `main()` → `runApp(MyApp())` | Root of the tree |
| 2 · App shell | `MyApp.build` → `MaterialApp` → `DefaultTabController` | Stateless shell. `length: 3` became `tabNames.length` |
| 3 · Widget/State split | `_TabsNonScrollableDemo` / `__TabsNonScrollableDemoState` | Blueprint vs. memory |
| 4 · Mixins & fields | `SingleTickerProviderStateMixin, RestorationMixin`, `_tabController`, `tabIndex` | vsync + restoration |
| 5 · Restoration | `restorationId`, `restoreState()` | Survive the OS killing the app |
| 6 · Setup/teardown | `initState()` / `dispose()` | Lifecycle |
| 7 · Declarative build | `build()` | Where all my 01b work lives |

The two `// TODO hint` comments in the starter code point at the Part B tasks in 01b:

1. "define the tab names here" → grow the `tabs` list from 3 to 4 names. I moved it to the top-level `tabNames` const.
2. "give each tab its own widget here" → replace each `Center(child: Text(tab))` placeholder with real content:
   - Tab 1: styled text + AlertDialog
   - Tab 2: images + TextField
   - Tab 3: button + SnackBar
   - Tab 4: ListView of Cards

The `bottomNavigationBar: BottomAppBar` was also added in Layer 7.
