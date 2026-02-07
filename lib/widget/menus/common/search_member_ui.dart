import 'package:flow/model/search_members.dart';

import 'package:flow/widget/common/profile.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

class SearchMemberItem extends StatelessWidget {
  final SearchMemberModel searchMemberItem;
  final bool checkAccess;
  final bool isSelected;
  final VoidCallback onTap;

  const SearchMemberItem({
    super.key,
    required this.searchMemberItem,

    required this.onTap,
    required this.checkAccess,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return checkAccess
        ? InkWell(onTap: onTap, child: _buildMembersSection())
        : _buildMembersSection();
  }

  Widget _buildMembersSection() {
    return Padding(
      padding: const EdgeInsets.only(right: 16.0, left: 24, top: 4, bottom: 4),
      child: SizedBox(
        height: 40,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (isSelected)
              Container(
                height: 16,
                width: 16,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check,color: Colors.white,size: 13,),
              ),
            // اطلاعات کاربر سمت راست
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      MText(text: searchMemberItem.name),
                      Opacity(
                        opacity: 0.4,
                        child: MText(
                          text: searchMemberItem.email,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 8),
                  Profile(name: searchMemberItem.name, size: 30, fontsize: 14),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
