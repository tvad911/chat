import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:client/core/theme/app_colors.dart';
import 'package:client/di/injection.dart';
import 'package:client/data/repositories/contact_repository.dart';
import 'package:client/presentation/blocs/contacts/contact_bloc.dart';
import 'package:client/presentation/shared/widgets/user_avatar.dart';

/// Contacts screen — search, add contacts, online status.
/// Driven by ContactBloc for real data flow.
class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final _searchController = TextEditingController();
  late final ContactBloc _contactBloc;

  @override
  void initState() {
    super.initState();
    _contactBloc = getIt<ContactBloc>();
    _contactBloc.add(const LoadContacts());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _contactBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _contactBloc,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Danh bạ'),
          actions: [
            IconButton(
              icon: const Icon(Icons.person_add_outlined),
              onPressed: _showAddContactDialog,
            ),
          ],
        ),
        body: Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: (query) {
                  _contactBloc.add(SearchContacts(query: query));
                },
                decoration: InputDecoration(
                  hintText: 'Tìm liên hệ...',
                  prefixIcon:
                      const Icon(Icons.search, color: AppColors.textMuted),
                  suffixIcon: BlocBuilder<ContactBloc, ContactState>(
                    builder: (_, state) {
                      if (state is ContactLoaded && state.searchQuery.isNotEmpty) {
                        return IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            _contactBloc.add(const SearchContacts(query: ''));
                          },
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ),
            ),

            // Contact list
            Expanded(
              child: BlocBuilder<ContactBloc, ContactState>(
                builder: (context, state) {
                  if (state is ContactLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is ContactError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline,
                              size: 48, color: AppColors.textMuted),
                          const SizedBox(height: 12),
                          Text(state.message,
                              style: const TextStyle(color: AppColors.textMuted)),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () =>
                                _contactBloc.add(const LoadContacts()),
                            child: const Text('Thử lại'),
                          ),
                        ],
                      ),
                    );
                  }
                  if (state is ContactLoaded) {
                    final contacts = state.filteredContacts;
                    if (contacts.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.people_outline,
                                size: 64,
                                color: AppColors.textMuted.withAlpha(100)),
                            const SizedBox(height: 16),
                            Text(
                              state.searchQuery.isNotEmpty
                                  ? 'Không tìm thấy liên hệ'
                                  : 'Chưa có liên hệ nào',
                              style: const TextStyle(color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      );
                    }

                    final online =
                        contacts.where((c) => c.isOnline).toList();
                    final offline =
                        contacts.where((c) => !c.isOnline).toList();

                    return RefreshIndicator(
                      onRefresh: () async {
                        _contactBloc.add(const LoadContacts());
                      },
                      child: ListView(
                        children: [
                          if (online.isNotEmpty) ...[
                            _buildSectionHeader(
                                'Đang hoạt động (${online.length})'),
                            ...online.map(_buildContactTile),
                          ],
                          if (offline.isNotEmpty) ...[
                            _buildSectionHeader(
                                'Ngoại tuyến (${offline.length})'),
                            ...offline.map(_buildContactTile),
                          ],
                        ],
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildContactTile(Contact contact) {
    return ListTile(
      leading: UserAvatar(
        displayName: contact.displayName,
        isOnline: contact.isOnline,
        size: 44,
      ),
      title: Text(contact.displayName,
          style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text('@${contact.username}',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline,
                size: 20, color: AppColors.primary),
            onPressed: () {
              // Navigate to chat screen via router
            },
          ),
          IconButton(
            icon: const Icon(Icons.videocam_outlined,
                size: 20, color: AppColors.textMuted),
            onPressed: () {},
          ),
        ],
      ),
      onTap: () {
        // Show contact profile
      },
      onLongPress: () {
        _showRemoveContactDialog(contact);
      },
    );
  }

  void _showAddContactDialog() {
    final usernameController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        title: const Text('Thêm liên hệ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Nhập tên đăng nhập của người bạn muốn thêm.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: usernameController,
              decoration: const InputDecoration(
                hintText: 'Tên đăng nhập',
                prefixIcon: Icon(Icons.alternate_email),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              final username = usernameController.text.trim();
              if (username.isNotEmpty) {
                _contactBloc.add(AddContact(username: username));
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Đã gửi yêu cầu đến @$username'),
                  ),
                );
              }
            },
            child: const Text('Gửi yêu cầu'),
          ),
        ],
      ),
    );
  }

  void _showRemoveContactDialog(Contact contact) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        title: const Text('Xóa liên hệ'),
        content: Text('Bạn có chắc muốn xóa ${contact.displayName} khỏi danh bạ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
            ),
            onPressed: () {
              _contactBloc.add(RemoveContact(contactId: contact.id));
              Navigator.pop(ctx);
            },
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }
}
