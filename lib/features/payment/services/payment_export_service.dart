import 'dart:convert';
import 'package:csv/csv.dart';
import 'package:kostku/features/payment/data/models/payment.dart';
import 'package:kostku/core/utils/currency_utils.dart';
import 'package:universal_html/html.dart' as html;

class PaymentExportService {
  static Future<void> exportToCSV(List<Payment> payments) async {
    // Prepare CSV data
    List<List<dynamic>> rows = [];
    
    // Header
    rows.add([
      'Tanggal Bayar',
      'ID Penyewa',
      'Periode',
      'Jumlah',
      'Status',
      'Catatan'
    ]);
    
    // Data rows
    for (var payment in payments) {
      rows.add([
        payment.paidDate != null ? _formatDate(payment.paidDate!) : '-',
        payment.tenantId.toString(),
        payment.month,
        CurrencyUtils.formatCurrency(payment.amount),
        _getPaymentStatus(payment.status),
        payment.notes ?? '-',
      ]);
    }
    
    // Convert to CSV string
    String csv = const ListToCsvConverter().convert(rows);
    
    // Download for web
    final bytes = utf8.encode(csv);
    final blob = html.Blob([bytes]);
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.document.createElement('a') as html.AnchorElement
      ..href = url
      ..style.display = 'none'
      ..download = 'laporan_pembayaran_${DateTime.now().millisecondsSinceEpoch}.csv';
    html.document.body?.children.add(anchor);
    anchor.click();
    html.document.body?.children.remove(anchor);
    html.Url.revokeObjectUrl(url);
  }
  
  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
  
  static String _getPaymentStatus(String status) {
    switch (status) {
      case 'paid':
        return 'Lunas';
      case 'pending':
        return 'Pending';
      case 'overdue':
        return 'Terlambat';
      default:
        return status;
    }
  }
}
