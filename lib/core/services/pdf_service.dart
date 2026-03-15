import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../../data/models/transaction_model.dart';
import '../../core/theme.dart';

class PdfService {
  static Future<void> generateAndPrintPdf({
    required List<TransactionModel> transactions,
    required double totalIncome,
    required double totalExpense,
    required double netBalance,
    required String currencyCode,
    required Uint8List logoBytes,
  }) async {
    final pdf = pw.Document();
    final formatter = NumberFormat.simpleCurrency(name: currencyCode);

    final font = await PdfGoogleFonts.interRegular();
    final fontBold = await PdfGoogleFonts.interBold();

    final theme = pw.ThemeData.withFont(
      base: font,
      bold: fontBold,
    );

    pdf.addPage(
      pw.MultiPage(
        theme: theme,
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) {
          return [
            _buildHeader(logoBytes),
            pw.SizedBox(height: 20),
            _buildSummary(formatter, totalIncome, totalExpense, netBalance),
            pw.SizedBox(height: 20),
            _buildTransactionTable(transactions, formatter),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Financial_Statement_${DateFormat('MMM_yyyy').format(DateTime.now())}.pdf',
    );
  }

  static pw.Widget _buildHeader(Uint8List logoBytes) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'FINANCIAL STATEMENT',
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
                color: PdfColor.fromInt(AppTheme.primaryColor.toARGB32()),
              ),
            ),
            pw.Text(
              DateFormat('MMMM yyyy').format(DateTime.now()),
              style: pw.TextStyle(fontSize: 16, color: PdfColors.grey700),
            ),
          ],
        ),
        pw.Container(
          width: 80,
          height: 80,
          child: pw.Image(pw.MemoryImage(logoBytes), fit: pw.BoxFit.contain),
        ),
      ],
    );
  }

  static pw.Widget _buildSummary(
      NumberFormat formatter, double totalIncome, double totalExpense, double netBalance) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        _buildSummaryBox('Total Income', formatter.format(totalIncome),
            PdfColor.fromInt(AppTheme.accentColor.toARGB32())),
        _buildSummaryBox('Total Expense', formatter.format(totalExpense),
            PdfColor.fromInt(AppTheme.errorColor.toARGB32())),
        _buildSummaryBox('Net Balance', formatter.format(netBalance),
            PdfColor.fromInt(AppTheme.primaryColor.toARGB32())),
      ],
    );
  }

  static pw.Widget _buildSummaryBox(String title, String amount, PdfColor color) {
    return pw.Expanded(
      child: pw.Container(
        margin: const pw.EdgeInsets.symmetric(horizontal: 4),
        padding: const pw.EdgeInsets.all(12),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey300),
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(title, style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
            pw.SizedBox(height: 4),
            pw.Text(
              amount,
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _buildTransactionTable(
      List<TransactionModel> transactions, NumberFormat formatter) {
    return pw.TableHelper.fromTextArray(
      headers: ['Date', 'Category', 'Description', 'Type', 'Amount'],
      data: transactions.map((tx) {
        return [
          DateFormat('MMM dd, yyyy').format(tx.date),
          tx.category,
          tx.description,
          tx.isIncome ? 'Income' : 'Expense',
          formatter.format(tx.amount),
        ];
      }).toList(),
      border: null,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
      headerDecoration: pw.BoxDecoration(
        color: PdfColor.fromInt(AppTheme.primaryColor.toARGB32()),
      ),
      cellHeight: 30,
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerLeft,
        2: pw.Alignment.centerLeft,
        3: pw.Alignment.center,
        4: pw.Alignment.centerRight,
      },
      oddRowDecoration: pw.BoxDecoration(color: PdfColors.grey100),
      cellStyle: const pw.TextStyle(fontSize: 10),
      cellFormat: (int colIndex, dynamic data) {
        return colIndex == 4 ? data.toString() : data.toString();
      },
    );
  }
}
