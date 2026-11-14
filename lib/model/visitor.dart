import 'package:shyam_tiles/common/api_constant.dart';
import 'package:shyam_tiles/common/reponse.dart';
import 'package:shyam_tiles/common/request.dart';

class SalesmanItem {
  final int id;
  final String name;
  final String contact;
  final String location;

  SalesmanItem({
    required this.id,
    required this.name,
    required this.contact,
    required this.location,
  });

  factory SalesmanItem.fromJson(Map<String, dynamic> json) {
    return SalesmanItem(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      contact: json['contact']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
    );
  }
}

class VisitorItem {
  final int id;
  final int receptionistId;
  final String visitorName;
  final String contact;
  final bool isConverted;
  final String? reason;
  final int? salesmanId;
  final String? salesmanName;
  final String? salesmanContact;
  final String? receptionistName;
  final String? receptionistLocation;
  final String createdAt;
  final List<Map<String, dynamic>> followUps;

  VisitorItem({
    required this.id,
    required this.receptionistId,
    required this.visitorName,
    required this.contact,
    required this.isConverted,
    this.reason,
    this.salesmanId,
    this.salesmanName,
    this.salesmanContact,
    this.receptionistName,
    this.receptionistLocation,
    this.followUps = const [],
    required this.createdAt,
  });

  factory VisitorItem.fromJson(Map<String, dynamic> json) {
    final rawConverted = json['is_converted'];
    final bool converted =
        rawConverted == 1 || rawConverted == '1' || rawConverted == true;

    return VisitorItem(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      receptionistId: json['receptionist_id'] is int
          ? json['receptionist_id']
          : int.tryParse(json['receptionist_id'].toString()) ?? 0,
      visitorName: json['visitor_name']?.toString() ?? '',
      contact: json['contact']?.toString() ?? '',
      isConverted: converted,
      reason: json['reason']?.toString(),
      salesmanId: json['salesman_id'] != null
          ? (json['salesman_id'] is int
              ? json['salesman_id']
              : int.tryParse(json['salesman_id'].toString()))
          : null,
      salesmanName: json['salesman_name']?.toString(),
      salesmanContact: json['salesman_contact']?.toString(),
      receptionistName: json['receptionist_name']?.toString(),
      receptionistLocation: json['receptionist_location']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
      followUps: (json['follow_ups'] as List? ?? [])
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList(),
    );
  }

  bool get isCreatedToday {
    if (createdAt.isEmpty) return false;
    try {
      final DateTime dt = DateTime.parse(createdAt);
      final DateTime now = DateTime.now();
      return dt.year == now.year && dt.month == now.month && dt.day == now.day;
    } catch (_) {
      final todayStr = DateTime.now().toIso8601String().substring(0, 10);
      return createdAt.startsWith(todayStr);
    }
  }
}

class VisitorService {
  static Future<ResponseSmartAuditor> addFollowUp({
    required int visitorId,
    required int actorId,
    required String actorRole,
    required String followUpDate,
    String? note,
  }) =>
      Request.sharedInstance.postRequest({
        'visitor_id': visitorId,
        'actor_id': actorId,
        'actor_role': actorRole,
        'follow_up_date': followUpDate,
        'note': note ?? '',
      }, APIConstant.addVisitorFollowUp);

  static Future<List<SalesmanItem>> fetchSalesmen({String? location}) async {
    try {
      final Map<String, dynamic> body = {};
      if (location != null && location.isNotEmpty) {
        body['location'] = location;
      }
      final ResponseSmartAuditor response = await Request.sharedInstance
          .postRequest(body, APIConstant.getSalesmen);

      if (response.status && response.body is List) {
        return (response.body as List)
            .map((item) =>
                SalesmanItem.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
    } catch (e) {
      print("Error fetching salesmen: $e");
    }
    return [];
  }

  static Future<ResponseSmartAuditor> submitVisitor({
    required int receptionistId,
    required String visitorName,
    required String contact,
    required bool isConverted,
    String? reason,
    int? salesmanId,
  }) async {
    final Map<String, dynamic> body = {
      'receptionist_id': receptionistId,
      'visitor_name': visitorName,
      'contact': contact,
      'is_converted': isConverted ? 1 : 0,
      'reason': isConverted ? null : reason,
      'salesman_id': salesmanId,
    };

    return await Request.sharedInstance
        .postRequest(body, APIConstant.addVisitor);
  }

  static Future<ResponseSmartAuditor> updateVisitor({
    required int id,
    required int receptionistId,
    required String visitorName,
    required String contact,
    required bool isConverted,
    String? reason,
    int? salesmanId,
  }) async {
    final Map<String, dynamic> body = {
      'id': id,
      'receptionist_id': receptionistId,
      'visitor_name': visitorName,
      'contact': contact,
      'is_converted': isConverted ? 1 : 0,
      'reason': isConverted ? null : reason,
      'salesman_id': salesmanId,
    };

    return await Request.sharedInstance
        .postRequest(body, APIConstant.updateVisitor);
  }

  static Future<List<VisitorItem>> fetchVisitors({
    int? receptionistId,
    int? salesmanId,
    int? ownerId,
    bool? isConverted,
  }) async {
    try {
      final Map<String, dynamic> body = {};
      if (receptionistId != null && receptionistId > 0) {
        body['receptionist_id'] = receptionistId;
      }
      if (salesmanId != null && salesmanId > 0) {
        body['salesman_id'] = salesmanId;
      }
      if (ownerId != null && ownerId > 0) {
        body['owner_id'] = ownerId;
      }
      if (isConverted != null) {
        body['is_converted'] = isConverted ? 1 : 0;
      }
      final ResponseSmartAuditor response = await Request.sharedInstance
          .postRequest(body, APIConstant.getVisitors);

      if (response.status && response.body is List) {
        return (response.body as List)
            .map(
                (item) => VisitorItem.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
    } catch (e) {
      print("Error fetching visitors: $e");
    }
    return [];
  }
}
