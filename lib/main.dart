import 'dart:io';
import 'dart:convert';
import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:permission_handler/permission_handler.dart';
import 'package:printing/printing.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
                      pw.Text(
                        'Place: $reportPlace',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    if (reportDate != null && reportDate.trim().isNotEmpty)
                      pw.Text(
                        'Date: $reportDate',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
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
                    for (final h in const [
                      'Sl No',
                      'Name',
                      'Designation',
                      'Place',
                      'Wage',
                      'Km',
                      'TA',
                      'OT',
                      'Other',
                      'Total',
                    ])
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(
                          h,
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                          ),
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
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(
                          '$i',
                          style: const pw.TextStyle(fontSize: 8),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(
                          '${e['Name'] ?? ''}',
                          style: const pw.TextStyle(fontSize: 8),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(
                          '${e['Designation'] ?? ''}',
                          style: const pw.TextStyle(fontSize: 8),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(
                          '${e['Place'] ?? ''}',
                          style: const pw.TextStyle(fontSize: 8),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Align(
                          alignment: pw.Alignment.centerRight,
                          child: pw.Text(
                            nfmt(e['Wage']),
                            style: const pw.TextStyle(fontSize: 8),
                          ),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Align(
                          alignment: pw.Alignment.center,
                          child: pw.Text(
                            nfmt(e['Km']),
                            style: const pw.TextStyle(fontSize: 8),
                          ),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Align(
                          alignment: pw.Alignment.centerRight,
                          child: pw.Text(
                            nfmt(e['TA']),
                            style: const pw.TextStyle(fontSize: 8),
                          ),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Align(
                          alignment: pw.Alignment.centerRight,
                          child: pw.Text(
                            nfmt(e['OT']),
                            style: const pw.TextStyle(fontSize: 8),
                          ),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Align(
                          alignment: pw.Alignment.centerRight,
                          child: pw.Text(
                            nfmt(e['Other']),
                            style: const pw.TextStyle(fontSize: 8),
                          ),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Align(
                          alignment: pw.Alignment.centerRight,
                          child: pw.Text(
                            nfmt(e['Total']),
                            style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }),
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey100),
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(3),
                      child: pw.Text(
                        'GRAND TOTAL',
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                    for (int i = 0; i < 8; i++) pw.SizedBox(),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Align(
                        alignment: pw.Alignment.centerRight,
                        child: pw.Text(
                          number.format(grandTotal),
                          style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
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
                style: const pw.TextStyle(
                  fontSize: 9,
                  color: PdfColors.grey600,
                ),
              ),
            ),
          ];
        },
      ),
    );

    if (alsoSaveToDisk) await _savePdfFile(pdf, fileName);
    await Printing.sharePdf(bytes: await pdf.save(), filename: '$fileName.pdf');
  }
  static Future<Map<String, dynamic>?> _savePdfFile(
      pw.Document pdf,
      String fileName,
      ) async {
    final bytes = await pdf.save();
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/$fileName${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File(path);
    await file.writeAsBytes(bytes);

    final info = {
      'path': path,
      'name': fileName,
      'date': DateFormat('yMMMd HH:mm').format(DateTime.now()),
    };

    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList('pdf_history') ?? [];
    history.insert(0, jsonEncode(info));
    await prefs.setStringList('pdf_history', history);
    return info;
  }

  // static Future<Map<String, dynamic>?> _savePdfFile(
  //   pw.Document pdf,
  //   String fileName,
  // ) async
  // {
  //   Map<String, dynamic> info;
  //   final bytes = await pdf.save();
  //
  //   if (kIsWeb) {
  //     info = {
  //       'name': fileName,
  //       'date': DateFormat('yMMMd HH:mm').format(DateTime.now()),
  //       'bytes': base64Encode(bytes),
  //       'path': '',
  //     };
  //   } else {
  //     if (Platform.isAndroid || Platform.isIOS) {
  //       final status = await Permission.storage.request();
  //       if (!status.isGranted) return null;
  //     }
  //
  //     final dir =
  //         Platform.isAndroid
  //             ? await getExternalStorageDirectory()
  //             : await getApplicationDocumentsDirectory();
  //
  //     if (dir == null) return null;
  //
  //     final path =
  //         '${dir.path}/$fileName${DateTime.now().millisecondsSinceEpoch}.pdf';
  //     final file = File(path);
  //     await file.writeAsBytes(bytes);
  //
  //     info = {
  //       'path': path,
  //       'name': fileName,
  //       'date': DateFormat('yMMMd HH:mm').format(DateTime.now()),
  //     };
  //   }
  //
  //   final prefs = await SharedPreferences.getInstance();
  //   final history = prefs.getStringList('pdf_history') ?? [];
  //   history.insert(0, jsonEncode(info));
  //   await prefs.setStringList('pdf_history', history);
  //   return info;
  // }
}

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) =>
      MaterialApp(debugShowCheckedModeBanner: false, home: const HomePage());
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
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
  List<Map<String, dynamic>> pdfHistory = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    dateController.text = DateFormat('yMMMd').format(DateTime.now());
    _loadHistory();
    _loadTempEmployees();
  }

  Future<void> _loadTempEmployees() async {
    final prefs = await SharedPreferences.getInstance();
    final dataString = prefs.getString('temp_employees');
    if (dataString == null) return;

    final data = jsonDecode(dataString);
    final timestamp = data['timestamp'] as int;
    final savedTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final diff = DateTime.now().difference(savedTime);

    if (diff.inMinutes <= 10) {
      final List<dynamic> savedList = data['employees'];
      setState(() {
        employeeList.addAll(savedList.map((e) => e as Map<String, dynamic>));
      });
    } else {
      prefs.remove('temp_employees');
    }
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList('pdf_history') ?? [];

    final now = DateTime.now();
    final filtered =
        data.map((e) => jsonDecode(e) as Map<String, dynamic>).where((item) {
          final dateString = item['date'] as String? ?? '';
          try {
            // Parse date in the same format used to save
            final date = DateFormat('yMMMd HH:mm').parse(dateString);
            final diff = now.difference(date);
            return diff.inDays < 1; // keep PDFs less than 1 day old
          } catch (_) {
            return false;
          }
        }).toList();

    // Save filtered history back to SharedPreferences
    final filteredStrings = filtered.map((e) => jsonEncode(e)).toList();
    await prefs.setStringList('pdf_history', filteredStrings);

    setState(() {
      pdfHistory = filtered;
    });
  }

  // Future<void> _loadHistory() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final data = prefs.getStringList('pdf_history') ?? [];
  //   setState(() {
  //     pdfHistory =
  //         data.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
  //   });
  // }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null)
      dateController.text = DateFormat('yMMMd').format(picked);
  }

  void _addEmployee() {
    final wage = double.tryParse(wageController.text) ?? 0;
    final km = double.tryParse(distanceController.text) ?? 0;
    final ot = double.tryParse(otController.text) ?? 0;
    final other = double.tryParse(expensesController.text) ?? 0;
    final ta = km * 2;
    final total = wage + ta + ot + other;

    final newEmployee = {
      'Name': employeeNameController.text.trim(),
      'Designation': designationController.text.trim(),
      'Place': placeEnterController.text.trim(),
      'Wage': wage,
      'Km': km,
      'TA': ta,
      'OT': ot,
      'Other': other,
      'Total': total,
    };

    setState(() {
      employeeList.add(newEmployee);

      employeeNameController.clear();
      designationController.clear();
      placeEnterController.clear();
      wageController.clear();
      distanceController.clear();
      otController.clear();
      expensesController.clear();
    });

    _saveTempEmployees();
  }

  Future<void> _saveTempEmployees() async {
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'employees': employeeList,
    };
    prefs.setString('temp_employees', jsonEncode(data));
  }

  Future<void> _exportPdf() async {
    if (employeeList.isEmpty) return;

    // If we don't have a name yet, ask the user
    if (_lastPdfName == null) {
      final fileName = await _askPdfName(context);
      if (fileName == null || fileName.isEmpty) return;
      _lastPdfName = fileName; // save for future exports
    }

    await PdfService.generateEmployeeReport(
      employees: employeeList,
      reportDate: dateController.text.trim(),
      reportPlace: placeController.text.trim(),
      fileName: _lastPdfName!,
    );

    await _loadHistory();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('PDF "${_lastPdfName!}" generated and saved')),
    );
  }

  // Future<void> _exportPdf() async {
  //   if (employeeList.isEmpty) return;
  //
  //   await PdfService.generateEmployeeReport(
  //     employees: employeeList,
  //     reportDate: dateController.text.trim(),
  //     reportPlace: placeController.text.trim(),
  //     fileName: 'employee_report',
  //   );
  //
  //   await _loadHistory();
  //   if (!mounted) return;
  //   ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('PDF generated and saved')));
  // }

  Widget _buildTextField(
    String hint,
    TextEditingController controller, {
    TextInputType type = TextInputType.text,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    final border = OutlineInputBorder(
      borderSide: BorderSide(color: Colors.black.withOpacity(0.2)),
      borderRadius: BorderRadius.circular(10),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        keyboardType: type,
        style: GoogleFonts.lato(textStyle: const TextStyle(fontSize: 14,fontWeight: FontWeight.bold)),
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

  Widget _buildDataEntryTab() {
    final number = NumberFormat('#,##0.##');
    return SingleChildScrollView(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildTextField('Place', placeController)),
              Expanded(
                child: _buildTextField(
                  'Date',
                  dateController,
                  readOnly: true,
                  onTap: _pickDate,
                ),
              ),
            ],
          ),
          _buildTextField('Employee Name', employeeNameController),
          _buildTextField('Designation', designationController),
          _buildTextField('Place Enter', placeEnterController),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  'Wage',
                  wageController,
                  type: TextInputType.number,
                ),
              ),
              Expanded(
                child: _buildTextField(
                  'Distance (km)',
                  distanceController,
                  type: TextInputType.number,
                ),
              ),
            ],
          ),
          _buildTextField('OT', otController, type: TextInputType.number),
          _buildTextField(
            'Other Expenses',
            expensesController,
            type: TextInputType.number,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: _addEmployee,
                icon: const Icon(Icons.add),
                label: Text('Add Employee', style: GoogleFonts.lato()),
              ),
              // const SizedBox(width: 16),
              // ElevatedButton.icon(
              //   style: ElevatedButton.styleFrom(
              //     backgroundColor: Colors.red,
              //     foregroundColor: Colors.white,
              //     padding: const EdgeInsets.symmetric(
              //       horizontal: 28,
              //       vertical: 14,
              //     ),
              //     shape: RoundedRectangleBorder(
              //       borderRadius: BorderRadius.circular(8),
              //     ),
              //   ),
              //   onPressed: () {
              //     setState(() {
              //       employeeList.clear();
              //     });
              //     SharedPreferences.getInstance().then(
              //       (prefs) => prefs.remove('temp_employees'),
              //     );
              //   },
              //   icon: const Icon(Icons.clear),
              //   label: Text('Clear Data', style: GoogleFonts.lato()),
              // ),
            ],
          ),
          const SizedBox(height: 16),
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
                rows:
                    employeeList.asMap().entries.map((entry) {
                      final index = entry.key;
                      final emp = entry.value;

                      String nfmt(dynamic v) =>
                          NumberFormat('#,##0.##').format((v ?? 0));

                      return DataRow(
                        cells: [
                          DataCell(Text('${index + 1}')),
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
                        onLongPress: () {
                          employeeNameController.text = emp['Name'];
                          designationController.text = emp['Designation'];
                          placeEnterController.text = emp['Place'];
                          wageController.text = emp['Wage'].toString();
                          distanceController.text = emp['Km'].toString();
                          otController.text = emp['OT'].toString();
                          expensesController.text = emp['Other'].toString();

                          setState(() {
                            employeeList.removeAt(index);
                          });
                        },
                      );
                    }).toList(),
              ),
            ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    return ListView.builder(
      itemCount: pdfHistory.length,
      itemBuilder: (context, index) {
        final item = pdfHistory[index];
        return ListTile(
          leading: const Icon(
            BootstrapIcons.file_earmark_pdf,
            color: Colors.red,
          ),
          title: Text(item['name']),
          subtitle: Text(item['date']),
          trailing: IconButton(
            icon: const Icon(Icons.open_in_new),
            onPressed: () async {
              if (kIsWeb) {
                if ((item['bytes'] ?? '').isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Cannot open PDF on web')),
                  );
                  return;
                }
                final bytes = base64Decode(item['bytes']);
                await Printing.layoutPdf(onLayout: (_) => bytes);
              } else {
                final path = item['path'] ?? '';
                if (path.isEmpty) return;
                final file = File(path);
                if (await file.exists()) {
                  await Printing.layoutPdf(onLayout: (_) => file.readAsBytes());
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('File not found')),
                  );
                }
              }
            },
          ),
        );
      },
    );
  }

  String? _lastPdfName; // stores last entered PDF name

  Future<String?> _askPdfName(BuildContext context) async {
    final controller = TextEditingController(text: 'employee_report');

    return showDialog<String>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Enter PDF Name'),
            content: TextField(
              controller: controller,
              decoration: const InputDecoration(hintText: 'PDF Name'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  final name = controller.text.trim();
                  if (name.isNotEmpty) Navigator.of(ctx).pop(name);
                },
                child: const Text('Save'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: AnimatedBuilder(
          animation: _tabController,
          builder: (context, _) {
            final title =
                _tabController.index == 0 ? ' Data Entry' : 'Pdf History';
            return Text(
                  title,
                  key: ValueKey(title),
                  style: GoogleFonts.aBeeZee(color: Colors.black),
                )
                .animate()
                .fade(duration: 300.ms)
                .slideY(begin: 0.5, end: 0, curve: Curves.easeIn);
          },
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                employeeList.clear();
              });
              SharedPreferences.getInstance().then(
                (prefs) => prefs.remove('temp_employees'),
              );
            },
            icon: Icon(Icons.clear_outlined),
          ),
          _tabController.index == 0
              ? IconButton(
                icon: const Icon(
                  BootstrapIcons.file_earmark_pdf_fill,
                  color: Colors.black,
                ),
                tooltip: 'Export to PDF',
                onPressed: employeeList.isEmpty ? null : _exportPdf,
              )
              : const SizedBox(),
        ],
        backgroundColor: Colors.white,
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildDataEntryTab(), _buildHistoryTab()],
      ),
    );
  }
}
