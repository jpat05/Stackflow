import 'member_model.dart';

class MemberPageModel {
  const MemberPageModel({
    required this.items,
    required this.limit,
    required this.offset,
  });

  final List<MemberModel> items;
  final int limit;
  final int offset;

  factory MemberPageModel.fromJson(Map<String, dynamic> json) =>
      MemberPageModel(
        items: (json['items'] as List<dynamic>)
            .map((item) => MemberModel.fromJson(item as Map<String, dynamic>))
            .toList(growable: false),
        limit: json['limit'] as int,
        offset: json['offset'] as int,
      );
}
