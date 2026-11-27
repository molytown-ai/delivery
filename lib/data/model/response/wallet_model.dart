class WithdrawMethodField {
  String? inputName;
  String? inputType;
  String? placeholder;
  int? isRequired;

  WithdrawMethodField({this.inputName, this.inputType, this.placeholder, this.isRequired});

  WithdrawMethodField.fromJson(Map<String, dynamic> json) {
    inputName = json['input_name'];
    inputType = json['input_type'];
    placeholder = json['placeholder'];
    isRequired = json['is_required'];
  }
}

class WithdrawMethodModel {
  int? id;
  String? methodName;
  List<WithdrawMethodField>? methodFields;
  int? isDefault;

  WithdrawMethodModel({this.id, this.methodName, this.methodFields, this.isDefault});

  WithdrawMethodModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    methodName = json['method_name'];
    isDefault = json['is_default'];
    if (json['method_fields'] != null) {
      methodFields = [];
      json['method_fields'].forEach((v) {
        methodFields!.add(WithdrawMethodField.fromJson(v));
      });
    }
  }
}

class SavedWithdrawMethodModel {
  int? id;
  String? methodName;
  int? isDefault;
  List<Map<String, dynamic>> fields = const [];

  SavedWithdrawMethodModel({this.id, this.methodName, this.isDefault, this.fields = const []});


  SavedWithdrawMethodModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    methodName = json['method_name'];
    isDefault = json['is_default'];
    fields = [];
    if (json['method_fields'] is List) {
      json['method_fields'].forEach((v) {
        if (v is Map) fields.add(Map<String, dynamic>.from(v));
      });
    }
  }
}

class WalletTransactionModel {
  int? id;
  double? amount;
  String? status;
  String? paymentTime;
  String? ref;
  String? createdAt;

  WalletTransactionModel({this.id, this.amount, this.status, this.paymentTime, this.ref, this.createdAt});

  WalletTransactionModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    amount = json['amount'] != null ? double.tryParse(json['amount'].toString()) : null;
    status = json['status']?.toString();
    paymentTime = json['payment_time']?.toString();
    ref = json['ref']?.toString();
    createdAt = json['created_at']?.toString();
  }
}

class DisbursementModel {
  int? id;
  double? disbursementAmount;
  String? status;
  String? methodName;
  String? createdAt;
  List<Map<String, dynamic>> methodFields = const [];

  DisbursementModel({this.id, this.disbursementAmount, this.status, this.methodName, this.createdAt, this.methodFields = const []});

  DisbursementModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    disbursementAmount = json['disbursement_amount'] != null ? double.tryParse(json['disbursement_amount'].toString()) : null;
    status = json['status']?.toString();
    createdAt = json['created_at']?.toString();
    final withdrawMethod = json['withdraw_method'];
    if (withdrawMethod is Map) {
      methodName = withdrawMethod['method_name']?.toString();
      final mf = withdrawMethod['method_fields'];
      if (mf is List) {
        methodFields = mf.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      }
      if (mf is Map) {
        methodFields = mf.entries.map((e) => {'user_input': e.key, 'user_data': e.value}).toList();
      }
    }
  }
}
