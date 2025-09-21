import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mycontaxa/pages/models/contact.dart';
import 'package:mycontaxa/pages/widgets/contact_item.dart';
import 'package:mycontaxa/pages/addeditcontact.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  List<Contact> _favorites = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    fetchFavorites();
  }

  Future<void> fetchFavorites() async {
    setState(() => _loading = true);
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    if (user == null) {
      setState(() => _loading = false);
      return;
    }

    try {
      final data =
          await supabase
                  .from('contacts')
                  .select()
                  .eq('user_id', user.id)
                  .eq('is_favorite', true)
              as List<dynamic>;

      final list = data
          .map((e) => Contact.fromMap(Map<String, dynamic>.from(e)))
          .toList();

      setState(() {
        _favorites = list;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Load failed: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> toggleFavorite(Contact c) async {
    final supabase = Supabase.instance.client;
    try {
      await supabase
          .from('contacts')
          .update({'is_favorite': !(c.isFavorite ?? false)})
          .eq('id', c.id)
          .eq('user_id', Supabase.instance.client.auth.currentUser!.id);

      fetchFavorites();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Update failed: $e')));
    }
  }

  void _openEdit(Contact c) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AddEditContactPage(contact: c)),
    );
    if (result == true) fetchFavorites();
  }

  Future<void> _deleteContact(Contact c) async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete contact?'),
        content: Text('Delete ${c.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await supabase
          .from('contacts')
          .delete()
          .eq('id', c.id)
          .eq('user_id', user!.id);

      fetchFavorites();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Delete failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 62, 198, 196),
      appBar: AppBar(title: const Text('Favorites')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _favorites.isEmpty
          ? const Center(child: Text('No favorite contacts yet'))
          : ListView.builder(
              itemCount: _favorites.length,
              itemBuilder: (_, i) {
                final c = _favorites[i];
                return ContactItem(
                  contact: c,
                  onEdit: _openEdit,
                  onDelete: _deleteContact,
                  onFavoriteToggle: () => toggleFavorite(c),
                );
              },
            ),
    );
  }
}
