// import 'dart:io';
// import 'package:bootstrap_icons/bootstrap_icons.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:permission_handler/permission_handler.dart';
// import 'package:printing/printing.dart';
// import 'package:google_fonts/google_fonts.dart';
//
// // -----------------------------
// // PDF SERVICE
// // -----------------------------
// class PdfService {
//   static Future<void> generateEmployeeReport({
//     required List<Map<String, dynamic>> employees,
//     String company = 'Hiwa Events',
//     String? reportDate,
//     String? reportPlace,
//     String fileName = 'employee_report',
//     bool alsoSaveToDisk = true,
//   }) async {
//     final pdf = pw.Document();
//     final number = NumberFormat('#,##0.##');
//
//     // Compute grand totals
//     double grandTotal = 0;
//     for (final e in employees) {
//       final t = (e['Total'] ?? 0).toDouble();
//       grandTotal += t;
//     }
//
//     pdf.addPage(
//       pw.MultiPage(
//         pageFormat: PdfPageFormat.a4,
//         margin: const pw.EdgeInsets.symmetric(horizontal: 20, vertical: 24),
//         build: (context) {
//           return [
//             // Header
//             pw.Row(
//               mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//               crossAxisAlignment: pw.CrossAxisAlignment.end,
//               children: [
//                 pw.Column(
//                   crossAxisAlignment: pw.CrossAxisAlignment.start,
//                   children: [
//                     pw.Text(
//                       company,
//                       style: pw.TextStyle(
//                         fontSize: 18,
//                         fontWeight: pw.FontWeight.bold,
//                       ),
//                     ),
//                     if (reportPlace != null && reportPlace.trim().isNotEmpty)
//                       pw.Text(
//                         'Place: $reportPlace',
//                         style: const pw.TextStyle(fontSize: 10),
//                       ),
//                     if (reportDate != null && reportDate.trim().isNotEmpty)
//                       pw.Text(
//                         'Date: $reportDate',
//                         style: const pw.TextStyle(fontSize: 10),
//                       ),
//                   ],
//                 ),
//                 pw.BarcodeWidget(
//                   data: '${DateTime.now().millisecondsSinceEpoch}',
//                   barcode: pw.Barcode.qrCode(),
//                   width: 48,
//                   height: 48,
//                 ),
//               ],
//             ),
//             pw.SizedBox(height: 12),
//             pw.Divider(thickness: 1),
//             pw.SizedBox(height: 8),
//
//             // Table
//             pw.Table(
//               border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
//               columnWidths: {
//                 0: const pw.FlexColumnWidth(1.0),
//                 1: const pw.FlexColumnWidth(2.0),
//                 2: const pw.FlexColumnWidth(1.6),
//                 3: const pw.FlexColumnWidth(1.6),
//                 4: const pw.FlexColumnWidth(1.2),
//                 5: const pw.FlexColumnWidth(1.0),
//                 6: const pw.FlexColumnWidth(1.0),
//                 7: const pw.FlexColumnWidth(1.0),
//                 8: const pw.FlexColumnWidth(1.0),
//                 9: const pw.FlexColumnWidth(1.4),
//               },
//               children: [
//                 // Header row
//                 pw.TableRow(
//                   decoration: const pw.BoxDecoration(color: PdfColors.grey200),
//                   children: [
//                     for (final h in const [
//                       'Sl No',
//                       'Name',
//                       'Designation',
//                       'Place',
//                       'Wage',
//                       'Km',
//                       'TA',
//                       'OT',
//                       'Other',
//                       'Total',
//                     ])
//                       pw.Padding(
//                         padding: const pw.EdgeInsets.all(6),
//                         child: pw.Text(
//                           h,
//                           textAlign: pw.TextAlign.center,
//                           style: pw.TextStyle(
//                             fontSize: 9,
//                             fontWeight: pw.FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                   ],
//                 ),
//                 // Data rows
//                 ...employees.asMap().entries.map((entry) {
//                   final i = entry.key + 1;
//                   final e = entry.value;
//                   String nfmt(dynamic v) => number.format((v ?? 0));
//                   return pw.TableRow(
//                     children: [
//                       pw.Padding(
//                         padding: const pw.EdgeInsets.all(6),
//                         child: pw.Text(
//                           '$i',
//                           style: const pw.TextStyle(fontSize: 8),
//                         ),
//                       ),
//                       pw.Padding(
//                         padding: const pw.EdgeInsets.all(6),
//                         child: pw.Text(
//                           '${e['Name'] ?? ''}',
//                           style: const pw.TextStyle(fontSize: 8),
//                         ),
//                       ),
//                       pw.Padding(
//                         padding: const pw.EdgeInsets.all(6),
//                         child: pw.Text(
//                           '${e['Designation'] ?? ''}',
//                           style: const pw.TextStyle(fontSize: 8),
//                         ),
//                       ),
//                       pw.Padding(
//                         padding: const pw.EdgeInsets.all(6),
//                         child: pw.Text(
//                           '${e['Place'] ?? ''}',
//                           style: const pw.TextStyle(fontSize: 8),
//                         ),
//                       ),
//                       pw.Padding(
//                         padding: const pw.EdgeInsets.all(6),
//                         child: pw.Align(
//                           alignment: pw.Alignment.centerRight,
//                           child: pw.Text(
//                             nfmt(e['Wage']),
//                             style: const pw.TextStyle(fontSize: 8),
//                           ),
//                         ),
//                       ),
//                       pw.Padding(
//                         padding: const pw.EdgeInsets.all(6),
//                         child: pw.Align(
//                           alignment: pw.Alignment.center,
//                           child: pw.Text(
//                             nfmt(e['Km']),
//                             style: const pw.TextStyle(fontSize: 8),
//                           ),
//                         ),
//                       ),
//                       pw.Padding(
//                         padding: const pw.EdgeInsets.all(6),
//                         child: pw.Align(
//                           alignment: pw.Alignment.centerRight,
//                           child: pw.Text(
//                             nfmt(e['TA']),
//                             style: const pw.TextStyle(fontSize: 8),
//                           ),
//                         ),
//                       ),
//                       pw.Padding(
//                         padding: const pw.EdgeInsets.all(6),
//                         child: pw.Align(
//                           alignment: pw.Alignment.centerRight,
//                           child: pw.Text(
//                             nfmt(e['OT']),
//                             style: const pw.TextStyle(fontSize: 8),
//                           ),
//                         ),
//                       ),
//                       pw.Padding(
//                         padding: const pw.EdgeInsets.all(6),
//                         child: pw.Align(
//                           alignment: pw.Alignment.centerRight,
//                           child: pw.Text(
//                             nfmt(e['Other']),
//                             style: const pw.TextStyle(fontSize: 8),
//                           ),
//                         ),
//                       ),
//                       pw.Padding(
//                         padding: const pw.EdgeInsets.all(6),
//                         child: pw.Align(
//                           alignment: pw.Alignment.centerRight,
//                           child: pw.Text(
//                             nfmt(e['Total']),
//                             style: pw.TextStyle(
//                               fontSize: 8,
//                               fontWeight: pw.FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   );
//                 }),
//                 // Grand total
//                 pw.TableRow(
//                   decoration: const pw.BoxDecoration(color: PdfColors.grey100),
//                   children: [
//                     pw.Padding(
//                       padding: const pw.EdgeInsets.all(3),
//                       child: pw.Text(
//                         'GRAND TOTAL',
//                         textAlign: pw.TextAlign.center,
//                         style: pw.TextStyle(
//                           fontSize: 8,
//                           fontWeight: pw.FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                     for (int i = 0; i < 8; i++) pw.SizedBox(),
//                     pw.Padding(
//                       padding: const pw.EdgeInsets.all(6),
//                       child: pw.Align(
//                         alignment: pw.Alignment.centerRight,
//                         child: pw.Text(
//                           number.format(grandTotal),
//                           style: pw.TextStyle(
//                             fontSize: 9,
//                             fontWeight: pw.FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//
//             pw.SizedBox(height: 12),
//             pw.Divider(thickness: 1),
//             pw.Align(
//               alignment: pw.Alignment.centerRight,
//               child: pw.Text(
//                 'Generated on ${DateFormat('yMMMd , HH:mm').format(DateTime.now())}',
//                 style: const pw.TextStyle(
//                   fontSize: 9,
//                   color: PdfColors.grey600,
//                 ),
//               ),
//             ),
//           ];
//         },
//       ),
//     );
//
//     // Save & Share
//     if (alsoSaveToDisk) {
//       await _savePdfFile(pdf, fileName);
//     }
//     await Printing.sharePdf(bytes: await pdf.save(), filename: '$fileName.pdf');
//   }
//
//   static Future<void> _savePdfFile(pw.Document pdf, String fileName) async {
//     if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
//       final status = await Permission.storage.request();
//       if (!status.isGranted) {
//         debugPrint('Storage permission denied – skipping file save');
//         return;
//       }
//     }
//
//     Directory? dir;
//     if (kIsWeb) {
//       return;
//     } else if (Platform.isAndroid) {
//       dir = await getExternalStorageDirectory();
//     } else if (Platform.isIOS) {
//       dir = await getApplicationDocumentsDirectory();
//     } else {
//       dir = await getApplicationDocumentsDirectory();
//     }
//
//     if (dir == null) return;
//
//     final path = '${dir.path}/$fileName.pdf';
//     final file = File(path);
//     await file.writeAsBytes(await pdf.save());
//     debugPrint('PDF saved at: $path');
//   }
// }
//
// // -----------------------------
// // APP UI
// // -----------------------------
// void main() {
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: const HomePage(),
//     );
//   }
// }
//
// class HomePage extends StatefulWidget {
//   const HomePage({super.key});
//
//   @override
//   State<HomePage> createState() => _HomePageState();
// }
//
// class _HomePageState extends State<HomePage> {
//   final dateController = TextEditingController();
//   final placeController = TextEditingController();
//   final employeeNameController = TextEditingController();
//   final designationController = TextEditingController();
//   final placeEnterController = TextEditingController();
//   final wageController = TextEditingController();
//   final distanceController = TextEditingController();
//   final otController = TextEditingController();
//   final expensesController = TextEditingController();
//
//   final List<Map<String, dynamic>> employeeList = [];
//
//   @override
//   void initState() {
//     super.initState();
//     dateController.text = DateFormat('yMMMd').format(DateTime.now());
//   }
//
//   Future<void> _pickDate() async {
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//     );
//     if (picked != null) {
//       setState(() {
//         dateController.text = DateFormat('yMMMd').format(picked);
//       });
//     }
//   }
//
//   void _addEmployee() {
//     final wage = double.tryParse(wageController.text) ?? 0;
//     final km = double.tryParse(distanceController.text) ?? 0;
//     final ot = double.tryParse(otController.text) ?? 0;
//     final other = double.tryParse(expensesController.text) ?? 0;
//
//     final ta = km * 2;
//     final total = wage + ta + ot + other;
//
//     setState(() {
//       employeeList.add({
//         'Name': employeeNameController.text.trim(),
//         'Designation': designationController.text.trim(),
//         'Place': placeEnterController.text.trim(),
//         'Wage': wage,
//         'Km': km,
//         'TA': ta,
//         'OT': ot,
//         'Other': other,
//         'Total': total,
//       });
//
//       employeeNameController.clear();
//       designationController.clear();
//       placeEnterController.clear();
//       wageController.clear();
//       distanceController.clear();
//       otController.clear();
//       expensesController.clear();
//     });
//   }
//
//   Future<void> _exportPdf() async {
//     await PdfService.generateEmployeeReport(
//       employees: employeeList,
//       reportDate: dateController.text.trim(),
//       reportPlace: placeController.text.trim(),
//       fileName: 'employee_report',
//     );
//
//     if (!mounted) return;
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(const SnackBar(content: Text('PDF generated')));
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final border = OutlineInputBorder(
//       borderSide: BorderSide(color: Colors.black.withOpacity(0.2)),
//       borderRadius: BorderRadius.circular(10),
//     );
//     final number = NumberFormat('#,##0.##');
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Data Entry',
//           style: GoogleFonts.aBeeZee(
//             textStyle: TextStyle(
//               color: Colors.black,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ),
//         surfaceTintColor: Colors.black.withOpacity(0.01),
//         backgroundColor: Colors.black.withOpacity(0.01),
//         actions: [
//           IconButton(
//             icon:  Icon(BootstrapIcons.file_earmark_pdf_fill,color: Colors.black,size: 20,),
//             tooltip: 'Export to PDF',
//             onPressed: employeeList.isEmpty ? null : _exportPdf,
//           ),
//         ],
//       ),
//       backgroundColor: Colors.black.withOpacity(0.2),
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             SingleChildScrollView(
//               child: Column(
//                 children: [
//                   // Date picker field
//                   Row(
//                     children: [
//                       Expanded(
//                         child:_buildTextField('Place', placeController),
//                       ),
//                       Expanded(
//                         child: Padding(
//                           padding: const EdgeInsets.symmetric(
//                             vertical: 6,
//                             horizontal: 12,
//                           ),
//                           child: TextField(
//                             style: GoogleFonts.lato(
//                               textStyle: TextStyle(fontSize: 14),
//                             ),
//                             controller: dateController,
//                             readOnly: true,
//                             onTap: _pickDate,
//                             decoration: InputDecoration(
//                               filled: true,
//                               fillColor: Colors.white.withOpacity(0.5),
//                               hintText: 'Date',
//                               hintStyle: GoogleFonts.lato(textStyle: TextStyle()),
//                               border: border,
//                               focusedBorder: border,
//                               enabledBorder: border,
//                               suffixIcon: Icon(Icons.calendar_today),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   _buildTextField('Employee Name', employeeNameController),
//                   _buildTextField('Designation', designationController),
//                   _buildTextField('Place Enter', placeEnterController),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: _buildTextField(
//                           'Wage',
//                           wageController,
//                           type: TextInputType.number,
//                         ),
//                       ),
//                       Expanded(
//                         child:  _buildTextField(
//                           'Distance (km)',
//                           distanceController,
//                           type: TextInputType.number,
//                         ),
//                       ),
//                     ],
//                   ),
//
//
//                   _buildTextField(
//                     'OT',
//                     otController,
//                     type: TextInputType.number,
//                   ),
//                   _buildTextField(
//                     'Other Expenses',
//                     expensesController,
//                     type: TextInputType.number,
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.symmetric(vertical: 8.0),
//                     child: ElevatedButton.icon(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFF4CAF50),
//                         foregroundColor: Colors.white,
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 28, vertical: 14),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         elevation: 4,
//                         shadowColor: Colors.black.withOpacity(0.1),
//                       ),
//                       onPressed: _addEmployee,
//
//                       icon:  Icon(Icons.add),
//                       label:  Text('Add Employee',style: GoogleFonts.lato(textStyle: TextStyle(color: Colors.white)),),
//                     ),
//                   ),
//
//                 ],
//               ),
//
//             ),
//             employeeList.isNotEmpty? SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               child: DataTable(
//                 columns: const [
//                   DataColumn(label: Text('SL No')),
//                   DataColumn(label: Text('Name')),
//                   DataColumn(label: Text('Designation')),
//                   DataColumn(label: Text('Place')),
//                   DataColumn(label: Text('Wage')),
//                   DataColumn(label: Text('Km')),
//                   DataColumn(label: Text('TA')),
//                   DataColumn(label: Text('OT')),
//                   DataColumn(label: Text('Other')),
//                   DataColumn(label: Text('Total')),
//                 ],
//                 rows:
//                 employeeList.asMap().entries.map((entry) {
//                   final index = entry.key + 1;
//                   final emp = entry.value;
//                   String nfmt(dynamic v) => number.format((v ?? 0));
//                   return DataRow(
//                     cells: [
//                       DataCell(Text('$index')),
//                       DataCell(Text(emp['Name'] ?? '')),
//                       DataCell(Text(emp['Designation'] ?? '')),
//                       DataCell(Text(emp['Place'] ?? '')),
//                       DataCell(Text(nfmt(emp['Wage']))),
//                       DataCell(Text(nfmt(emp['Km']))),
//                       DataCell(Text(nfmt(emp['TA']))),
//                       DataCell(Text(nfmt(emp['OT']))),
//                       DataCell(Text(nfmt(emp['Other']))),
//                       DataCell(Text(nfmt(emp['Total']))),
//                     ],
//                   );
//                 }).toList(),
//               ),
//             ):SizedBox(),
//         //     Expanded(
//         //       flex: 4,
//         //       child: SingleChildScrollView(
//         //         child: Column(
//         //           children: [
//         //             // Date picker field
//         //         Row(
//         //         children: [
//         //           Expanded(
//         //             child:_buildTextField('Place', placeController),
//         //           ),
//         //           Expanded(
//         //             child: Padding(
//         //               padding: const EdgeInsets.symmetric(
//         //                 vertical: 6,
//         //                 horizontal: 12,
//         //               ),
//         //               child: TextField(
//         //                 style: GoogleFonts.lato(
//         //                   textStyle: TextStyle(fontSize: 14),
//         //                 ),
//         //                 controller: dateController,
//         //                 readOnly: true,
//         //                 onTap: _pickDate,
//         //                 decoration: InputDecoration(
//         //                   filled: true,
//         //                   fillColor: Colors.white.withOpacity(0.5),
//         //                   hintText: 'Date',
//         //                   hintStyle: GoogleFonts.lato(textStyle: TextStyle()),
//         //                   border: border,
//         //                   focusedBorder: border,
//         //                   enabledBorder: border,
//         //                   suffixIcon: Icon(Icons.calendar_today),
//         //                 ),
//         //               ),
//         //             ),
//         //           ),
//         //         ],
//         //               ),
//         //             _buildTextField('Employee Name', employeeNameController),
//         //             _buildTextField('Designation', designationController),
//         //             _buildTextField('Place Enter', placeEnterController),
//         // Row(
//         //   children: [
//         //     Expanded(
//         //       child: _buildTextField(
//         //         'Wage',
//         //         wageController,
//         //         type: TextInputType.number,
//         //       ),
//         //     ),
//         //     Expanded(
//         //       child:  _buildTextField(
//         //         'Distance (km)',
//         //         distanceController,
//         //         type: TextInputType.number,
//         //       ),
//         //     ),
//         //   ],
//         // ),
//         //
//         //
//         //             _buildTextField(
//         //               'OT',
//         //               otController,
//         //               type: TextInputType.number,
//         //             ),
//         //             _buildTextField(
//         //               'Other Expenses',
//         //               expensesController,
//         //               type: TextInputType.number,
//         //             ),
//         //             Padding(
//         //               padding: const EdgeInsets.symmetric(vertical: 8.0),
//         //               child: ElevatedButton.icon(
//         //                 onPressed: _addEmployee,
//         //                 icon: const Icon(Icons.add),
//         //                 label: const Text('Add Employee'),
//         //               ),
//         //             ),
//         //           ],
//         //         ),
//         //       ),
//         //     ),
//         //     Expanded(
//         //       flex: 3,
//         //       child: SingleChildScrollView(
//         //         scrollDirection: Axis.horizontal,
//         //         child: DataTable(
//         //           columns: const [
//         //             DataColumn(label: Text('SL No')),
//         //             DataColumn(label: Text('Name')),
//         //             DataColumn(label: Text('Designation')),
//         //             DataColumn(label: Text('Place')),
//         //             DataColumn(label: Text('Wage')),
//         //             DataColumn(label: Text('Km')),
//         //             DataColumn(label: Text('TA')),
//         //             DataColumn(label: Text('OT')),
//         //             DataColumn(label: Text('Other')),
//         //             DataColumn(label: Text('Total')),
//         //           ],
//         //           rows:
//         //               employeeList.asMap().entries.map((entry) {
//         //                 final index = entry.key + 1;
//         //                 final emp = entry.value;
//         //                 String nfmt(dynamic v) => number.format((v ?? 0));
//         //                 return DataRow(
//         //                   cells: [
//         //                     DataCell(Text('$index')),
//         //                     DataCell(Text(emp['Name'] ?? '')),
//         //                     DataCell(Text(emp['Designation'] ?? '')),
//         //                     DataCell(Text(emp['Place'] ?? '')),
//         //                     DataCell(Text(nfmt(emp['Wage']))),
//         //                     DataCell(Text(nfmt(emp['Km']))),
//         //                     DataCell(Text(nfmt(emp['TA']))),
//         //                     DataCell(Text(nfmt(emp['OT']))),
//         //                     DataCell(Text(nfmt(emp['Other']))),
//         //                     DataCell(Text(nfmt(emp['Total']))),
//         //                   ],
//         //                 );
//         //               }).toList(),
//         //         ),
//         //       ),
//         //     ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTextField(
//     String hint,
//     TextEditingController controller, {
//
//     TextInputType type = TextInputType.text,
//   }) {
//     final border = OutlineInputBorder(
//       borderSide: BorderSide(color: Colors.black.withOpacity(0.2)),
//       borderRadius: BorderRadius.circular(10),
//     );
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
//       child: TextField(
//         style: GoogleFonts.lato(
//           textStyle: TextStyle(fontSize: 14),
//         ),
//         cursorColor:Colors.black.withOpacity(0.2) ,
//         controller: controller,
//         keyboardType: type,
//         decoration: InputDecoration(
//             filled: true,
//             fillColor: Colors.white.withOpacity(0.5),
//           hintText: hint,
//             hintStyle: GoogleFonts.lato(textStyle: TextStyle(color: Colors.black)),
//             border: border,
//             focusedBorder: border,
//             enabledBorder: border
//         ),
//       ),
//     );
//   }
// }
import 'dart:io';
import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:permission_handler/permission_handler.dart';
import 'package:printing/printing.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

// -----------------------------
// PDF SERVICE
// -----------------------------
class PdfService {
  static Future<void> generateEmployeeReport({
    required List<Map<String, dynamic>> employees,
    String company = 'Hiwa Events',
    String? reportDate,
    String? reportPlace,
    String fileName = 'employee_report',
    bool alsoSaveToDisk = true,
  }) async {
    final pdf = pw.Document();
    final number = NumberFormat('#,##0.##');

    double grandTotal = 0;
    for (final e in employees) {
      final t = (e['Total'] ?? 0).toDouble();
      grandTotal += t;
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        build: (context) {
          return [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      company,
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    if (reportPlace != null && reportPlace.trim().isNotEmpty)
                      pw.Text('Place: $reportPlace', style: const pw.TextStyle(fontSize: 10)),
                    if (reportDate != null && reportDate.trim().isNotEmpty)
                      pw.Text('Date: $reportDate', style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
                pw.BarcodeWidget(
                  data: '${DateTime.now().millisecondsSinceEpoch}',
                  barcode: pw.Barcode.qrCode(),
                  width: 48,
                  height: 48,
                ),
              ],
            ),
            pw.SizedBox(height: 12),
            pw.Divider(thickness: 1),
            pw.SizedBox(height: 8),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
              columnWidths: const {
                0: pw.FlexColumnWidth(1.0),
                1: pw.FlexColumnWidth(2.0),
                2: pw.FlexColumnWidth(1.6),
                3: pw.FlexColumnWidth(1.6),
                4: pw.FlexColumnWidth(1.2),
                5: pw.FlexColumnWidth(1.0),
                6: pw.FlexColumnWidth(1.0),
                7: pw.FlexColumnWidth(1.0),
                8: pw.FlexColumnWidth(1.0),
                9: pw.FlexColumnWidth(1.4),
              },
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    for (final h in const ['Sl No','Name','Designation','Place','Wage','Km','TA','OT','Other','Total'])
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(
                          h,
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
                        ),
                      ),
                  ],
                ),
                ...employees.asMap().entries.map((entry) {
                  final i = entry.key + 1;
                  final e = entry.value;
                  String nfmt(dynamic v) => number.format((v ?? 0));
                  return pw.TableRow(
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('$i', style: const pw.TextStyle(fontSize: 8))),
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('${e['Name'] ?? ''}', style: const pw.TextStyle(fontSize: 8))),
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('${e['Designation'] ?? ''}', style: const pw.TextStyle(fontSize: 8))),
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Text('${e['Place'] ?? ''}', style: const pw.TextStyle(fontSize: 8))),
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(nfmt(e['Wage']), style: const pw.TextStyle(fontSize: 8)))),
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Align(alignment: pw.Alignment.center, child: pw.Text(nfmt(e['Km']), style: const pw.TextStyle(fontSize: 8)))),
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(nfmt(e['TA']), style: const pw.TextStyle(fontSize: 8)))),
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(nfmt(e['OT']), style: const pw.TextStyle(fontSize: 8)))),
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(nfmt(e['Other']), style: const pw.TextStyle(fontSize: 8)))),
                      pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(nfmt(e['Total']), style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold)))),
                    ],
                  );
                }),
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey100),
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(3),
                      child: pw.Text('GRAND TOTAL', textAlign: pw.TextAlign.center, style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold)),
                    ),
                    for (int i = 0; i < 8; i++) pw.SizedBox(),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Align(
                        alignment: pw.Alignment.centerRight,
                        child: pw.Text(number.format(grandTotal), style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 12),
            pw.Divider(thickness: 1),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                'Generated on ${DateFormat('yMMMd , HH:mm').format(DateTime.now())}',
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
              ),
            ),
          ];
        },
      ),
    );

    if (alsoSaveToDisk) await _savePdfFile(pdf, fileName);
    await Printing.sharePdf(bytes: await pdf.save(), filename: '$fileName.pdf');
  }

  static Future<void> _savePdfFile(pw.Document pdf, String fileName) async {
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      final status = await Permission.storage.request();
      if (!status.isGranted) return;
    }

    Directory? dir;
    if (kIsWeb) return;
    else if (Platform.isAndroid) dir = await getExternalStorageDirectory();
    else dir = await getApplicationDocumentsDirectory();

    if (dir == null) return;
    final path = '${dir.path}/$fileName.pdf';
    final file = File(path);
    await file.writeAsBytes(await pdf.save());
    debugPrint('PDF saved at: $path');
  }
}

