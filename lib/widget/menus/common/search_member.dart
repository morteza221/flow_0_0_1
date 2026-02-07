import 'dart:async';
import 'package:flow/service/team_member_service.dart';
import 'package:flow/utils/width_a_height_context.dart';
import 'package:flutter/material.dart';
import 'package:flow/config.dart';
import 'package:flow/model/search_members.dart';
import 'package:flow/service/board_member_service.dart';
import 'package:flow/service/search_members.dart';
import 'package:flow/widget/common/btn.dart';
import 'package:flow/widget/common/circle_loading.dart';
import 'package:flow/widget/menus/common/header_menus.dart';
import 'package:flow/widget/menus/common/search_member_ui.dart';
import 'package:flow/widget/common/scrollbar_side.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/common/text_field.dart';

class AddMemberSearchWidget extends StatefulWidget {
  final String type;
  final int targetId;
  final List<dynamic> existingMembers;
  final Function() onReturnToMembersList;
  final Function() onLoadMembers;
  final String Function(dynamic member) getUserIdFromMember;

  const AddMemberSearchWidget({
    super.key,
    required this.targetId,
    required this.existingMembers,
    required this.onReturnToMembersList,
    required this.onLoadMembers,
    required this.getUserIdFromMember,
    this.type = "board",
  });

  @override
  State<AddMemberSearchWidget> createState() => _AddMemberSearchWidgetState();
}

class _AddMemberSearchWidgetState extends State<AddMemberSearchWidget> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  bool _isSearching = false;
  bool _isAdding = false;
  List<SearchMemberModel> _searchResults = [];
  List<SearchMemberModel> _selectedUsers = [];
  Timer? _debounceTimer;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredResults = _getFilteredSearchResults();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: HeaderMenus(
            close: () => widget.onReturnToMembersList(),
            title: "افزودن اعضاء",
            back: () => widget.onReturnToMembersList(),
            iconback: true,
          ),
        ),

        _buildSearchField(),

        if (_selectedUsers.isNotEmpty && !_isAdding) _buildAddButton(),

        Container(
          constraints: BoxConstraints(maxHeight: heightContext(context) - 173),
          child: MScrollBar(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 16),

                if (_isAdding)
                  _buildAddingLoading()
                else if (_isSearching)
                  _buildLoading()
                else if (_searchQuery.isEmpty)
                  _buildEmptyState("برای جستجو نام کاربری را وارد کنید")
                else if (filteredResults.isEmpty)
                  _buildNoResultsState()
                else
                  ...filteredResults.map(
                    (e) => SearchMemberItem(
                      searchMemberItem: e,
                      checkAccess: true,
                      isSelected: _selectedUsers.contains(e),
                      onTap: () => _toggleUserSelection(e),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: SizedBox(
        height: 36,
        child: MTextField(
          directionality: TextDirection.ltr,
          controller: _searchController,
          vPadding: 12,
          fontSize: 14,
          maxLines: 1,
          radius: mSradius,
          hint: "username",
          opacity: 0.5,
          textAlign: TextAlign.left,
          onChanged: (value) {
            if (_debounceTimer != null && _debounceTimer!.isActive) {
              _debounceTimer!.cancel();
            }

            _debounceTimer = Timer(Duration(milliseconds: 500), () {
              _performSearch(value.trim());
            });
          },
        ),
      ),
    );
  }

  Widget _buildAddButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: SizedBox(
        height: 36,
        child: MBtn(
          text: "اضافه کردن اعضاء",
          onprossed: _addSelectedUsers,
          fontSize: 14,
          radius: mSradius,
        ),
      ),
    );
  }

  Widget _buildAddingLoading() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Center(child: MLoading(size: 24)),
    );
  }

  Widget _buildLoading() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Center(child: MLoading(size: 20)),
    );
  }

  Widget _buildEmptyState(String text) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Center(
        child: Opacity(opacity: 0.5, child: MText(text: text)),
      ),
    );
  }

  Widget _buildNoResultsState() {
    final existingMemberIds = widget.existingMembers
        .map((member) => widget.getUserIdFromMember(member))
        .toSet();

    final alreadyMemberCount = _searchResults.where((searchMember) {
      return existingMemberIds.contains(searchMember.id.toString());
    }).length;

    return Padding(
      padding: EdgeInsets.all(16),
      child: Center(
        child: Column(
          children: [
            Opacity(
              opacity: 0.7,
              child: MText(
                text: "کاربری یافت نشد",
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 8),
            if (alreadyMemberCount > 0)
              Opacity(
                opacity: 0.5,
                child: MText(
                  text: "($alreadyMemberCount کاربر از قبل عضو است)",
                  fontSize: 12,
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<SearchMemberModel> _getFilteredSearchResults() {
    if (_searchResults.isEmpty) return [];

    final existingMemberIds = widget.existingMembers
        .map((member) => widget.getUserIdFromMember(member))
        .toSet();

    return _searchResults.where((searchMember) {
      final searchMemberId = searchMember.id.toString();
      return !existingMemberIds.contains(searchMemberId);
    }).toList();
  }

  void _toggleUserSelection(SearchMemberModel user) {
    setState(() {
      if (_selectedUsers.contains(user)) {
        _selectedUsers.remove(user);
      } else {
        _selectedUsers.add(user);
      }
    });
  }

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchQuery = '';
        _isSearching = false;
        _searchResults = [];
        _selectedUsers = [];
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _searchQuery = query;
      _selectedUsers = [];
    });

    try {
      final results = await SearchMembersService.get(query);
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    } catch (e) {
      print('Search error: $e');
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
    }
  }

  Future<void> _addSelectedUsers() async {
    if (_selectedUsers.isEmpty || _isAdding) return;

    setState(() {
      _isAdding = true;
    });


    for (final user in _selectedUsers) {
      try {
        widget.type == "board"
            ? await BoardMemberService.addMember(
                widget.targetId.toString(),
                user.id.toString(),
              )
            : await TeamMemberService.addMember(
                widget.targetId.toString(),
                user.id.toString(),
              );
      } catch (e) {
        print('Error adding user ${user.name}: $e');
      }
    }

    // تأخیر برای نمایش لودینگ
    await Future.delayed(Duration(milliseconds: 500));

    if (mounted) {
      setState(() {
        _isAdding = false;
      });

      // بارگذاری مجدد اعضا
      widget.onLoadMembers();

      // برگشت به لیست اعضا
      widget.onReturnToMembersList();
    }
  }
}
