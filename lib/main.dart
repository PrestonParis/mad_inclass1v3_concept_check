import 'package:flutter/material.dart';

// Tab names live in one place. Both tab controllers read their length
// from this list, so adding a tab only means adding a name here and a
// matching child in the TabBarView.
const List<String> tabNames = ['Text', 'Image', 'Button', 'List'];
const List<IconData> tabIcons = [
  Icons.text_fields,
  Icons.image,
  Icons.touch_app,
  Icons.list,
];

// Layer 1 · Entry point: runApp() makes MyApp the root of the widget tree.
void main() {
  runApp(MyApp());
}

// Layer 2 · App shell: stateless, it only wires MaterialApp (theming and
// navigation) to DefaultTabController. Starter length: 3 became tabNames.length.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'In-Class 01 Tabs',
      debugShowCheckedModeBanner: false,
      restorationScopeId: 'app',
      home: DefaultTabController(
        length: tabNames.length,
        child: _TabsNonScrollableDemo(),
      ),
    );
  }
}

// Layer 3 · Widget vs. State split: this class is the immutable blueprint;
// the State class below is the long-lived memory that survives rebuilds.
class _TabsNonScrollableDemo extends StatefulWidget {
  @override
  __TabsNonScrollableDemoState createState() => __TabsNonScrollableDemoState();
}

class __TabsNonScrollableDemoState extends State<_TabsNonScrollableDemo>
    with SingleTickerProviderStateMixin, RestorationMixin {
  // Layer 4 · Mixins & fields: the ticker mixin supplies vsync for the
  // controller's animation; RestorationMixin + RestorableInt remember the
  // selected tab if the OS kills the app in the background.
  late TabController _tabController;

  final RestorableInt tabIndex = RestorableInt(0);

  // Layer 5 · Restoration lifecycle: restorationId is the key for the saved
  // data; restoreState() re-registers tabIndex and syncs it onto the controller.
  // On first launch tabIndex is just its default, RestorableInt(0).
  @override
  String get restorationId => 'tab_non_scrollable_demo';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(tabIndex, 'tab_index');
    _tabController.index = tabIndex.value;
  }

  // Layer 6 · Setup & teardown: initState() runs once before the first build,
  // so it creates the controller; dispose() releases everything initState made.
  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      initialIndex: 0,
      length: tabNames.length,
      vsync: this,
    );
    _tabController.addListener(() {
      setState(() {
        tabIndex.value = _tabController.index;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    tabIndex.dispose();
    super.dispose();
  }

  // Layer 7 · Declarative build: UI = f(state). Everything from In-Class 01b
  // (4 tabs, per-tab colors, dialog, images, input, snackbar, cards, bottom
  // bar) is described here and rebuilt whenever setState() runs.
  @override
  Widget build(BuildContext context) {
    final tabs = tabNames;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        title: Text('Tabs Demo'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: false,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.amber,
          indicatorWeight: 4,
          tabs: [
            for (var i = 0; i < tabs.length; i++)
              Tab(text: tabs[i], icon: Icon(tabIcons[i])),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: styled text + AlertDialog
          Container(
            color: Colors.lightBlue[50],
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Welcome to ${tabs[0]}',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[900],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'My first multi-tab Flutter app',
                    style: TextStyle(
                      fontSize: 16,
                      fontStyle: FontStyle.italic,
                      color: Colors.blueGrey[700],
                    ),
                  ),
                  SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text('Hello!'),
                        content: Text('This is an alert dialog in Tab 1.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: Text('OK'),
                          ),
                        ],
                      ),
                    ),
                    child: Text('Show Alert'),
                  ),
                ],
              ),
            ),
          ),

          // Tab 2: bundled asset + network image + text input
          Container(
            color: Colors.purple[50],
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          Image.asset(
                            'assets/images/campus.png',
                            width: 140,
                            height: 140,
                          ),
                          SizedBox(height: 4),
                          Text('Image.asset'),
                        ],
                      ),
                      Column(
                        children: [
                          Image.network(
                            'https://picsum.photos/id/1011/300/300',
                            width: 140,
                            height: 140,
                            errorBuilder: (context, error, stack) => SizedBox(
                              width: 140,
                              height: 140,
                              child: Icon(Icons.broken_image, size: 48),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text('Image.network'),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  TextField(
                    decoration: InputDecoration(
                      labelText: 'Your name',
                      hintText: 'Type something...',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Tab 3: button + SnackBar
          Container(
            color: Colors.orange[50],
            child: Center(
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Button pressed in ${tabs[2]} tab!'),
                    ),
                  );
                },
                child: Text('Click me'),
              ),
            ),
          ),

          // Tab 4: ListView of Cards
          Container(
            color: Colors.green[50],
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                for (var i = 1; i <= 6; i++)
                  Card(
                    elevation: 4,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: Icon(Icons.flutter_dash, color: Colors.blue),
                      title: Text('Item $i'),
                      subtitle: Text('Details displayed inside a Card'),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.blue[800],
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            'In-Class 01 · My First Tabs App',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }
}
