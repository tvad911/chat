import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:client/data/repositories/contact_repository.dart';

// ─── Events ──────────────────────────────────────

abstract class ContactEvent extends Equatable {
  const ContactEvent();
  @override
  List<Object?> get props => [];
}

class LoadContacts extends ContactEvent {
  const LoadContacts();
}

class SearchContacts extends ContactEvent {
  final String query;
  const SearchContacts({required this.query});
  @override
  List<Object?> get props => [query];
}

class AddContact extends ContactEvent {
  final String username;
  const AddContact({required this.username});
  @override
  List<Object?> get props => [username];
}

class RemoveContact extends ContactEvent {
  final String contactId;
  const RemoveContact({required this.contactId});
  @override
  List<Object?> get props => [contactId];
}

class UpdatePresence extends ContactEvent {
  final String userId;
  final bool isOnline;
  const UpdatePresence({required this.userId, required this.isOnline});
  @override
  List<Object?> get props => [userId, isOnline];
}

// ─── States ──────────────────────────────────────

abstract class ContactState extends Equatable {
  const ContactState();
  @override
  List<Object?> get props => [];
}

class ContactInitial extends ContactState {}

class ContactLoading extends ContactState {}

class ContactLoaded extends ContactState {
  final List<Contact> contacts;
  final String searchQuery;
  final int onlineCount;

  const ContactLoaded({
    required this.contacts,
    this.searchQuery = '',
    this.onlineCount = 0,
  });

  /// Returns contacts filtered by search query.
  List<Contact> get filteredContacts {
    if (searchQuery.isEmpty) return contacts;
    final q = searchQuery.toLowerCase();
    return contacts
        .where((c) =>
            c.displayName.toLowerCase().contains(q) ||
            c.username.toLowerCase().contains(q))
        .toList();
  }

  @override
  List<Object?> get props => [contacts, searchQuery, onlineCount];

  ContactLoaded copyWith({
    List<Contact>? contacts,
    String? searchQuery,
    int? onlineCount,
  }) =>
      ContactLoaded(
        contacts: contacts ?? this.contacts,
        searchQuery: searchQuery ?? this.searchQuery,
        onlineCount: onlineCount ?? this.onlineCount,
      );
}

class ContactError extends ContactState {
  final String message;
  const ContactError(this.message);
  @override
  List<Object?> get props => [message];
}

// ─── BLoC ────────────────────────────────────────

class ContactBloc extends Bloc<ContactEvent, ContactState> {
  final ContactRepository _contactRepo;

  ContactBloc({required ContactRepository contactRepository})
      : _contactRepo = contactRepository,
        super(ContactInitial()) {
    on<LoadContacts>(_onLoadAll);
    on<SearchContacts>(_onSearch);
    on<AddContact>(_onAdd);
    on<RemoveContact>(_onRemove);
    on<UpdatePresence>(_onPresenceUpdate);
  }

  Future<void> _onLoadAll(
    LoadContacts event,
    Emitter<ContactState> emit,
  ) async {
    emit(ContactLoading());
    try {
      final contacts = await _contactRepo.getContacts();
      final online = contacts.where((c) => c.isOnline).length;
      emit(ContactLoaded(contacts: contacts, onlineCount: online));
    } catch (e) {
      emit(ContactError(e.toString()));
    }
  }

  Future<void> _onSearch(
    SearchContacts event,
    Emitter<ContactState> emit,
  ) async {
    final current = state;
    if (current is ContactLoaded) {
      // Just update the search query; filteredContacts getter handles filtering
      emit(current.copyWith(searchQuery: event.query));
    } else {
      // Load contacts first, then apply filter
      try {
        final contacts = await _contactRepo.getContacts();
        final online = contacts.where((c) => c.isOnline).length;
        emit(ContactLoaded(
          contacts: contacts,
          searchQuery: event.query,
          onlineCount: online,
        ));
      } catch (e) {
        emit(ContactError(e.toString()));
      }
    }
  }

  Future<void> _onAdd(
    AddContact event,
    Emitter<ContactState> emit,
  ) async {
    try {
      // Search for user by username, then add
      final results = await _contactRepo.searchRemote(event.username);
      if (results.isNotEmpty) {
        await _contactRepo.addContact(results.first);
        add(const LoadContacts()); // Refresh
      }
    } catch (e) {
      // Silently fail, snackbar shown by UI
    }
  }

  Future<void> _onRemove(
    RemoveContact event,
    Emitter<ContactState> emit,
  ) async {
    await _contactRepo.removeContact(event.contactId);
    add(const LoadContacts()); // Refresh
  }

  Future<void> _onPresenceUpdate(
    UpdatePresence event,
    Emitter<ContactState> emit,
  ) async {
    await _contactRepo.updatePresence(event.userId, event.isOnline);

    final current = state;
    if (current is ContactLoaded) {
      final updated = current.contacts.map((c) {
        if (c.id == event.userId) {
          return Contact(
            id: c.id,
            userId: c.userId,
            username: c.username,
            displayName: c.displayName,
            avatarUrl: c.avatarUrl,
            isOnline: event.isOnline,
            lastSeen: event.isOnline ? null : DateTime.now(),
          );
        }
        return c;
      }).toList();

      emit(current.copyWith(
        contacts: updated,
        onlineCount: updated.where((c) => c.isOnline).length,
      ));
    }
  }
}
