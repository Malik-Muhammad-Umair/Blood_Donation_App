
import 'package:flutter/material.dart';

class Practice extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // title: 'SliverAppBar Demo3',
      // theme: ThemeData(primarySwatch: Colors.blue),
      home: SliverExample(),
    );
  }
}

class SliverExample extends StatefulWidget {
  @override
  State<SliverExample> createState() => _SliverExampleState();
}

class _SliverExampleState extends State<SliverExample> {

  bool isGrid = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[

          SliverAppBar(
            pinned: true,
            expandedHeight: 200.0,
            // title: Text('SliverAppBar Demo1'),

            actions: [
              IconButton(
                onPressed: () {
                  setState(() {
                    isGrid = !isGrid;
                  });
                },
                icon: Icon(
                  isGrid ? Icons.list : Icons.grid_view,
                ),
              ),
            ],

            flexibleSpace: FlexibleSpaceBar(
              title: Text('Welcome Umair'),
            ),
          ),

          isGrid ? SliverGrid(
            delegate: SliverChildBuilderDelegate(
                  (context, index) {
                return Card(
                  child: Center(
                    child: Text('Item123 $index'),
                  ),
                );
              },
              childCount: 20,
            ),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
            ),
          )
              : SliverList(
            delegate: SliverChildBuilderDelegate(
                  (context, index) {
                return Card(
                  child: ListTile(
                    title: Text('Item $index'),
                  ),
                );
              },
              childCount: 20,
            ),
          ),

        ],
      ),
    );
  }
}
