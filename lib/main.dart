import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'services/simulation_store.dart';
import 'widgets/design.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MortgageApp());
}

class MortgageApp extends StatelessWidget {
  const MortgageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SimulationStore()..load(),
      child: MaterialApp(
        title: 'Simulasi KPR',
        debugShowCheckedModeBanner: false,
        theme: mortgageTheme(Brightness.light),
        darkTheme: mortgageTheme(Brightness.dark),
        home: const HomeScreen(),
      ),
    );
  }
}
