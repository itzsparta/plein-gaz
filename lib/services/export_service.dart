import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../models/trip.dart';

class ExportService {
  static List<List<dynamic>> buildCsvRows(List<Trip> trips) {
    final fmt = DateFormat('dd/MM/yyyy');
    return [
      [
        'Date',
        'Km',
        'Litres',
        'Prix/L (€)',
        'Station',
        'Coût (€)',
        'Carburant',
        'Plein complet',
        'Odomètre (km)',
        'Note',
      ],
      ...trips.map(
        (t) => [
          fmt.format(t.date),
          t.km.toString(),
          t.litres.toStringAsFixed(2),
          t.priceLitre.toStringAsFixed(3),
          t.stationName ?? '',
          t.cost.toStringAsFixed(2),
          t.fuel,
          t.fullTank ? 'Oui' : 'Non',
          t.odometer?.toStringAsFixed(0) ?? '',
          t.note ?? '',
        ],
      ),
    ];
  }

  Future<void> exportCsv(List<Trip> trips) async {
    final content = csv.encode(buildCsvRows(trips));
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/plein_gaz_trajets.csv');
    await file.writeAsString(content, encoding: utf8);
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
  }

  Future<void> exportPdf(List<Trip> trips, {String vehicleName = ''}) async {
    final pdf = pw.Document();
    final fmt = DateFormat('dd/MM/yyyy');
    final totalKm = trips.fold(0.0, (s, t) => s + t.km);
    final totalCost = trips.fold(0.0, (s, t) => s + t.cost);
    final avgConso = trips.isEmpty
        ? 0.0
        : trips.fold(0.0, (s, t) => s + t.consoL100) / trips.length;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (ctx) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              'Plein Gaz — Trajets',
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
            ),
          ),
          if (vehicleName.isNotEmpty) pw.Text('Véhicule : $vehicleName'),
          if (trips.isNotEmpty)
            pw.Text(
              'Période : ${fmt.format(trips.last.date)} → ${fmt.format(trips.first.date)}',
            ),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: ['Date', 'Km', 'Litres', 'Prix/L', 'Station', 'Coût'],
            data: trips
                .map(
                  (t) => [
                    fmt.format(t.date),
                    '${t.km} km',
                    '${t.litres.toStringAsFixed(2)} L',
                    '${t.priceLitre.toStringAsFixed(3)} €/L',
                    t.stationName ?? '-',
                    '${t.cost.toStringAsFixed(2)} €',
                  ],
                )
                .toList(),
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            'Total : ${totalKm.toStringAsFixed(0)} km — ${totalCost.toStringAsFixed(2)} €',
          ),
          pw.Text('Conso moyenne : ${avgConso.toStringAsFixed(1)} L/100km'),
        ],
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'plein_gaz_trajets.pdf',
    );
  }
}
