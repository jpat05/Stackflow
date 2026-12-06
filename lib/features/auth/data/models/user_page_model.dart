import 'user_model.dart';

class UserPageModel {
  const UserPageModel({
    required this.items,
    required this.limit,
    required this.offset,
  });

  final List<UserModel> items;
  final int limit;
  final int offset;

  factory UserPageModel.fromJson(Map<String, dynamic> json) => UserPageModel(
    items: (json['items'] as List<dynamic>)
        .map((item) => UserModel.fromJson(item as Map<String, dynamic>))
        .toList(growable: false),
    limit: json['limit'] as int,
    offset: json['offset'] as int,
  );
}
