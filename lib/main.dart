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

void main() {
  runApp(MyApp());
}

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

class _TabsNonScrollableDemo extends StatefulWidget {
  @override
  __TabsNonScrollableDemoState createState() => __TabsNonScrollableDemoState();
}

class __TabsNonScrollableDemoState extends State<_TabsNonScrollableDemo>
    with SingleTickerProviderStateMixin, RestorationMixin {
  late TabController _tabController;

  final RestorableInt tabIndex = RestorableInt(0);

  @override
  String get restorationId => 'tab_non_scrollable_demo';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(tabIndex, 'tab_index');
    _tabController.index = tabIndex.value;
  }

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
