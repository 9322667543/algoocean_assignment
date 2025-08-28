// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/article.dart';
import '../widgets/glass_container.dart';

class ArticleDetail extends StatefulWidget {
  final Article article;
  const ArticleDetail({Key? key, required this.article}) : super(key: key);

  @override
  State<ArticleDetail> createState() => _ArticleDetailState();
}

class _ArticleDetailState extends State<ArticleDetail> {
  final FlutterTts _tts = FlutterTts();

  List<String> _sentences = [];
  int _currentIndex = 0;
  bool _isPlaying = false;
  bool _isPaused = false;
  double _speed = 0.5; 

  @override
  void initState() {
    super.initState();
    _prepareSentences();
    _setupTtsHandlers();
  }

  void _prepareSentences() {
    final src = '${widget.article.description}\n\n${widget.article.content}';
    final text = src.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.isEmpty) {
      _sentences = [];
      return;
    }
    final sentenceRegexp = RegExp(r'[^.!?]+[.!?]?', multiLine: true);
    _sentences = sentenceRegexp
        .allMatches(text)
        .map((m) => m.group(0)?.trim() ?? '')
        .where((s) => s.isNotEmpty)
        .toList();
    if (_sentences.isEmpty) _sentences = [text];
  }

  void _setupTtsHandlers() {
    _tts.setCompletionHandler(() {
      if (!_isPaused) {
        setState(() => _currentIndex++);
        if (_currentIndex < _sentences.length) {
          _speakCurrentSentence();
        } else {
          setState(() {
            _isPlaying = false;
            _currentIndex = 0;
          });
        }
      }
    });

    _tts.setErrorHandler((msg) {
      debugPrint('TTS error: $msg');
      setState(() => _isPlaying = false);
    });
  }

  Future<void> _speakCurrentSentence() async {
    if (_currentIndex < 0 || _currentIndex >= _sentences.length) return;
    await _tts.setSpeechRate(_speed);
    await _tts.speak(_sentences[_currentIndex]);
  }

  Future<void> _play() async {
    if (_isPlaying && _isPaused) {
      setState(() {
        _isPaused = false;
        _isPlaying = true;
      });
      await _speakCurrentSentence();
      return;
    }
    if (_isPlaying) return;
    setState(() {
      _isPlaying = true;
      _isPaused = false;
    });
    await _speakCurrentSentence();
  }

  Future<void> _pause() async {
    try {
      await _tts.pause();
    } catch (_) {
      await _tts.stop();
    }
    setState(() {
      _isPaused = true;
      _isPlaying = false;
    });
  }

  Future<void> _stop() async {
    await _tts.stop();
    setState(() {
      _isPlaying = false;
      _isPaused = false;
      _currentIndex = 0;
    });
  }

  Future<void> _setSpeed(double s) async {
    setState(() => _speed = s);
    try {
      await _tts.setSpeechRate(_speed);
    } catch (_) {}
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.article;
    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () async {
              final uri = Uri.parse(a.url);
              await launchUrl(uri);
            },
            icon: const Icon(Icons.open_in_browser),
          ),
        ],
      ),
      body: Stack(
        children: [
        
          Positioned.fill(
            child: a.urlToImage.isNotEmpty
                ? CachedNetworkImage(imageUrl: a.urlToImage, fit: BoxFit.cover)
                : Container(color: theme.colorScheme.background),
          ),
          
          Container(color: Colors.black.withOpacity(0.55)),

          
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Hero(
                    tag: a.url,
                    child: Material(
                      color: Colors.transparent,
                      child: Text(
                        a.title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                          color: Colors.white,
                          shadows: const [
                            Shadow(blurRadius: 8, color: Colors.black54)
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      GlassContainer(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        child: Text(
                          a.sourceName,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (a.publishedAt != null)
                        Text(
                          '${a.publishedAt!.toLocal().toString().split(' ').first}',
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: Colors.white70),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),

      
                  GlassContainer(
                    padding: const EdgeInsets.all(18),
                    borderRadius: BorderRadius.circular(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                     
                        _buildHighlightedText(theme),
                        const SizedBox(height: 18),

                       
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.play_circle_fill, size: 34),
                              color: theme.colorScheme.primary,
                              onPressed: _isPlaying ? null : _play,
                            ),
                            IconButton(
                              icon: const Icon(Icons.pause_circle_filled, size: 34),
                              color: Colors.orange,
                              onPressed: _isPlaying || _isPaused ? _pause : null,
                            ),
                            IconButton(
                              icon: const Icon(Icons.stop_circle_outlined, size: 34),
                              color: Colors.redAccent,
                              onPressed: _stop,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                    
                                        
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightedText(ThemeData theme) {
    final spans = <TextSpan>[];
    for (var i = 0; i < _sentences.length; i++) {
      final isCurrent = i == _currentIndex && (_isPlaying || _isPaused);
      spans.add(TextSpan(
        text: _sentences[i] + (i == _sentences.length - 1 ? '' : ' '),
        style: TextStyle(
          
          fontSize: 16,
          height: 1.45,
          color: isCurrent ? theme.colorScheme.onPrimary : Colors.white,
          backgroundColor: isCurrent
              ? Colors.yellow.withOpacity(0.6)
              : Colors.transparent,
          fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal,
        ),
      ));
    }
    return RichText(text: TextSpan(children: spans));
  }
}