// -----------------------------
// APP UI
// -----------------------------
void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    home: const HomePage(),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final RefreshController _refreshController = RefreshController(initialRefresh: false);

  final dateController = TextEditingController();
  final placeController = TextEditingController();
  final employeeNameController = TextEditingController();
  final designationController = TextEditingController();
  final placeEnterController = TextEditingController();
  final wageController = TextEditingController();
  final distanceController = TextEditingController();
  final otController = TextEditingController();
  final expensesController = TextEditingController();
  final List<Map<String, dynamic>> employeeList = [];

  @override
  void initState() {
    super.initState();
    dateController.text = DateFormat('yMMMd').format(DateTime.now());
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) dateController.text = DateFormat('yMMMd').format(picked);
  }

  void _addEmployee() {
    final wage = double.tryParse(wageController.text) ?? 0;
    final km = double.tryParse(distanceController.text) ?? 0;
    final ot = double.tryParse(otController.text) ?? 0;
    final other = double.tryParse(expensesController.text) ?? 0;
    final ta = km * 2;
    final total = wage + ta + ot + other;

    setState(() {
      employeeList.add({
        'Name': employeeNameController.text.trim(),
        'Designation': designationController.text.trim(),
        'Place': placeEnterController.text.trim(),
        'Wage': wage,
        'Km': km,
        'TA': ta,
        'OT': ot,
        'Other': other,
        'Total': total,
      });

      employeeNameController.clear();
      designationController.clear();
      placeEnterController.clear();
      wageController.clear();
      distanceController.clear();
      otController.clear();
      expensesController.clear();
    });
  }

  Future<void> _exportPdf() async {
    if (employeeList.isEmpty) return;
    await PdfService.generateEmployeeReport(
      employees: employeeList,
      reportDate: dateController.text.trim(),
      reportPlace: placeController.text.trim(),
      fileName: 'employee_report',
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PDF generated')));
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final number = NumberFormat('#,##0.##');

    return Scaffold(
      appBar: AppBar(
        title: Text('Data Entry', style: GoogleFonts.aBeeZee(color: Colors.black, fontWeight: FontWeight.w500)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(BootstrapIcons.file_earmark_pdf_fill, color: Colors.black, size: 20),
            tooltip: 'Export to PDF',
            onPressed: employeeList.isEmpty ? null : _exportPdf,
          ),
        ],
      ),
      backgroundColor:Colors.white,
      body: SingleChildScrollView(
          child: Column(
            children: [

              Row(
                children: [
                  Expanded(child:   _buildTextField('Place', placeController),),
                  Expanded(child: _buildTextField('Date', dateController, readOnly: true, onTap: _pickDate)),
                ],
              ),
              _buildTextField('Employee Name', employeeNameController),
              _buildTextField('Designation', designationController),
              _buildTextField('Place Enter', placeEnterController),
              Row(
                children: [
                  Expanded(child: _buildTextField('Wage', wageController, type: TextInputType.number)),
                  Expanded(child: _buildTextField('Distance (km)', distanceController, type: TextInputType.number)),
                ],
              ),
              _buildTextField('OT', otController, type: TextInputType.number),
              _buildTextField('Other Expenses', expensesController, type: TextInputType.number),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4CAF50),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: _addEmployee,
                  icon: const Icon(Icons.add),
                  label: Text('Add Employee', style: GoogleFonts.lato(color: Colors.white)),
                ),
              ),
              if (employeeList.isNotEmpty)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('SL No')),
                      DataColumn(label: Text('Name')),
                      DataColumn(label: Text('Designation')),
                      DataColumn(label: Text('Place')),
                      DataColumn(label: Text('Wage')),
                      DataColumn(label: Text('Km')),
                      DataColumn(label: Text('TA')),
                      DataColumn(label: Text('OT')),
                      DataColumn(label: Text('Other')),
                      DataColumn(label: Text('Total')),
                    ],
                    rows: employeeList.asMap().entries.map((entry) {
                      final index = entry.key + 1;
                      final emp = entry.value;
                      String nfmt(dynamic v) => number.format((v ?? 0));
                      return DataRow(
                        cells: [
                          DataCell(Text('$index')),
                          DataCell(Text(emp['Name'] ?? '')),
                          DataCell(Text(emp['Designation'] ?? '')),
                          DataCell(Text(emp['Place'] ?? '')),
                          DataCell(Text(nfmt(emp['Wage']))),
                          DataCell(Text(nfmt(emp['Km']))),
                          DataCell(Text(nfmt(emp['TA']))),
                          DataCell(Text(nfmt(emp['OT']))),
                          DataCell(Text(nfmt(emp['Other']))),
                          DataCell(Text(nfmt(emp['Total']))),
                        ],
                      );
                    }).toList(),
                  ),
                ),
            ],
          ),
        ),

    );
  }

  Widget _buildTextField(String hint, TextEditingController controller,
      {TextInputType type = TextInputType.text, bool readOnly = false, VoidCallback? onTap})
  {
    final border = OutlineInputBorder(borderSide: BorderSide(color: Colors.black.withOpacity(0.2)), borderRadius: BorderRadius.circular(10));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        keyboardType: type,
        style: GoogleFonts.lato(textStyle: const TextStyle(fontSize: 14)),
        cursorColor: Colors.grey.shade800,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: Colors.grey.shade100,
          hintStyle: GoogleFonts.lato(color: Colors.black.withOpacity(0.5)),
          border: border,
          focusedBorder: border,
          enabledBorder: border,
        ),
      ),
    );
  }

}
