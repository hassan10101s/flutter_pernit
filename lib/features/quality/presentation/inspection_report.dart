import 'dart:convert';
import 'dart:io';
import 'package:barcode/barcode.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import '../../../core/di/dependency_injection.dart';
import '../../../core/constants/permissions.dart';
import '../../../core/network/api_constants.dart';
import '../../../design_system/feedback/pernit_feedback.dart';
import '../../../design_system/utils/permission_helpers.dart';

String inspectionHtml(Map data, String template, List<int> font) {
  String e(dynamic v) =>
      const HtmlEscape().convert(v == null || v == '' ? '—' : v.toString());
  String number(dynamic v) => e(v)
      .replaceFirstMapped(RegExp(r'(\.\d*?)0+$'), (m) => m[1]!)
      .replaceFirst(RegExp(r'\.$'), '');
  String date(dynamic v) =>
      e(DateTime.tryParse('$v')?.toLocal().toString().split('.').first);
  String field(String label, dynamic v) =>
      '<div><label>$label</label>${e(v)}</div>';
  final code = data['code'].toString();
  final svg = Barcode.qrCode().toSvg(
    code,
    width: 104,
    height: 104,
    drawText: false,
  );
  final product = data.containsKey('revision');
  final decision =
      const {
        'accepted': 'قبول',
        'release': 'إفراج',
        'rejected': 'رفض',
        'partial_rejected': 'رفض جزئي',
        'partially_rejected': 'رفض جزئي',
        'accepted_with_follow_up': 'قبول مع متابعة',
        'quarantine': 'حجز',
      }[data['decision']] ??
      data['decision'];
  final body = StringBuffer(
    '''<header><div><small>QUALITY CONTROL</small><h1>محضر فحص ${product ? 'منتج نهائي' : 'خامة'}</h1><p>${e(data['item'])}</p></div><aside>$svg${e(code)}</aside></header>
 <section>${field(product ? 'أمر الإنتاج' : 'أمر الشراء', data['reference'])}${product ? field('المخزن', data['warehouse']) : field('التشغيلة', data['lot'])}${product ? field('عبوات مقبولة', data['accepted']) + field('عبوات مرفوضة', data['rejected']) + field('مراجعة', data['revision']) : ''}</section>''',
  );
  for (final s in data['samples']) {
    body.write(
      '''<h3>العينة ${e(s['number'])}</h3><table><thead><tr><th>الاختبار</th><th>النتيجة</th><th>الوحدة</th><th>الطبيعي</th><th>حدود الرفض</th><th>التقييم</th><th>وقت القياس</th></tr></thead><tbody>''',
    );
    for (final r in s['rows']) {
      final verdict = r['is_rejected'] == true
          ? '<em>خارج حدود الرفض</em>'
          : r['is_within_range'] == false
          ? '<em>خارج الطبيعي</em>'
          : r['is_within_range'] == true
          ? '<b>مطابق</b>'
          : '—';
      String range(String k) => r['${k}_min'] == null && r['${k}_max'] == null
          ? '—'
          : '${number(r['${k}_min'])} – ${number(r['${k}_max'])}';
      body.write(
        '''<tr><td>${e(r['name'] ?? '#${r['parameter_id'] ?? r['physical_parameter_id']}')}</td><td dir="ltr">${number(r['value'])}</td><td>${e(r['unit'])}</td><td dir="ltr">${range('normal')}</td><td dir="ltr">${range('rejected')}</td><td>$verdict</td><td dir="ltr">${date(r['measured_at'])}</td></tr>''',
      );
    }
    body.write('</tbody></table>');
  }
  body.write(
    '''<footer><div><label>قرار الجودة</label><h2>${e(decision)}</h2></div>${field('اعتمد بواسطة', data['checked_by'])}${field('تاريخ القرار', date(data['checked_at']))}</footer><section>${field('الملاحظات وأسباب القرار', data['notes'])}</section><label>تُعرض الحدود المسجلة فقط. تشير الشرطة إلى بيانات غير متاحة.</label>''',
  );
  return template
      .replaceFirst('@@font', base64Encode(font))
      .replaceFirst('@@content', body.toString());
}

