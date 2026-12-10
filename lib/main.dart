import 'package:flutter/material.dart';
import 'voice_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const IzerKidVoiceApp());
}

class IzerKidVoiceApp extends StatelessWidget {
  const IzerKidVoiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IZER KID VOICE AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090D16),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4D8DFF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const VoiceHomePage(),
    );
  }
}

class VoiceHomePage extends StatefulWidget {
  const VoiceHomePage({super.key});

  @override
  State<VoiceHomePage> createState() => _VoiceHomePageState();
}

class _VoiceHomePageState extends State<VoiceHomePage> {
  final VoiceController _controller = VoiceController();
  double _pitch = 1.28;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() => _busy = true);
    try {
      await _controller.start(pitch: _pitch);
      if (mounted) setState(() {});
    } catch (e) {
      _showMessage(e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _stop() async {
    setState(() => _busy = true);
    try {
      await _controller.stop();
      if (mounted) setState(() {});
    } catch (e) {
      _showMessage(e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _changePitch(double value) async {
    setState(() => _pitch = value);
    if (_controller.isRunning) {
      try {
        await _controller.setPitch(value);
      } catch (e) {
        _showMessage(e.toString());
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, textDirection: TextDirection.ltr)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final running = _controller.isRunning;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'IZER KID VOICE AI',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.1),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.all(22),
              children: [
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF131C2B),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: const Color(0xFF263750)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 104,
                        height: 104,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: running
                              ? const Color(0xFF174A87)
                              : const Color(0xFF202B3D),
                        ),
                        child: Icon(
                          running ? Icons.graphic_eq : Icons.mic_none_rounded,
                          size: 54,
                          color: const Color(0xFF8FC5FF),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        running ? 'التأثير الصوتي يعمل' : 'جاهز لتغيير الصوت',
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        running
                            ? 'تحدث بالقرب من الميكروفون'
                            : 'اضغط تشغيل ثم تحدث عبر الميكروفون',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 26),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: FilledButton.icon(
                          onPressed: _busy ? null : (running ? _stop : _start),
                          icon: Icon(running ? Icons.stop : Icons.play_arrow),
                          label: Text(
                            _busy
                                ? 'يرجى الانتظار...'
                                : running
                                    ? 'إيقاف'
                                    : 'بدء تغيير الصوت',
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                running ? const Color(0xFFB93848) : const Color(0xFF236DE0),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF131C2B),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFF263750)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'مستوى رفع النبرة',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_pitch.toStringAsFixed(2)}×',
                        style: const TextStyle(
                          color: Color(0xFF8FC5FF),
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Slider(
                        value: _pitch,
                        min: 1.05,
                        max: 1.65,
                        divisions: 12,
                        label: _pitch.toStringAsFixed(2),
                        onChanged: _changePitch,
                      ),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('طبيعي'),
                          Text('طفولي مرتفع'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const _NoticeCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF282315),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF69552B)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.headphones, color: Color(0xFFFFD27A)),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'لأفضل نتيجة، استخدم سماعات رأس لتقليل الصدى والتغذية الراجعة الصوتية. هذا الإصدار يغيّر الصوت داخل التطبيق فقط ولا يغيّره في المكالمات أو التطبيقات الأخرى.',
              style: TextStyle(height: 1.45, color: Color(0xFFFFE7B5)),
            ),
          ),
        ],
      ),
    );
  }
}