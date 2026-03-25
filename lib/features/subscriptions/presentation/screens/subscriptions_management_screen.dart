import 'package:flutter/material.dart';
import 'plans_tab.dart';
import 'plugins_tab.dart';

class SubscriptionsManagementScreen extends StatelessWidget {
  const SubscriptionsManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: const Text('Subscriptions Management', style: TextStyle(color: Colors.black87)),
          backgroundColor: Colors.white,
          elevation: 1,
          bottom: const TabBar(
            labelColor: Colors.blueAccent,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.blueAccent,
            tabs: [
              Tab(icon: Icon(Icons.list_alt), text: 'Plans'),
              Tab(icon: Icon(Icons.extension), text: 'Plugins'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            PlansTab(),
            PluginsTab(),
          ],
        ),
      ),
    );
  }
}
