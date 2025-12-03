import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../providers/app_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class VoiceAssistantPage extends StatefulWidget {
  const VoiceAssistantPage({super.key});

  @override
  State<VoiceAssistantPage> createState() => _VoiceAssistantPageState(); 
}

class _VoiceAssistantPageState extends State<VoiceAssistantPage> {
  bool _isAnimating = false;
  String _questionText = '';
  String _responseText = '';
  final FlutterTts flutterTts = FlutterTts();

  // Mock Q&A data. In a real app, this would come from a shared service or database.
  late Map<String, Map<String, String>> _qaData;

  @override
  void initState() {
    super.initState();
    // didChangeDependencies will be called once after initState,
    // so we can initialize data there.
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    _initializeQaData(appProvider);
  }
  
  /// This method simulates a process and shows a random Q&A.
  void _showRandomQa() async {
    if (_isAnimating) {
      return;
    }

    setState(() {
      _isAnimating = true;
      _questionText = '';
      _responseText = '';
    });

    // Wait for the animation duration. You can change this to 10 seconds.
    // Duration(seconds: 10)
    await Future.delayed(const Duration(seconds: 3));

    // If the widget was removed from the tree during the delay, do not proceed.
    if (!mounted) return;

    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final langCode = appProvider.currentLocale.languageCode;
    final qaMapForLang = _qaData[langCode];

    if (qaMapForLang != null && qaMapForLang.isNotEmpty ) {
      // Get a random question
      final random = Random();
      final randomIndex = random.nextInt(qaMapForLang.length);
      final randomQuestion = qaMapForLang.keys.elementAt(randomIndex);
      final randomAnswer = qaMapForLang[randomQuestion]!;

      if (mounted) {
        setState(() {
          _questionText = randomQuestion;
          _responseText = randomAnswer ;
          _speakResponse(randomAnswer);
          _isAnimating = false;
        });
      }
    }  else {
      // Handle case where no Q&A is available for the language
      if (mounted) {
        setState(() {
          _questionText = '';
          _responseText = appProvider.translate('ai_response_default');
          _isAnimating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final theme = Theme.of(context);

    final displayText = _isAnimating
        ? appProvider.translate('getting_info')
        : _questionText.isNotEmpty
            ? '${appProvider.translate('you_asked')}: "$_questionText"'
            : appProvider.translate('tap_mic_to_ask');

    return Scaffold(
      appBar: AppBar(
        title: Text(appProvider.translate('qa_title')), // 🔹 Updated title
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Display Area
            Column(
              children: [
                Text(
                  displayText,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (_responseText.isNotEmpty) ...[
                  const SizedBox(height: 30),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _responseText,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ],
            ),

            // 🔹 Mic + Phone in Row
            // inside build()
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  GestureDetector(
                    onTap: _isAnimating
                        ? null
                        : () {
                            _showRandomQa();
                            setState(() {});
                          },
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor:
                              _isAnimating ? Colors.red[400] : Colors.deepPurple,
                          child: Icon(
                            _isAnimating ? Icons.hourglass_top : Icons.mic_none,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(appProvider.translate('ai')),
                      ],
                    ),
                  ),
                ],
              ),

              // 🔹 Phone Button – show only if not animating
              if (!_isAnimating) 
                Column(
                  children: [
                    GestureDetector(
                      onTap: _makePhoneCall,
                      child: const CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.green,
                        child: Icon(Icons.phone, color: Colors.white, size: 50),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(appProvider.translate('customer_care')),
                  ],
                ),
            ],
          ),
            // Helper Text
            Text(
              appProvider.translate('voice_assistant_helper'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
   Future _speakResponse(String text) async {
    await flutterTts.setLanguage("en-IN");
    await flutterTts.setPitch(1);
    await flutterTts.speak(text);
  }

  void _initializeQaData(AppProvider appProvider) {
    _qaData = {
      'en': {
        'Which crop should I grow this season in Punjab?': 'Based on your location and season, Wheat, Rice, and Cotton are suitable.',
        'What is the ideal sowing time for wheat?': 'Mid-October to mid-November is ideal.',
        'What fertilizers should I use for rice?': 'Apply 80 kg/ha Nitrogen, 40 kg/ha Phosphorus, 30 kg/ha Potassium.',
        'How often should I water rice?': 'Maintain flooded fields for 25–30 days, then alternate wet-dry cycles.',
        'When is cotton sowing season in Punjab?': 'Mid-April to end of May is ideal.',
        'How can I prevent pests in cotton?': 'Use pheromone traps, neem sprays, and crop rotation.',
        'When should I plant sugarcane in Punjab?': 'Best planting time is from February to April.',
        'Which crop is suitable for Kharif season in Punjab?': 'Maize, Rice, and Cotton are suitable.',
        'What is the best sowing period for barley in Punjab?': 'Mid-October to mid-November is ideal.',
        'When should I sow mustard in Punjab?': 'October to November is ideal.',
        'Which pulses are suitable for Punjab Rabi season?': 'Gram, Lentils, and Chickpeas are suitable.',
        'How to increase tomato yield in Punjab?': 'Use good quality seeds, balanced fertilizers, and proper irrigation.',
        'How to know if potatoes are healthy?': 'Look for firm, disease-free tubers and green leaves.',
      },
      'hi': {
        'इस मौसम में पंजाब में कौन सा फसल उगाऊँ?': 'आपके क्षेत्र और मौसम के अनुसार, गेहूँ, धान और कपास उपयुक्त हैं।',
        'गेहूँ बोने का आदर्श समय क्या है?': 'अक्टूबर मध्य से नवम्बर मध्य।',
        'धान के लिए कौन सा उर्वरक उपयोग करूँ?': '80 कि.ग्रा/हेक्टेयर नाइट्रोजन, 40 कि.ग्रा/हेक्टेयर फॉस्फोरस, 30 कि.ग्रा/हेक्टेयर पोटैशियम।',
        'धान को कितनी बार पानी दूँ?': 'खेतों को पानी में डुबोए रखें; 25–30 दिन बाद सूखा-गीला चक्र अपनाएँ।',
        'पंजाब में कपास की बुवाई कब होती है?': 'अप्रैल मध्य से मई अंत तक उपयुक्त है।',
        'कपास में कीट कैसे रोकें?': 'फ़ेरोमोन ट्रैप, नीम का छिड़काव और फसल चक्र अपनाएँ।',
        'पंजाब में गन्ना कब लगाएँ?': 'फरवरी से अप्रैल तक सर्वोत्तम है।',
        'पंजाब में खरीफ मौसम के लिए कौन सी फसल उपयुक्त है?': 'मक्का, धान और कपास उपयुक्त हैं।',
        'पंजाब में जौ बोने का सबसे अच्छा समय क्या है?': 'अक्टूबर मध्य से नवम्बर मध्य उपयुक्त है।',
        'पंजाब में सरसों कब बोएँ?': 'अक्टूबर से नवम्बर तक उपयुक्त है।',
        'पंजाब में रबी मौसम के लिए कौन सी दालें उपयुक्त हैं?': 'चना, मसूर और हरी चना उपयुक्त हैं।',
        'पंजाब में टमाटर की उपज कैसे बढ़ाएँ?': 'अच्छे बीज, संतुलित उर्वरक और उचित सिंचाई करें।',
        'आलू स्वस्थ हैं या कैसे पता करें?': 'मजबूत, रोगमुक्त आलू और हरी पत्तियाँ देखें।',
      },
      'ta': {
        'இந்த பருவத்தில் பஞ்சாபில் எந்த பயிர் வளர்ப்பது சிறந்தது?': 'உங்கள் இடமும் பருவமும் பொருத்து, கோதுமை, அரிசி மற்றும் பருத்தி பயிர்கள் பொருத்தமாகும்.',
        'கோதுமை விதைக்கும் சிறந்த காலம் எப்போது?': 'அக்டோபர் நடுவிலிருந்து நவம்பர் நடுவரை சிறந்ததாகக் கருதலாம்.',
        'அரிசிக்கு எந்த உரம் பயன்படுத்த வேண்டும்?': '80 கி.கி/ஹேக்டார் நைட்ரஜன், 40 கி.கி/ஹேக்டார் பாஸ்பரஸ், 30 கி.கி/ஹேக்டார் பொட்டாசியம்.',
        'அரிசிக்கு எத்தனை முறையில் நீர் ஊற்ற வேண்டும்?': 'நீர்மண்டலத்தில் 25–30 நாட்கள் நீர் ஊற்று, பின்னர் ஈ-நனை-உலர் சுற்றுவழி.',
        'பஞ்சாபில் பருத்தி விதைக்கும் பருவம் எப்போது?': 'ஏப்ரல் நடுவிலிருந்து மே மாத இறுதிவரை சிறந்தது.',
        'பருத்தியில் பூச்சிகளை எப்படி தடுப்பது?': 'பெருமோன் பூச்சி கண்ணிகள், நீம் தெளிக்கும் மற்றும் பயிர் சுற்றுவழி பயன்படுத்தவும்.',
        'பஞ்சாபில் கரும்பு எப்போது நடப்பது?': 'பிப்ரவரி முதல் ஏப்ரல் வரை சிறந்தது.',
        'பஞ்சாபில் காசிம் பருவத்திற்கு எந்த பயிர் பொருத்தமுள்ளது?': 'சோளம், அரிசி மற்றும் பருத்தி பொருத்தமாகும்.',
        'பஞ்சாபில் யவுயிர் விதைக்கும் சிறந்த காலம் எப்போது?': 'அக்டோபர் நடுவிலிருந்து நவம்பர் நடுவரை சிறந்ததாகக் கருதலாம்.',
        'பஞ்சாபில் கடுகு விதைக்கும் நேரம் எப்போது?': 'அக்டோபர் முதல் நவம்பர் வரை சிறந்தது.',
        'பஞ்சாபில் ராபி பருவத்திற்கு எந்த பருப்பு பொருத்தம்?': 'கிராம், பருப்பு மற்றும் சிக்கப்பீஸ் பொருத்தமாகும்.',
        'பஞ்சாபில் தக்காளி உற்பத்தியை எப்படி அதிகரிப்பது?': 'நன்றான விதைகள், சமநிலை உரம் மற்றும் சரியான நீர் ஊற்றவும்.',
        'உருளைக்கிழங்கு ஆரோக்கியமா என்பதை எப்படி அறியலாம்?': 'வலுவான, நோய் இலையில்லா உருளைக்கிழங்குகள் மற்றும் பச்சை இலைகள் பாருங்கள்.',
      }
    };
  }
  
  Future<void> _makePhoneCall() async {
    Provider.of<AppProvider>(context, listen: false);
    const phoneNumber = '9442879062';
    final Uri url = Uri(scheme: 'tel', path: phoneNumber);

    try {
      await launchUrl(
        url,
        mode: LaunchMode.externalNonBrowserApplication,
      );
    } catch (e) {
      // Display an error message in the selected language
      print("Error: $e");
    }
  }
}