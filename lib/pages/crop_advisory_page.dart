import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:csv/csv.dart';
import 'package:translator/translator.dart'; // ✅ Google Translate package
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class CropAdvisoryPage extends StatefulWidget {
  const CropAdvisoryPage({super.key});

  @override
  State<CropAdvisoryPage> createState() => _CropAdvisoryPageState();
}

class _CropAdvisoryPageState extends State<CropAdvisoryPage> {
  List<Map<String, String>> _qaList = [];
  bool _loading = true;
  String? _errorMessage;
  final translator = GoogleTranslator(); // ✅ Create translator instance

  final String sheetUrl =
      "https://docs.google.com/spreadsheets/d/e/2PACX-1vQzf2g1sz4AtV160xPmVuMsAk0rg_wIYI914FFPpy9vNjHCJOGUOErOcGLKYg_4jYp6XoP1URAk6UxP/pub?gid=0&single=true&output=csv";

  @override
  void initState() {
    super.initState();
    fetchQA();
  }

  Future<void> fetchQA() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final response = await http.get(Uri.parse(sheetUrl));
      if (response.statusCode == 200) {
        final csvData = const Utf8Decoder().convert(response.bodyBytes);
        List<List<dynamic>> rows = const CsvToListConverter().convert(csvData);
        // Skip header and filter out empty rows where the question is missing.
        final dataRows = rows.skip(1).where((row) {
          return row.isNotEmpty && row.length > 16 && row[16].toString().trim().isNotEmpty;
        }).toList();

        // Batch translation for better performance
        List<Future<Map<String, String>>> translationFutures = [];

        for (var row in dataRows) {
          translationFutures.add(_translateRow(row));
        }

        _qaList = await Future.wait(translationFutures);

      } else {
        throw Exception('Failed to load data from the sheet. Status code: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint("Error fetching data: $e");
      if (mounted) {
        setState(() {
          _errorMessage = "Failed to load Q&A. Please check your connection and try again.";
        });
      }
    }

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  Future<Map<String, String>> _translateRow(List<dynamic> row) async {
    final questionEn = row.length > 16 ? row[16].toString() : '';
    final answerEn = row.length > 20 ? row[20].toString() : '';

    Future<String> translate(String text, String lang, String fallback) async {
      if (fallback.isNotEmpty) return fallback;
      if (text.isEmpty) return '';
      try {
        return (await translator.translate(text, from: 'en', to: lang)).text;
      } catch (e) {
        debugPrint("Translation error to '$lang': $e");
        return text; // Fallback to English on error
      }
    }

    // Run translations in parallel for a single row to improve performance
    final results = await Future.wait([
      translate(questionEn, 'hi', row.length > 17 ? row[17].toString() : ''), 
      translate(answerEn, 'hi', row.length > 21 ? row[21].toString() : ''),
      translate(questionEn, 'pa', row.length > 18 ? row[18].toString() : ''),
      translate(answerEn, 'pa', row.length > 22 ? row[22].toString() : ''),
      translate(questionEn, 'ta', row.length > 19 ? row[19].toString() : ''),
      translate(answerEn, 'ta', row.length > 23 ? row[23].toString() : ''),
    ]);

    return {
      'category': row.length > 15 ? row[15].toString() : 'General',
      'question_en': questionEn,
      'answer_en': answerEn,
      'question_hi': results[0],
      'answer_hi': results[1],
      'question_pa': results[2],
      'answer_pa': results[3],
      'question_ta': results[4],
      'answer_ta': results[5],
    };
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final langCode = appProvider.currentLocale.languageCode;

    String getTranslatedText(Map<String, String> qa, String key, String lang) {
      // Try to get the text for the current language
      String? text = qa['${key}_$lang'];
      // If not available or empty, fallback to English
      if (text == null || text.isEmpty) {
        text = qa['${key}_en'];
      }
      return text ?? '';
    }

    return Scaffold(
      appBar: AppBar(title: Text(appProvider.translate('qa_title')), backgroundColor: Colors.green),
      body: _loading
          ? const Center(child: CircularProgressIndicator.adaptive())
          : _errorMessage != null
              ? _buildErrorWidget()
              : RefreshIndicator(
                  onRefresh: fetchQA,
                  child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _qaList.length,
                  itemBuilder: (context, index) {
                    final qa = _qaList[index];
                    final question = getTranslatedText(qa, 'question', langCode);
                    final answer = getTranslatedText(qa, 'answer', langCode);

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ExpansionTile(
                        leading: const Icon(Icons.question_answer, color: Colors.green),
                        title: Text(
                          question,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text("Category: ${qa['category']}"),
                        children: [
                          ListTile(
                            title: Text(answer),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, color: Colors.grey, size: 60),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: fetchQA,
              icon: const Icon(Icons.refresh),
              label: const Text("Try Again"),
            ),
          ],
        ),
      ),
    );
  }
}
