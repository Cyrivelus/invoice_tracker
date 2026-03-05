import 'package:flutter/material.dart';
// On importe notre écran principal que nous avons créé dans le dossier screens
import 'screens/home_screen.dart';

void main() {
  // Lancement officiel de l'application
  runApp(const FactorFlowApp());
}

class FactorFlowApp extends StatelessWidget {
  const FactorFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FactorFlow Invoice Tracker',
      debugShowCheckedModeBanner: false, // Enlever la petite bannière "Debug" en haut à droite
      
      // Configuration du thème (Couleurs SCE / FactorFlow)
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true, // Utilisation du dernier design Google (Material 3)
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blueAccent,
          foregroundColor: Colors.white,
          elevation: 2,
        ),
      ),

      // Définition de l'écran de démarrage
      home: HomeScreen(), 
    );
  }
}