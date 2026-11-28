class FinanceResponseModel {
  final bool success;
  final List<FinanceModel> data;

  FinanceResponseModel({
    required this.success,
    required this.data,
  });

  factory FinanceResponseModel.fromJson(Map<String, dynamic> json) {
    return FinanceResponseModel(
      success: json["success"] == true,
      data: (json["data"] as List?)
          ?.map((e) =>
          FinanceModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
    "success": success,
    "data": data.map((e) => e.toJson()).toList(),
  };
}

class FinanceModel {
  final String? id;
  final String? name;
  final String? name2;
  final String? lic;
  final String? addr;
  final String? addr1;
  final String? addr2;
  final String? details;
  final String? pno;
  final String? acn1;
  final String? acno1;
  final String? bname1;
  final String? bco1;
  final String? ifsc1;
  final String? acn2;
  final String? acno2;
  final String? bname2;
  final String? bco2;
  final String? ifsc2;

  FinanceModel({
    this.id,
    this.name,
    this.name2,
    this.lic,
    this.addr,
    this.addr1,
    this.addr2,
    this.details,
    this.pno,
    this.acn1,
    this.acno1,
    this.bname1,
    this.bco1,
    this.ifsc1,
    this.acn2,
    this.acno2,
    this.bname2,
    this.bco2,
    this.ifsc2,
  });

  factory FinanceModel.fromJson(Map<String, dynamic> json) {
    return FinanceModel(
      id: json["id"]?.toString(),
      name: json["name"]?.toString(),
      name2: json["name2"]?.toString(),
      lic: json["lic"]?.toString(),
      addr: json["addr"]?.toString(),
      addr1: json["addr1"]?.toString(),
      addr2: json["addr2"]?.toString(),
      details: json["details"]?.toString(),
      pno: json["pno"]?.toString(),
      acn1: json["acn1"]?.toString(),
      acno1: json["acno1"]?.toString(),
      bname1: json["bname1"]?.toString(),
      bco1: json["bco1"]?.toString(),
      ifsc1: json["ifsc1"]?.toString(),
      acn2: json["acn2"]?.toString(),
      acno2: json["acno2"]?.toString(),
      bname2: json["bname2"]?.toString(),
      bco2: json["bco2"]?.toString(),
      ifsc2: json["ifsc2"]?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "name2": name2,
    "lic": lic,
    "addr": addr,
    "addr1": addr1,
    "addr2": addr2,
    "details": details,
    "pno": pno,
    "acn1": acn1,
    "acno1": acno1,
    "bname1": bname1,
    "bco1": bco1,
    "ifsc1": ifsc1,
    "acn2": acn2,
    "acno2": acno2,
    "bname2": bname2,
    "bco2": bco2,
    "ifsc2": ifsc2,
  };
}