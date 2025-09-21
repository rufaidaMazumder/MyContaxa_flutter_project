import 'package:flutter/material.dart';
import '../models/contact.dart';

typedef OnEdit = void Function(Contact contact);
typedef OnDelete = void Function(Contact contact);
typedef OnFavoriteToggle = void Function();

class ContactItem extends StatelessWidget {
  final Contact contact;
  final OnEdit onEdit;
  final OnDelete onDelete;
  final OnFavoriteToggle? onFavoriteToggle;

  const ContactItem({
    super.key,
    required this.contact,
    required this.onEdit,
    required this.onDelete,
    this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Name
            Text(
              contact.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),

            // Phone, Email, Note
            if (contact.phone != null && contact.phone!.isNotEmpty)
              Text('Phone: ${contact.phone}'),
            if (contact.email != null && contact.email!.isNotEmpty)
              Text('Email: ${contact.email}'),
            if (contact.note != null && contact.note!.isNotEmpty)
              Text('Note: ${contact.note}'),

            const SizedBox(height: 6),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                //star
                IconButton(
                  icon: Icon(
                    contact.isFavorite == true ? Icons.star : Icons.star_border,
                    color: Colors.yellow[700],
                  ),
                  onPressed: onFavoriteToggle,
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => onEdit(contact),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => onDelete(contact),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
