class ReturnRequestModel {
  const ReturnRequestModel({this.notes});

  final String? notes;

  Map<String, dynamic> toJson() => {if (notes != null) 'notes': notes};
}
