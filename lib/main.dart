import 'package:flutter/material.dart';
import 'data/database_manager.dart';
import 'modele/redacteur.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseManager.instance.database;
  runApp(const MonApplication());
}

class MonApplication extends StatelessWidget {
  const MonApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Magazine Infos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.pink,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.pink,
          foregroundColor: Colors.white,
        ),
      ),
      home: const RedacteurInterface(),
    );
  }
}

class RedacteurInterface extends StatefulWidget {
  const RedacteurInterface({super.key});
  @override
  State<RedacteurInterface> createState() => _RedacteurInterfaceState();
}

class _RedacteurInterfaceState extends State<RedacteurInterface> {
  final _nomCtrl = TextEditingController();
  final _prenomCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  List<Redacteur> _redacteurs = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async => setState(() {}); // petite latence visuelle
  Future<void> _loadRedacteurs() async {
    final data = await DatabaseManager.instance.getAllRedacteurs();
    setState(() => _redacteurs = data);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadRedacteurs();
  }

  void _clear() {
    _nomCtrl.clear();
    _prenomCtrl.clear();
    _emailCtrl.clear();
  }

  Future<void> _add() async {
    if (!_formKey.currentState!.validate()) return;
    await DatabaseManager.instance.insertRedacteur(
      Redacteur(
        nom: _nomCtrl.text.trim(),
        prenom: _prenomCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
      ),
    );
    _clear();
    await _loadRedacteurs();
    if (mounted)
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Rédacteur ajouté')));
  }

  Future<void> _edit(Redacteur r) async {
    final nom = TextEditingController(text: r.nom);
    final prenom = TextEditingController(text: r.prenom);
    final email = TextEditingController(text: r.email);

    final updated = await showDialog<Redacteur>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Modifier Rédacteur'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nom,
              decoration: const InputDecoration(labelText: 'Nouveau Nom'),
            ),
            TextField(
              controller: prenom,
              decoration: const InputDecoration(labelText: 'Nouveau Prénom'),
            ),
            TextField(
              controller: email,
              decoration: const InputDecoration(labelText: 'Nouvel Email'),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              final e = email.text.trim();
              final ok = RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(e);
              if (nom.text.trim().isEmpty || prenom.text.trim().isEmpty || !ok)
                return;
              Navigator.pop(
                ctx,
                Redacteur(
                  id: r.id,
                  nom: nom.text.trim(),
                  prenom: prenom.text.trim(),
                  email: e,
                ),
              );
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (updated != null) {
      await DatabaseManager.instance.updateRedacteur(updated);
      await _loadRedacteurs();
    }
  }

  Future<void> _remove(Redacteur r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Supprimer ${r.nom} ${r.prenom} ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await DatabaseManager.instance.deleteRedacteur(r.id!);
      await _loadRedacteurs();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des rédacteurs'),
        actions: const [Icon(Icons.search)],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nomCtrl,
                      decoration: const InputDecoration(labelText: 'Nom'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Nom requis' : null,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _prenomCtrl,
                      decoration: const InputDecoration(labelText: 'Prénom'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Prénom requis'
                          : null,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _emailCtrl,
                      decoration: const InputDecoration(labelText: 'Email'),
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        final s = v?.trim() ?? '';
                        return RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(s)
                            ? null
                            : 'Email invalide';
                      },
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.add),
                        label: const Text('Ajouter un Rédacteur'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.pink,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: _add,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Divider(),
              const SizedBox(height: 6),
              if (_redacteurs.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text('Aucun rédacteur enregistré')),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _redacteurs.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final r = _redacteurs[i];
                    return ListTile(
                      title: Text('${r.nom} ${r.prenom}'),
                      subtitle: Text(r.email),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.grey),
                            onPressed: () => _edit(r),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.grey),
                            onPressed: () => _remove(r),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    _prenomCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }
}
