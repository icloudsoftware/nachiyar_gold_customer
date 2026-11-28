class DueList {
  String? fid;
  String? hpl;
  String? uid;
  String? vno;
  String? name;
  String? pno;
  String? no;
  String? duedate;
  String? dueamount;
  String? rno;
  String? paydate;
  String? paymnt;
  String? payyr;
  String? dfaultdate;
  String? fine;
  String? amt;
  String? bal;
  String? urname;
  String? pass;
  String? bil;
  String? prno;
  String? paybefore;
  String? roll;
  String? pri;
  String? duedate1;
  String? nname;
  String? area;
  String? status;
  String? hloan;
  String? hloanrmk;
  String? remarks;
  String? mfin;
  String? scode;
  String? createdate;
  String? altby;
  String? altdate;
  String? mode;
  String? hlbal;
  String? addless;
  String? rloan;
  String? hlrmk;
  String? nddate;
  String? paydate2;
  String? exloan;
  String? secins;
  String? dayss;
  String? too;
  String? fromm;

  DueList(
      {this.fid,
      this.hpl,
      this.uid,
      this.vno,
      this.name,
      this.pno,
      this.no,
      this.duedate,
      this.dueamount,
      this.rno,
      this.paydate,
      this.paymnt,
      this.payyr,
      this.dfaultdate,
      this.fine,
      this.amt,
      this.bal,
      this.urname,
      this.pass,
      this.bil,
      this.prno,
      this.paybefore,
      this.roll,
      this.pri,
      this.duedate1,
      this.nname,
      this.area,
      this.status,
      this.hloan,
      this.hloanrmk,
      this.remarks,
      this.mfin,
      this.scode,
      this.createdate,
      this.altby,
      this.altdate,
      this.mode,
      this.hlbal,
      this.addless,
      this.rloan,
      this.hlrmk,
      this.nddate,
      this.paydate2,
      this.exloan,
      this.secins,
      this.dayss,
      this.too,
      this.fromm});

  DueList.fromJson(Map<String, dynamic> json) {
    fid = json['fid'];
    hpl = json['hpl'];
    uid = json['uid'];
    vno = json['vno'];
    name = json['name'];
    pno = json['pno'];
    no = json['no'];
    duedate = json['duedate'];
    dueamount = json['dueamount'];
    rno = json['rno'];
    paydate = json['paydate'];
    paymnt = json['paymnt'];
    payyr = json['payyr'];
    dfaultdate = json['dfaultdate'];
    fine = json['fine'];
    amt = json['amt'];
    bal = json['bal'];
    urname = json['urname'];
    pass = json['pass'];
    bil = json['bil'];
    prno = json['prno'];
    paybefore = json['paybefore'];
    roll = json['roll'];
    pri = json['pri'];
    duedate1 = json['duedate1'];
    nname = json['nname'];
    area = json['area'];
    status = json['status'];
    hloan = json['hloan'];
    hloanrmk = json['hloanrmk'];
    remarks = json['remarks'];
    mfin = json['mfin'];
    scode = json['scode'];
    createdate = json['createdate'];
    altby = json['altby'];
    altdate = json['altdate'];
    mode = json['mode'];
    hlbal = json['hlbal'];
    addless = json['addless'];
    rloan = json['rloan'];
    hlrmk = json['hlrmk'];
    nddate = json['nddate'];
    paydate2 = json['paydate2'];
    exloan = json['exloan'];
    secins = json['secins'];
    dayss = json['dayss'];
    too = json['too'];
    fromm = json['fromm'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fid'] = this.fid;
    data['hpl'] = this.hpl;
    data['uid'] = this.uid;
    data['vno'] = this.vno;
    data['name'] = this.name;
    data['pno'] = this.pno;
    data['no'] = this.no;
    data['duedate'] = this.duedate;
    data['dueamount'] = this.dueamount;
    data['rno'] = this.rno;
    data['paydate'] = this.paydate;
    data['paymnt'] = this.paymnt;
    data['payyr'] = this.payyr;
    data['dfaultdate'] = this.dfaultdate;
    data['fine'] = this.fine;
    data['amt'] = this.amt;
    data['bal'] = this.bal;
    data['urname'] = this.urname;
    data['pass'] = this.pass;
    data['bil'] = this.bil;
    data['prno'] = this.prno;
    data['paybefore'] = this.paybefore;
    data['roll'] = this.roll;
    data['pri'] = this.pri;
    data['duedate1'] = this.duedate1;
    data['nname'] = this.nname;
    data['area'] = this.area;
    data['status'] = this.status;
    data['hloan'] = this.hloan;
    data['hloanrmk'] = this.hloanrmk;
    data['remarks'] = this.remarks;
    data['mfin'] = this.mfin;
    data['scode'] = this.scode;
    data['createdate'] = this.createdate;
    data['altby'] = this.altby;
    data['altdate'] = this.altdate;
    data['mode'] = this.mode;
    data['hlbal'] = this.hlbal;
    data['addless'] = this.addless;
    data['rloan'] = this.rloan;
    data['hlrmk'] = this.hlrmk;
    data['nddate'] = this.nddate;
    data['paydate2'] = this.paydate2;
    data['exloan'] = this.exloan;
    data['secins'] = this.secins;
    data['dayss'] = this.dayss;
    data['too'] = this.too;
    data['fromm'] = this.fromm;
    return data;
  }
}
