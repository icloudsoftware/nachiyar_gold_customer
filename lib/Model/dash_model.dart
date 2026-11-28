class Dashmodel1 {
  bool? success;
  Customer? customer;

  Dashmodel1({this.success, this.customer});

  Dashmodel1.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    customer =
    json['customer'] != null ? Customer.fromJson(json['customer']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['success'] = success;
    if (customer != null) {
      data['customer'] = customer!.toJson();
    }
    return data;
  }
}

// ================= CUSTOMER =================

class Customer {
  List<Details>? details;

  double? currentGoldrate;
  double? currentSilverrate;

  dynamic principleGold;
  dynamic principleSilver;

  dynamic totalGoldNetweight;
  dynamic totalGoldStoneweight;
  dynamic totalGoldGrossweight;
  dynamic totalGoldWeight;

  dynamic totalSilverNetweight;
  dynamic totalSilverStoneweight;
  dynamic totalSilverGrossweight;
  dynamic totalSilverWeight;

  dynamic interestPayableGold;
  dynamic principlePaidGold;
  dynamic interestPayableSilver;
  dynamic principlePaidSilver;

  GoldRate? goldRate;
  dynamic silverRate;

  Customer({
    this.details,
    this.currentGoldrate,
    this.currentSilverrate,
    this.principleGold,
    this.principleSilver,
    this.totalGoldNetweight,
    this.totalGoldStoneweight,
    this.totalGoldGrossweight,
    this.totalGoldWeight,
    this.totalSilverNetweight,
    this.totalSilverStoneweight,
    this.totalSilverGrossweight,
    this.totalSilverWeight,
    this.interestPayableGold,
    this.principlePaidGold,
    this.interestPayableSilver,
    this.principlePaidSilver,
    this.goldRate,
    this.silverRate,
  });

  Customer.fromJson(Map<String, dynamic> json) {
    if (json['details'] != null) {
      details = <Details>[];
      json['details'].forEach((v) {
        details!.add(Details.fromJson(v));
      });
    }

    currentGoldrate = json['current_goldrate']?.toDouble();
    currentSilverrate = json['current_silverrate']?.toDouble();

    principleGold = json['principle_gold'];
    principleSilver = json['principle_silver'];

    totalGoldNetweight = json['total_gold_netweight'];
    totalGoldStoneweight = json['total_gold_stoneweight'];
    totalGoldGrossweight = json['total_gold_grossweight'];
    totalGoldWeight = json['total_gold_weight'];

    totalSilverNetweight = json['total_silver_netweight'];
    totalSilverStoneweight = json['total_silver_stoneweight'];
    totalSilverGrossweight = json['total_silver_grossweight'];
    totalSilverWeight = json['total_silver_weight'];

    interestPayableGold = json['interest_payable_gold'];
    principlePaidGold = json['principle_paid_gold'];
    interestPayableSilver = json['interest_payable_silver'];
    principlePaidSilver = json['principle_paid_silver'];

    goldRate = json['gold_rate'] != null
        ? GoldRate.fromJson(json['gold_rate'])
        : null;

    silverRate = json['silver_rate'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    if (details != null) {
      data['details'] = details!.map((v) => v.toJson()).toList();
    }

    data['current_goldrate'] = currentGoldrate;
    data['current_silverrate'] = currentSilverrate;

    data['principle_gold'] = principleGold;
    data['principle_silver'] = principleSilver;

    data['total_gold_netweight'] = totalGoldNetweight;
    data['total_gold_stoneweight'] = totalGoldStoneweight;
    data['total_gold_grossweight'] = totalGoldGrossweight;
    data['total_gold_weight'] = totalGoldWeight;

    data['total_silver_netweight'] = totalSilverNetweight;
    data['total_silver_stoneweight'] = totalSilverStoneweight;
    data['total_silver_grossweight'] = totalSilverGrossweight;
    data['total_silver_weight'] = totalSilverWeight;

    data['interest_payable_gold'] = interestPayableGold;
    data['principle_paid_gold'] = principlePaidGold;
    data['interest_payable_silver'] = interestPayableSilver;
    data['principle_paid_silver'] = principlePaidSilver;

    if (goldRate != null) {
      data['gold_rate'] = goldRate!.toJson();
    }

    data['silver_rate'] = silverRate;

    return data;
  }
}

// ================= GOLD RATE =================

class GoldRate {
  dynamic gdays;
  dynamic gdays1;
  dynamic gdays2;

  GoldRate({
    this.gdays,
    this.gdays1,
    this.gdays2,
  });

  GoldRate.fromJson(Map<String, dynamic> json) {
    gdays = json['gdays'];
    gdays1 = json['gdays1'];
    gdays2 = json['gdays2'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['gdays'] = gdays;
    data['gdays1'] = gdays1;
    data['gdays2'] = gdays2;
    return data;
  }
}

// ================= DETAILS =================

class Details {
  String? name;
  String? pno;
  String? mfin;

  dynamic totalloans;
  dynamic totalloanamount;

  dynamic activeGoldLoans;
  dynamic activeSilverLoans;
  dynamic closedGoldLoans;
  dynamic closedSilverLoans;

  dynamic activeGoldAmount;
  dynamic activeSilverAmount;
  dynamic closedGoldAmount;
  dynamic closedSilverAmount;

  Details({
    this.name,
    this.pno,
    this.mfin,
    this.totalloans,
    this.totalloanamount,
    this.activeGoldLoans,
    this.activeSilverLoans,
    this.closedGoldLoans,
    this.closedSilverLoans,
    this.activeGoldAmount,
    this.activeSilverAmount,
    this.closedGoldAmount,
    this.closedSilverAmount,
  });

  Details.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    pno = json['pno'];
    mfin = json['mfin'];

    totalloans = json['totalloans'];
    totalloanamount = json['totalloanamount'];

    activeGoldLoans = json['active_gold_loans'];
    activeSilverLoans = json['active_silver_loans'];
    closedGoldLoans = json['closed_gold_loans'];
    closedSilverLoans = json['closed_silver_loans'];

    activeGoldAmount = json['active_gold_amount'];
    activeSilverAmount = json['active_silver_amount'];
    closedGoldAmount = json['closed_gold_amount'];
    closedSilverAmount = json['closed_silver_amount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['name'] = name;
    data['pno'] = pno;
    data['mfin'] = mfin;
    data['totalloans'] = totalloans;
    data['totalloanamount'] = totalloanamount;
    data['active_gold_loans'] = activeGoldLoans;
    data['active_silver_loans'] = activeSilverLoans;
    data['closed_gold_loans'] = closedGoldLoans;
    data['closed_silver_loans'] = closedSilverLoans;
    data['active_gold_amount'] = activeGoldAmount;
    data['active_silver_amount'] = activeSilverAmount;
    data['closed_gold_amount'] = closedGoldAmount;
    data['closed_silver_amount'] = closedSilverAmount;
    return data;
  }
}
