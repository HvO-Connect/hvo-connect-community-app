import 'package:app/components/system_user.dart';
import 'package:app/src/role-checker/user_data.dart';
import 'package:flutter/material.dart';
import 'package:app/l10n/gen/app_localizations.dart';

class UserSearchAndSelect extends StatefulWidget {
  final Function(SystemUser) onUserSelected;
  final String? groupId;
  final String? roleId;
  final bool forceReload;

  const UserSearchAndSelect({super.key, required this.onUserSelected, this.groupId, this.roleId, this.forceReload = false,});

  @override
  _UserSearchAndSelectState createState() => _UserSearchAndSelectState();
}

class _UserSearchAndSelectState extends State<UserSearchAndSelect> {
  final SystemUserHandler systemUser = SystemUserHandler();
  final TextEditingController userSearchController = TextEditingController();

  bool isSearching = false;
  List<SystemUser> userSearchResults = [];
  List<SystemUser> cachedGroupMembers = [];
  List<SystemUser> cachedRoleMembers = [];

  @override
  void initState() {
    super.initState();
    if (widget.groupId != null) {
      loadGroupMembers();
    } else {
      loadApplicationRoleMembers();
    }
  }

  Future<void> loadGroupMembers() async {
    if (widget.groupId == null) return;
    setState(() {
      isSearching = true;
    });
    try {
      final members = await systemUser.getUserAcrossSystem("", groupId: widget.groupId);
      cachedGroupMembers = members;
      userSearchResults = List.from(members);
    } finally {
      setState(() {
        isSearching = false;
      });
    }
  }

  Future<void> loadApplicationRoleMembers() async {
    final roleId = widget.roleId;
    if (roleId == null) return;
    setState(() {
      isSearching = true;
    });
    try {
      final members = await systemUser.getUsersForApplicationRole(roleId);
      cachedRoleMembers = members;
      userSearchResults = List.from(members);
    } finally {
      setState(() {
        isSearching = false;
      });
    }
  }

  Future<void> searchUsers(String query) async {
    setState(() {
      isSearching = true;
      userSearchResults = [];
    });
    try {
      final q = query.trim().toLowerCase();
      if (q.isEmpty) {
        if (widget.groupId != null) {
          userSearchResults = List.from(cachedGroupMembers);
        } else if (widget.roleId != null) {
          userSearchResults = List.from(cachedRoleMembers);
        }
      } else {
        userSearchResults = await systemUser.getUserAcrossSystem(query.trim().toLowerCase());
      }
    } finally {
      setState(() {
        isSearching = false;
      });
    }
  }

  @override
  void didUpdateWidget(UserSearchAndSelect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.forceReload && !isSearching) {
      if (widget.groupId != null) {
        setState(() => userSearchResults = List.from(cachedGroupMembers));
      } else if (widget.roleId != null) {
        setState(() => userSearchResults = List.from(cachedRoleMembers));
      }
    }
  }

  @override
  void dispose() {
    userSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: userSearchController,
          onSubmitted: (q) => searchUsers(q.trim()),
          decoration: InputDecoration(
            labelText: AppLocalizations.of(context)!.searchUserForGroup,
            prefixIcon: const Icon(Icons.search),
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              icon: const Icon(Icons.search),
              onPressed: () => searchUsers(userSearchController.text.trim()),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (isSearching)
          const Center(child: CircularProgressIndicator())
        else if (userSearchResults.isNotEmpty)
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: 200,
              maxHeight: 200,
            ),
            child: ListView.separated(
              itemCount: userSearchResults.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final user = userSearchResults[index];
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      user.name,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => widget.onUserSelected(user),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
