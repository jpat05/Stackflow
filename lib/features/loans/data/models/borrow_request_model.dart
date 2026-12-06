class BorrowRequestModel {
  const BorrowRequestModel({required this.copyId, this.userId, this.notes});

  final int copyId;
  final int? userId;
  final String? notes;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'copy_id': copyId,
      'user_id': userId,
      'notes': notes,
    };
    json.removeWhere((_, value) => value == null);
    return json;
  }
}
