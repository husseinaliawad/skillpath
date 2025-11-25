import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:skillpath/models/test.dart';

class CertificateService {
  static final CertificateService _instance = CertificateService._internal();
  factory CertificateService() => _instance;
  CertificateService._internal();

  Future<File> generateCertificatePDF(Certificate certificate) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        orientation: pw.PageOrientation.landscape,
        build: (pw.Context context) {
          return pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.blue, width: 3),
            ),
            padding: const pw.EdgeInsets.all(40),
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(
                  'CERTIFICATE OF COMPLETION',
                  style: pw.TextStyle(
                    fontSize: 32,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue,
                  ),
                ),
                pw.SizedBox(height: 30),
                pw.Container(
                  height: 2,
                  width: 200,
                  color: PdfColors.blue,
                ),
                pw.SizedBox(height: 40),
                pw.Text(
                  'This is to certify that',
                  style: pw.TextStyle(fontSize: 16),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  certificate.contractorName.toUpperCase(),
                  style: pw.TextStyle(
                    fontSize: 28,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue,
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  'ID Number: ${certificate.contractorIdNumber}',
                  style: pw.TextStyle(fontSize: 14),
                ),
                pw.SizedBox(height: 30),
                pw.Text(
                  'has successfully completed the Contractor Training & Certification Program',
                  style: pw.TextStyle(fontSize: 16),
                  textAlign: pw.TextAlign.center,
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'for ${certificate.certificationType}',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  'with a score of ${certificate.testScore}%',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 40),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Certificate Number:',
                          style: pw.TextStyle(fontSize: 12),
                        ),
                        pw.Text(
                          certificate.certificateNumber,
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          'Date of Completion:',
                          style: pw.TextStyle(fontSize: 12),
                        ),
                        pw.Text(
                          '${certificate.passDate.day}/${certificate.passDate.month}/${certificate.passDate.year}',
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 60),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 10,
                  ),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.blue),
                    borderRadius: const pw.BorderRadius.all(
                      pw.Radius.circular(5),
                    ),
                  ),
                  child: pw.Text(
                    'CERTIFIED',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    final output = await getApplicationDocumentsDirectory();
    final file = File('${output.path}/certificate_${certificate.id}.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  Future<Uint8List> generateCertificateBytes(Certificate certificate) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        orientation: pw.PageOrientation.landscape,
        build: (pw.Context context) {
          return pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.blue, width: 3),
            ),
            padding: const pw.EdgeInsets.all(40),
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(
                  'CERTIFICATE OF COMPLETION',
                  style: pw.TextStyle(
                    fontSize: 32,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue,
                  ),
                ),
                pw.SizedBox(height: 30),
                pw.Container(
                  height: 2,
                  width: 200,
                  color: PdfColors.blue,
                ),
                pw.SizedBox(height: 40),
                pw.Text(
                  'This is to certify that',
                  style: pw.TextStyle(fontSize: 16),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  certificate.contractorName.toUpperCase(),
                  style: pw.TextStyle(
                    fontSize: 28,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue,
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  'ID Number: ${certificate.contractorIdNumber}',
                  style: pw.TextStyle(fontSize: 14),
                ),
                pw.SizedBox(height: 30),
                pw.Text(
                  'has successfully completed the Contractor Training & Certification Program',
                  style: pw.TextStyle(fontSize: 16),
                  textAlign: pw.TextAlign.center,
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'for ${certificate.certificationType}',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  'with a score of ${certificate.testScore}%',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 40),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Certificate Number:',
                          style: pw.TextStyle(fontSize: 12),
                        ),
                        pw.Text(
                          certificate.certificateNumber,
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          'Date of Completion:',
                          style: pw.TextStyle(fontSize: 12),
                        ),
                        pw.Text(
                          '${certificate.passDate.day}/${certificate.passDate.month}/${certificate.passDate.year}',
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 60),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 10,
                  ),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.blue),
                    borderRadius: const pw.BorderRadius.all(
                      pw.Radius.circular(5),
                    ),
                  ),
                  child: pw.Text(
                    'CERTIFIED',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    return await pdf.save();
  }

  Future<Uint8List> generateOnlineCourseCertificate({
    required String contractorName,
    required String courseTitle,
    required String contractorIdNumber,
    required int quizScore,
    required String certificateNumber,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        orientation: pw.PageOrientation.landscape,
        build: (pw.Context context) {
          return pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.blue, width: 3),
            ),
            padding: const pw.EdgeInsets.all(40),
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(
                  'CERTIFICATE OF COMPLETION',
                  style: pw.TextStyle(
                    fontSize: 28,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue,
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  'This certifies that',
                  style: const pw.TextStyle(fontSize: 16),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  contractorName.toUpperCase(),
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'ID: $contractorIdNumber',
                  style: const pw.TextStyle(fontSize: 12),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  'has successfully completed the online course',
                  style: const pw.TextStyle(fontSize: 16),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  courseTitle,
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  'Quiz Score: $quizScore%',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 30),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      children: [
                        pw.Container(
                          width: 150,
                          height: 1,
                          color: PdfColors.black,
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text('Date', style: const pw.TextStyle(fontSize: 12)),
                        pw.Text(
                          '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      ],
                    ),
                    pw.Column(
                      children: [
                        pw.Container(
                          width: 150,
                          height: 1,
                          color: PdfColors.black,
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text('Authorized Signature', style: const pw.TextStyle(fontSize: 12)),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  'Certificate Number: $certificateNumber',
                  style: pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey600,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    return await pdf.save();
  }

  Future<Uint8List> generateOnlineCourseCertificateBytes({
    required String contractorName,
    required String courseTitle,
    required String contractorIdNumber,
    required int quizScore,
    required String certificateNumber,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        orientation: pw.PageOrientation.landscape,
        build: (pw.Context context) {
          return pw.Stack(
            children: [
              // Background geometric elements - top left corner
              pw.Positioned(
                top: 0,
                left: 0,
                child: pw.Container(
                  width: 150,
                  height: 100,
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#1e5098'),
                    border: pw.Border.all(color: PdfColor.fromHex('#1e5098'), width: 0),
                  ),
                ),
              ),
              
              // Orange accent top left
              pw.Positioned(
                top: 0,
                left: 0,
                child: pw.Container(
                  width: 80,
                  height: 50,
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#f48c06'),
                  ),
                ),
              ),
              
              // Background geometric elements - bottom right corner
              pw.Positioned(
                bottom: 0,
                right: 0,
                child: pw.Container(
                  width: 150,
                  height: 100,
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#1e5098'),
                  ),
                ),
              ),
              
              // Orange accent bottom right
              pw.Positioned(
                bottom: 0,
                right: 0,
                child: pw.Container(
                  width: 80,
                  height: 50,
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#f48c06'),
                  ),
                ),
              ),
              
              // Main content
              pw.Container(
                width: double.infinity,
                height: double.infinity,
                padding: const pw.EdgeInsets.all(50),
                child: pw.Column(
                  children: [
                    // Header
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        // Company logo area (left)
                        pw.Container(
                          width: 120,
                          height: 80,
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(color: PdfColor.fromHex('#1e5098'), width: 2),
                            borderRadius: pw.BorderRadius.circular(10),
                          ),
                          child: pw.Column(
                            mainAxisAlignment: pw.MainAxisAlignment.center,
                            children: [
                              pw.Container(
                                width: 40,
                                height: 40,
                                decoration: pw.BoxDecoration(
                                  color: PdfColor.fromHex('#1e5098'),
                                  shape: pw.BoxShape.circle,
                                ),
                                child: pw.Center(
                                  child: pw.Text(
                                    'SP',
                                    style: pw.TextStyle(
                                      color: PdfColors.white,
                                      fontSize: 18,
                                      fontWeight: pw.FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              pw.SizedBox(height: 5),
                              pw.Text(
                                'SkillPath',
                                style: pw.TextStyle(
                                  fontSize: 10,
                                  fontWeight: pw.FontWeight.bold,
                                  color: PdfColor.fromHex('#1e5098'),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        // Company name (right)
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.end,
                          children: [
                            pw.Text(
                              'الشركة السعودية للكهرباء',
                              style: pw.TextStyle(
                                fontSize: 14,
                                color: PdfColor.fromHex('#1e5098'),
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.Text(
                              'Saudi Electricity Company',
                              style: pw.TextStyle(
                                fontSize: 16,
                                color: PdfColor.fromHex('#1e5098'),
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.Text(
                              'DILIGENTLY SERVING YOU',
                              style: pw.TextStyle(
                                fontSize: 10,
                                color: PdfColor.fromHex('#f48c06'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    
                    pw.SizedBox(height: 40),
                    
                    // Certificate title
                    pw.Text(
                      'Certificate of Completion',
                      style: pw.TextStyle(
                        fontSize: 36,
                        color: PdfColor.fromHex('#1e5098'),
                        fontStyle: pw.FontStyle.italic,
                      ),
                    ),
                    
                    pw.SizedBox(height: 10),
                    
                    pw.Text(
                      'HUMAN RESOURCES DEVELOPMENT',
                      style: pw.TextStyle(
                        fontSize: 16,
                        color: PdfColor.fromHex('#f48c06'),
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    
                    pw.Text(
                      'HEREBY ACKNOWLEDGES',
                      style: pw.TextStyle(
                        fontSize: 16,
                        color: PdfColor.fromHex('#f48c06'),
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    
                    pw.SizedBox(height: 50),
                    
                    // Name and Badge fields
                    pw.Row(
                      children: [
                        // Seal/Medal placeholder
                        pw.Container(
                          width: 120,
                          height: 120,
                          child: pw.Center(
                            child: pw.Container(
                              width: 100,
                              height: 100,
                              decoration: pw.BoxDecoration(
                                color: PdfColor.fromHex('#ffd700'),
                                shape: pw.BoxShape.circle,
                                border: pw.Border.all(color: PdfColor.fromHex('#b8860b'), width: 3),
                              ),
                              child: pw.Center(
                                child: pw.Column(
                                  mainAxisAlignment: pw.MainAxisAlignment.center,
                                  children: [
                                    pw.Text(
                                      'CERTIFIED',
                                      style: pw.TextStyle(
                                        fontSize: 10,
                                        fontWeight: pw.FontWeight.bold,
                                        color: PdfColor.fromHex('#b8860b'),
                                      ),
                                    ),
                                    pw.Container(
                                      width: 30,
                                      height: 30,
                                      decoration: pw.BoxDecoration(
                                        color: PdfColor.fromHex('#1e5098'),
                                        shape: pw.BoxShape.circle,
                                      ),
                                      child: pw.Center(
                                        child: pw.Text(
                                          'SP',
                                          style: pw.TextStyle(
                                            color: PdfColors.white,
                                            fontSize: 12,
                                            fontWeight: pw.FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    pw.Text(
                                      'EXCELLENCE',
                                      style: pw.TextStyle(
                                        fontSize: 8,
                                        fontWeight: pw.FontWeight.bold,
                                        color: PdfColor.fromHex('#b8860b'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        
                        pw.SizedBox(width: 40),
                        
                        // Name and Badge fields
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              // NAME field
                              pw.Row(
                                children: [
                                  pw.Text(
                                    'NAME:',
                                    style: pw.TextStyle(
                                      fontSize: 18,
                                      color: PdfColor.fromHex('#1e5098'),
                                      fontWeight: pw.FontWeight.bold,
                                    ),
                                  ),
                                  pw.SizedBox(width: 10),
                                  pw.Expanded(
                                    child: pw.Container(
                                      height: 2,
                                      color: PdfColor.fromHex('#1e5098'),
                                    ),
                                  ),
                                ],
                              ),
                              pw.SizedBox(height: 5),
                              pw.Text(
                                contractorName.toUpperCase(),
                                style: pw.TextStyle(
                                  fontSize: 20,
                                  color: PdfColor.fromHex('#1e5098'),
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                              
                              pw.SizedBox(height: 25),
                              
                              // BADGE NO field
                              pw.Row(
                                children: [
                                  pw.Text(
                                    'BADGE NO.:',
                                    style: pw.TextStyle(
                                      fontSize: 18,
                                      color: PdfColor.fromHex('#1e5098'),
                                      fontWeight: pw.FontWeight.bold,
                                    ),
                                  ),
                                  pw.SizedBox(width: 10),
                                  pw.Expanded(
                                    child: pw.Container(
                                      height: 2,
                                      color: PdfColor.fromHex('#1e5098'),
                                    ),
                                  ),
                                ],
                              ),
                              pw.SizedBox(height: 5),
                              pw.Text(
                                contractorIdNumber,
                                style: pw.TextStyle(
                                  fontSize: 18,
                                  color: PdfColor.fromHex('#1e5098'),
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    pw.SizedBox(height: 40),
                    
                    // Recognition text
                    pw.Text(
                      'IN RECOGNITION OF SATISFACTORY COMPLETION OF',
                      style: pw.TextStyle(
                        fontSize: 16,
                        color: PdfColor.fromHex('#f48c06'),
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                    
                    pw.SizedBox(height: 20),
                    
                    pw.Text(
                      courseTitle.toUpperCase(),
                      style: pw.TextStyle(
                        fontSize: 18,
                        color: PdfColor.fromHex('#1e5098'),
                        fontWeight: pw.FontWeight.bold,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                    
                    pw.Spacer(),
                    
                    // Footer
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'DATE : From ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year} To ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                              style: pw.TextStyle(
                                fontSize: 12,
                                color: PdfColor.fromHex('#1e5098'),
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.SizedBox(height: 5),
                            pw.Text(
                              'Organized by: SEC Higher Institute -',
                              style: pw.TextStyle(
                                fontSize: 12,
                                color: PdfColor.fromHex('#1e5098'),
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.end,
                          children: [
                            pw.Text(
                              'Quiz Score: $quizScore%',
                              style: pw.TextStyle(
                                fontSize: 12,
                                color: PdfColor.fromHex('#1e5098'),
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.SizedBox(height: 5),
                            pw.Text(
                              'Certificate No: $certificateNumber',
                              style: pw.TextStyle(
                                fontSize: 10,
                                color: PdfColors.grey600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    return await pdf.save();
  }
}