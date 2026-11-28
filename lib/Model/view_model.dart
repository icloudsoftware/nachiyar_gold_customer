class ViewLoanModel {
  String? color;
  String? hpl;
  String? inter;
  String? hpamount;
  String? status;
  dynamic mfin;
  ViewLoanModel({this.color, this.hpl, this.inter, this.hpamount, this.status,this.mfin});

  ViewLoanModel.fromJson(Map<String, dynamic> json) {
    color = json['color'];
    hpl = json['hpl'];
    inter = json['inter'];
    hpamount = json['hpamount'];
    status = json['status'];
    mfin = json['mfin'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['color'] = this.color;
    data['hpl'] = this.hpl;
    data['inter'] = this.inter;
    data['hpamount'] = this.hpamount;
    data['status'] = this.status;
    data['mfin'] = this.mfin;
    return data;
  }
}