Future<Uint8List> inspectionPdf(String html) async {
  if (Platform.isAndroid || Platform.isIOS || Platform.isMacOS) {
    // ignore: deprecated_member_use
    return Printing.convertHtml(html: html, format: PdfPageFormat.a4);
  }
  final dir = await Directory.systemTemp.createTemp('inspection-');
  try {
    final input = await File('${dir.path}/inspection.html').writeAsString(html);
    final pdf = File('${dir.path}/inspection.pdf');
    final browsers = Platform.isWindows
        ? [
            for (final root in [
              'ProgramFiles',
              'ProgramFiles(x86)',
              'LOCALAPPDATA',
            ])
              for (final exe in [
                'Microsoft/Edge/Application/msedge.exe',
                'Google/Chrome/Application/chrome.exe',
              ])
                '${Platform.environment[root]}/$exe',
          ]
        : ['/usr/bin/chromium', '/usr/bin/google-chrome'];
    for (final browser in browsers) {
      if (!File(browser).existsSync()) continue;
      final process = await Process.start(browser, [
        '--headless',
        '--disable-gpu',
        '--no-first-run',
        '--no-pdf-header-footer',
        '--user-data-dir=${dir.path}/profile',
        '--print-to-pdf=${pdf.absolute.path}',
        input.uri.toString(),
      ]);
      process.stdout.drain<void>();
      process.stderr.drain<void>();
      await process.exitCode.timeout(
        const Duration(seconds: 35),
        onTimeout: () {
          process.kill();
          return -1;
        },
      );
      if (await pdf.exists()) return await pdf.readAsBytes();
    }
    throw UnsupportedError('Chrome / Edge');
  } finally {
    try {
      await dir.delete(recursive: true);
    } on FileSystemException {
      /*Browser profile may still be locked.*/
    }
  }
}

class InspectionButton extends StatefulWidget {
  final int id;
  final bool raw;
  const InspectionButton({required this.id, this.raw = false, super.key});
  @override
  State<InspectionButton> createState() => _InspectionButtonState();
}

class _InspectionButtonState extends State<InspectionButton> {
  bool busy = false;
  @override
  Widget build(BuildContext context) {
    if (!hasPermission(Permissions.printInspectionReport) ||
        !hasPermission(
          widget.raw
              ? 'erpsystem.view_qualitycheckrawmaterial'
              : Permissions.viewProductQualityDecision,
        )) {
      return const SizedBox.shrink();
    }
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return IconButton(
      key: ValueKey(
        'print-inspection-${widget.raw ? "raw" : "product"}-${widget.id}',
      ),
      tooltip: ar ? 'محضر الفحص' : 'Inspection report',
      icon: busy
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.description_outlined),
      onPressed: busy
          ? null
          : () async {
              setState(() => busy = true);
              try {
                final url = widget.raw
                    ? ApiConstants.receivedRawMaterials
                    : ApiConstants.finishedGoodsBatches;
                final data = (await sl<Dio>().get<Map>(
                  '$url${widget.id}/inspection-report/',
                )).data!;
                final html = inspectionHtml(
                  data,
                  await rootBundle.loadString(
                    'assets/templates/inspection.html',
                  ),
                  (await rootBundle.load(
                    'assets/fonts/Cairo-Bold.ttf',
                  )).buffer.asUint8List(),
                );
                final bytes = await inspectionPdf(html);
                if (context.mounted) {
                  await Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => Scaffold(
                        appBar: AppBar(
                          title: Text(ar ? 'محضر الفحص' : 'Inspection report'),
                        ),
                        body: PdfPreview(
                          build: (_) => bytes,
                          canChangePageFormat: false,
                          canChangeOrientation: false,
                          allowPrinting: true,
                          canDebug: false,
                          pdfFileName:
                              'QC-${widget.raw ? "RM" : "FG"}-${widget.id}.pdf',
                        ),
                      ),
                    ),
                  );
                }
              } catch (err) {
                if (context.mounted) {
                  PernitFeedback.error(
                    context,
                    err is DioException
                        ? '${err.response?.statusCode ?? ""} ${ar ? "تعذر جلب قرار الجودة المعتمد" : "Cannot load the final decision"}'
                        : ar
                        ? 'تعذر إنشاء PDF. تحقق من توفر متصفح للطباعة'
                        : 'Cannot create PDF. Check browser availability.',
                  );
                }
              } finally {
                if (mounted) setState(() => busy = false);
              }
            },
    );
  }
}
