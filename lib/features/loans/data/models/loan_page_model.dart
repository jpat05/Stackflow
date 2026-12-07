import 'loan_model.dart';

class LoanPageModel {
  const LoanPageModel({
    required this.items,
    required this.limit,
    required this.offset,
  });

  final List<LoanModel> items;
  final int limit;
  final int offset;

  factory LoanPageModel.fromJson(Map<String, dynamic> json) => LoanPageModel(
    items: (json['items'] as List<dynamic>)
        .map((item) => LoanModel.fromJson(item as Map<String, dynamic>))
        .toList(growable: false),
    limit: json['limit'] as int,
    offset: json['offset'] as int,
  );
}
