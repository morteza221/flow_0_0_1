import 'dart:convert';

import 'package:flow/config.dart';
import 'package:flow/model/search_members.dart';
import 'package:flow/service/auth.dart';
import 'package:flow/utils/dd.dart';
import 'package:http/http.dart' as http;

class SearchMembersService {
  static Future<List<SearchMemberModel>> get(String searchQuery) async {
    try {
      final r = await http.get(
      Uri.parse("$url/search-users?username=$searchQuery"),
      headers: Auth.header,
    );
    dd(r.statusCode);
    dd(r.body);
    List<SearchMemberModel> members = [];
    List data = (jsonDecode(r.body)["data"]);
    for (var m in data) {
      SearchMemberModel member = SearchMemberModel.fromJson(m);
      members.add(member);
    }
    dd(members[0].name);
    return members;
    } catch (e) {
      dd(e);
         return [];
    }
    
  }
}
