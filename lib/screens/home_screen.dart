import 'package:flutter/material.dart';
import 'dart:convert'; // Indispensable pour JSON
import 'package:flutter/services.dart'; // Pour charger le fichier assets
import '../models/invoice.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // 1. Liste dynamique qui contiendra nos factures
  List<Invoice> _invoices = [];
  bool _isLoading = true; // Indicateur de chargement

  final _nameController = TextEditingController();
  final _amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadInvoices(); // On charge les données dès l'ouverture de l'app
  }

  // --- FONCTION COEUR : CHARGEMENT DU JSON ---
  Future<void> _loadInvoices() async {
    try {
      // Lecture du fichier physique
      final String response = await rootBundle.loadString('assets/data/mock_data.json');
      final List<dynamic> data = json.decode(response);
      
      setState(() {
        _invoices = data.map((jsonItem) => Invoice(
          id: jsonItem['id'],
          clientName: jsonItem['clientName'],
          amount: (jsonItem['amount'] as num).toDouble(),
          date: DateTime.parse(jsonItem['date']),
        )).toList();
        _isLoading = false;
      });
    } catch (e) {
      print("Erreur de chargement JSON: $e");
      setState(() => _isLoading = false);
    }
  }

  double get _totalAmount => _invoices.fold(0, (sum, item) => sum + item.amount);

  // --- VOTRE LOGIQUE D'AJOUT (CONSERVÉE) ---
  void _addInvoice() {
    final name = _nameController.text;
    final amount = double.tryParse(_amountController.text) ?? 0;

    if (name.isEmpty || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir les champs correctement !')),
      );
      return;
    }

    setState(() {
      _invoices.add(Invoice(
        id: 'INV-${DateTime.now().millisecondsSinceEpoch}',
        clientName: name,
        amount: amount,
        date: DateTime.now(),
      ));
    });

    _nameController.clear();
    _amountController.clear();
    FocusScope.of(context).unfocus(); // Ferme le clavier
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FactorFlow - Invoice Tracker'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadInvoices)
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) // Spinner pendant le chargement
        : Column(
            children: [
              // BANNIÈRE RÉCAPITULATIVE
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Colors.blueAccent,
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(20), bottomRight: Radius.circular(20))
                ),
                width: double.infinity,
                child: Column(
                  children: [
                    const Text('TOTAL DES FACTURES', style: TextStyle(color: Colors.white70)),
                    Text('${_totalAmount.toStringAsFixed(0)} FCFA', 
                         style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              
              // FORMULAIRE (LA PARTIE QUE VOUS VOULEZ GARDER)
              Padding(
                padding: const EdgeInsets.all(15),
                child: Row(
                  children: [
                    Expanded(child: TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Client'))),
                    const SizedBox(width: 10),
                    Expanded(child: TextField(controller: _amountController, decoration: const InputDecoration(labelText: 'Montant'), keyboardType: TextInputType.number)),
                    IconButton(icon: const Icon(Icons.add_circle, color: Colors.green, size: 45), onPressed: _addInvoice),
                  ],
                ),
              ),

              // LISTE DYNAMIQUE
              Expanded(
                child: _invoices.isEmpty 
                  ? const Center(child: Text("Aucune facture trouvée."))
                  : ListView.builder(
                      itemCount: _invoices.length,
                      itemBuilder: (ctx, index) {
                        final inv = _invoices[index];
                        return Card(
                          elevation: 3,
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: ListTile(
                            leading: const CircleAvatar(backgroundColor: Colors.blue, child: Icon(Icons.receipt_long, color: Colors.white)),
                            title: Text(inv.clientName, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text("${inv.date.day}/${inv.date.month}/${inv.date.year}"),
                            trailing: Text('${inv.amount.toInt()} FCFA', style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                          ),
                        );
                      },
                    ),
              ),
            ],
          ),
    );
  }
}