import 'dart:convert';

import 'package:flow/config.dart';
import 'package:flow/model/changes.dart';
import 'package:flow/model/message_changes.dart';
import 'package:flow/service/auth.dart';
import 'package:http/http.dart' as http;

class PollingService {
    
  static Future<ChangesModel>fetchChangesMainData(int? since)async{
    final r = await http.get(
      Uri.parse("$url/sync/data?since=$since"),
      headers: Auth.header,
    );
    final data = ChangesModel.fromJson(jsonDecode(r.body)["data"]);
    // timestamp جدید رو ذخیره کن
    return data;
  }
    static Future<MessageChangesModel>fetchChangesMessages(int? since)async{
    final r = await http.get(
      Uri.parse("$url/sync/messages?since=$since"),
      headers: Auth.header,
    );
    final data = MessageChangesModel.fromJson(jsonDecode(r.body));
    // timestamp جدید رو ذخیره کن
    return data;
  }
}