import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mycontaxa/pages/models/contact.dart';
import 'package:mycontaxa/pages/widgets/contact_item.dart';
import 'package:mycontaxa/pages/addeditcontact.dart';
import 'package:mycontaxa/pages/profile_panel.dart';
import 'favorite_page.dart';

enum SortOption { recent, nameAZ }

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  List<Contact> _contacts = [];
  List<Contact> _filteredContacts = [];
  bool _loading = false;
  SortOption _sort = SortOption.recent;

  final TextEditingController _searchController = TextEditingController();
  bool _showSearch = false;
  bool _showProfilePanel = false;

  @override
  void initState() {
    super.initState();
    fetchContacts();
    _searchController.addListener(_filterContacts);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> fetchContacts() async {
    setState(() => _loading = true);
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    if (user == null) {
      setState(() => _loading = false);
      return;
    }

    try {
      final sortField = _sort == SortOption.nameAZ ? 'name' : 'created_at';
      final ascending = _sort == SortOption.nameAZ;

      final data =
          await supabase
                  .from('contacts')
                  .select()
                  .eq('user_id', user.id)
                  .order(sortField, ascending: ascending)
              as List<dynamic>;

      final list = data
          .map((e) => Contact.fromMap(Map<String, dynamic>.from(e)))
          .toList();

      setState(() {
        _contacts = list;
        _filteredContacts = list;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Load failed: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  void _filterContacts() {
    final query = _searchController.text.toLowerCase();
    if (query.isEmpty) {
      setState(() {
        _filteredContacts = List.from(_contacts);
      });
    } else {
      setState(() {
        _filteredContacts = _contacts.where((c) {
          final name = c.name.toLowerCase();
          final phone = (c.phone ?? '').toLowerCase();
          final email = (c.email ?? '').toLowerCase();
          return name.contains(query) ||
              phone.contains(query) ||
              email.contains(query);
        }).toList();
      });
    }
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
      await fetchContacts();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Delete failed: $e')));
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
      fetchContacts();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Update failed: $e')));
    }
  }

  void _openAdd() async {
    final result = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const AddEditContactPage()));
    if (result == true) fetchContacts();
  }

  void _openEdit(Contact c) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AddEditContactPage(contact: c)),
    );
    if (result == true) fetchContacts();
  }

  void _toggleProfilePanel() {
    setState(() {
      _showProfilePanel = !_showProfilePanel;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 62, 198, 196),
      appBar: AppBar(
        title: const Text('My Contacts'),
        actions: [
          // sort
          PopupMenuButton<SortOption>(
            onSelected: (s) {
              setState(() => _sort = s);
              fetchContacts();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: SortOption.recent,
                child: Text('Recently added'),
              ),
              PopupMenuItem(
                value: SortOption.nameAZ,
                child: Text('Name A → Z'),
              ),
            ],
            icon: const Icon(Icons.sort),
          ),
          // search
          IconButton(
            icon: Icon(_showSearch ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) {
                  _searchController.clear();
                  _filteredContacts = List.from(_contacts);
                }
              });
            },
          ),
          // favorite page
          IconButton(
            icon: const Icon(Icons.star),
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const FavoritePage()));
            },
          ),
          // profile
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: _toggleProfilePanel,
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              if (_showSearch)
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: 'Search your contacts',
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: const BorderSide(
                          color: Color.fromARGB(255, 38, 38, 38),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: const BorderSide(
                          color: Color.fromARGB(255, 31, 6, 75),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: fetchContacts,
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _filteredContacts.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 200),
                            Center(child: Text('No contacts yet')),
                          ],
                        )
                      : ListView.builder(
                          itemCount: _filteredContacts.length,
                          itemBuilder: (_, i) {
                            final c = _filteredContacts[i];
                            return ContactItem(
                              contact: c,
                              onEdit: _openEdit,
                              onDelete: _deleteContact,
                              onFavoriteToggle: () => toggleFavorite(c),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
          if (_showProfilePanel)
            GestureDetector(
              onTap: _toggleProfilePanel,
              child: Container(color: Colors.black54),
            ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            top: 0,
            bottom: 0,
            right: _showProfilePanel
                ? 0
                : -MediaQuery.of(context).size.width * 0.75,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.75,
              height: double.infinity,
              child: const ProfilePanel(),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAdd,
        child: const Icon(Icons.add),
      ),
    );
  }
}
