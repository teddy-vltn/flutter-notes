import 'package:blog/cubit/Note.cubit.dart';
import 'package:blog/models/Note.model.dart';
import 'package:blog/ui/list/NoteListView.dart';
import 'package:blog/utils/quill_text_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NoteSearchDelegate extends SearchDelegate<String> {
  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: NoteListView(
        query: query,
      ),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return const Center(
        child: Text('Type to search notes'),
      );
    }

    final String lowerQuery = query.toLowerCase();
    return BlocBuilder<NoteCubit, List<Note>>(
      builder: (context, notes) {
        final List<Note> suggestions = notes.reversed.where((note) {
          final String plainBody =
              QuillTextHelper.extractPlainText(note.content).toLowerCase();
          return note.title.toLowerCase().contains(lowerQuery) ||
              note.description.toLowerCase().contains(lowerQuery) ||
              plainBody.contains(lowerQuery);
        }).toList();

        if (suggestions.isEmpty) {
          return const Center(
            child: Text('No matching note suggestions'),
          );
        }

        return ListView.builder(
          itemCount: suggestions.length,
          itemBuilder: (context, index) {
            final Note note = suggestions[index];
            return ListTile(
              leading: const Icon(Icons.note_outlined),
              title: Text(note.title),
              subtitle: note.description.isNotEmpty
                  ? Text(
                      note.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )
                  : null,
              onTap: () {
                query = note.title;
                showResults(context);
              },
            );
          },
        );
      },
    );
  }
}
