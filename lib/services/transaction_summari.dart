import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';  // ✅ This import is required
import 'package:open_file/open_file.dart';

// Define TransactionDummy here
class TransactionDummy {
 final String date;
  final String receiptNo;
  final String receiptDate;
  final String principal;
  final String interest;
  final String fine;
  final String total;

  TransactionDummy({
     required this.date,
    required this.receiptNo,
    required this.receiptDate,
    required this.principal,
    required this.interest,
    required this.fine,
    required this.total,
  });
}

class PDFService {
  static Future<void>   generateTransactionPDF(
    List<TransactionDummy> transactions,
    String loanNo,
    String customerName,
    String loanAmount,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Container(
                padding: const pw.EdgeInsets.only(bottom: 20),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'Naachiyar Gold Finance',
                              style: pw.TextStyle(
                                fontSize: 24,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.amber,
                              ),
                            ),
                            pw.SizedBox(height: 5),
                            pw.Text(
                              'Transaction Summary Report',
                              style: pw.TextStyle(
                                fontSize: 18,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        pw.Container(
                          padding: const pw.EdgeInsets.all(8),
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(
                              color: PdfColors.grey400,
                              width: 1,
                            ),
                            borderRadius: pw.BorderRadius.circular(4),
                          ),
                          child: pw.Text(
                            'Loan No: $loanNo',
                            style:  pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    pw.SizedBox(height: 15),
                    
                    // Customer Details
                    pw.Container(
                      padding: const pw.EdgeInsets.all(10),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.grey100,
                        borderRadius: pw.BorderRadius.circular(4),
                      ),
                      child: pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              _infoRow('Customer Name', customerName),
                              _infoRow('Loan Amount', '₹$loanAmount'),
                            ],
                          ),
                          pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.end,
                            children: [
                              _infoRow(
                                'Generated Date',
                                DateTime.now().toString().split(' ')[0],
                              ),
                              _infoRow(
                                'Total Transactions',
                                transactions.length.toString(),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 10),
              pw.Divider(thickness: 2, color: PdfColors.grey400),
              pw.SizedBox(height: 10),

              // Table Header
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 4,
                ),
                decoration: const pw.BoxDecoration(
                  color: PdfColors.grey300,
                ),
                child: pw.Row(
                  children: [
                    _headerCell('S.No', flex: 1),
                    _headerCell('Date', flex: 2),
                    _headerCell('Receipt No', flex: 2),
                    _headerCell('Principal', flex: 2),
                    _headerCell('Interest', flex: 2),
                    _headerCell('Fine', flex: 2),
                    _headerCell('Total', flex: 2),
                  ],
                ),
              ),

              // Table Body
              ...transactions.asMap().entries.map((entry) {
                final index = entry.key;
                final t = entry.value;
                return pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 4,
                  ),
                  decoration: pw.BoxDecoration(
                    border: pw.Border(
                      bottom: pw.BorderSide(
                        color: PdfColors.grey300,
                        width: 0.5,
                      ),
                    ),
                    color: index % 2 == 0 ? PdfColors.white : PdfColors.grey50,
                  ),
                  child: pw.Row(
                    children: [
                      _cell((index + 1).toString(), flex: 1),
                      _cell(t.date, flex: 2),
                      _cell(t.receiptNo, flex: 2),
                      _cell(t.principal, flex: 2, align: pw.TextAlign.right),
                      _cell(t.interest, flex: 2, align: pw.TextAlign.right),
                      _cell(t.fine, flex: 2, align: pw.TextAlign.right),
                      _cell(t.total, flex: 2, align: pw.TextAlign.right),
                    ],
                  ),
                );
              }).toList(),

              pw.SizedBox(height: 20),

              // Summary Section
              pw.Container(
                padding: const pw.EdgeInsets.all(15),
                decoration: pw.BoxDecoration(
                  color: PdfColors.amber50,
                  borderRadius: pw.BorderRadius.circular(8),
                  border: pw.Border.all(
                    color: PdfColors.amber,
                    width: 1,
                  ),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Summary',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.amber,
                      ),
                    ),
                    pw.SizedBox(height: 8),
                    _summaryRow(
                      'Total Principal:',
                      '₹${_calculateTotal(transactions, 'principal')}',
                    ),
                    _summaryRow(
                      'Total Interest:',
                      '₹${_calculateTotal(transactions, 'interest')}',
                    ),
                    _summaryRow(
                      'Total Fine:',
                      '₹${_calculateTotal(transactions, 'fine')}',
                    ),
                    pw.Divider(thickness: 1, color: PdfColors.grey400),
                    _summaryRow(
                      'Grand Total:',
                      '₹${_calculateTotal(transactions, 'total')}',
                      isBold: true,
                      fontSize: 16,
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 30),

              // Footer
              pw.Column(
                children: [
                  pw.Divider(thickness: 1, color: PdfColors.grey400),
                  pw.SizedBox(height: 10),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'Generated by: Naachiyar Gold Finance',
                        style: pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey600,
                        ),
                      ),
                      pw.Text(
                        'Page 1 of 1',
                        style: pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey600,
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 5),
                  pw.Text(
                    'This is a computer-generated document. No signature required.',
                    style: pw.TextStyle(
                      fontSize: 9,
                      color: PdfColors.grey500,
                    ),
                    textAlign: pw.TextAlign.center,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    // ✅ Save and open PDF - using getTemporaryDirectory correctly
    try {
      final output = await getTemporaryDirectory();  // ✅ Now this will work
      final fileName = 'Transaction_Summary_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File('${output.path}/$fileName');
      await file.writeAsBytes(await pdf.save());
      await OpenFile.open(file.path);
    } catch (e) {
      throw Exception('Failed to save PDF: $e');
    }
  }

  static pw.Widget _headerCell(String text, {int flex = 1}) {
    return pw.Expanded(
      flex: flex,
      child: pw.Text(
        text,
        style:  pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          fontSize: 11,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  static pw.Widget _cell(
    String text, {
    int flex = 1,
    pw.TextAlign align = pw.TextAlign.center,
  }) {
    return pw.Expanded(
      flex: flex,
      child: pw.Text(
        text,
        style: const pw.TextStyle(fontSize: 10),
        textAlign: align,
      ),
    );
  }

  static pw.Widget _infoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        children: [
          pw.Text(
            '$label: ',
            style:  pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 10,
            ),
          ),
          pw.Text(
            value,
            style: const pw.TextStyle(fontSize: 10),
          ),
        ],
      ),
    );
  }

  static pw.Widget _summaryRow(
    String label,
    String value, {
    bool isBold = false,
    double fontSize = 12,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
              fontSize: fontSize,
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
              fontSize: fontSize,
            ),
          ),
        ],
      ),
    );
  }

  static String _calculateTotal(
    List<TransactionDummy> transactions,
    String field,
  ) {
    double total = 0.0;
    for (var t in transactions) {
      switch (field) {
        case 'principal':
          total += double.tryParse(t.principal) ?? 0;
          break;
        case 'interest':
          total += double.tryParse(t.interest) ?? 0;
          break;
        case 'fine':
          total += double.tryParse(t.fine) ?? 0;
          break;
        case 'total':
          total += double.tryParse(t.total) ?? 0;
          break;
      }
    }
    return total.toStringAsFixed(2);
  }
}