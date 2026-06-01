import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_data_provider.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/macro_chart.dart';
import '../scanner/food_scanner_screen.dart';
import '../grocery/grocery_screen.dart';

class DashboardTab extends StatelessWidget {
  final VoidCallback onViewPlan;
  const DashboardTab({super.key, required this.onViewPlan});

  @override
  Widget build(BuildContext context) {
    final userData = Provider.of<UserDataProvider>(context);
    final calsLeft = userData.goalCalories - userData.eatenCalories;
    final calsPercent = userData.eatenCalories / userData.goalCalories;
    
    final budgetLeft = userData.dailyBudget - userData.spentBudget;
    final budgetPercent = userData.spentBudget / userData.dailyBudget;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {},
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Daily Goal Ring
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ProgressRing(
                      title: calsLeft > 0 ? '$calsLeft' : '0',
                      subtitle: 'kcal left',
                      percent: calsPercent,
                      progressColor: Theme.of(context).primaryColor,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Goal: ${userData.goalCalories} kcal', style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text('Eaten: ${userData.eatenCalories} kcal', style: const TextStyle(color: Colors.grey)),
                        const SizedBox(height: 4),
                        const Text('Burned: 0 kcal', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Macros and Budget Row
            Row(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Text('Macros', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 16),
                          MacroChart(
                            protein: userData.eatenProtein.toDouble() > 0 ? userData.eatenProtein.toDouble() : 1, 
                            carbs: userData.eatenCarbs.toDouble() > 0 ? userData.eatenCarbs.toDouble() : 1, 
                            fats: userData.eatenFats.toDouble() > 0 ? userData.eatenFats.toDouble() : 1
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: const [
                              Icon(Icons.circle, color: Colors.redAccent, size: 12),
                              Text('Pro'),
                              Icon(Icons.circle, color: Colors.blueAccent, size: 12),
                              Text('Carb'),
                              Icon(Icons.circle, color: Colors.orangeAccent, size: 12),
                              Text('Fat'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Budget', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 16),
                          ProgressRing(
                            title: '₹${budgetLeft.toInt()}',
                            subtitle: 'left of ₹${userData.dailyBudget.toInt()}',
                            percent: budgetPercent,
                            progressColor: Colors.amber,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: onViewPlan,
                            child: const Text('View Plan'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Actions
            Card(
              child: ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.blueAccent),
                title: const Text('Scan Food'),
                subtitle: const Text('AI calorie & price detection'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const FoodScannerScreen()));
                },
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.restaurant_menu, color: Colors.green),
                title: const Text('Buy Today\'s Diet'),
                subtitle: const Text('Cheapest grocery options'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const GroceryScreen()));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
