import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class TerminalLogFeed extends StatefulWidget {
  final String targetIp;

  const TerminalLogFeed({super.key, required this.targetIp});

  @override
  State<TerminalLogFeed> createState() => _TerminalLogFeedState();
}

class _TerminalLogFeedState extends State<TerminalLogFeed> {
  final List<String> _logs = [];
  Timer? _logTimer;
  Timer? _spinnerTimer;
  int _currentStep = 0;
  bool _sequenceComplete = false;
  int _spinnerFrame = 0;
  final ScrollController _scrollController = ScrollController();

  // ASCII spinner frames: |, /, -, \
  static const List<String> _spinnerChars = ['|', '/', '-', r'\'];

  late final List<String> _scanSequence;

  @override
  void initState() {
    super.initState();
    _scanSequence = [
      '> Initializing scan on ${widget.targetIp}...',
      '> Loading NSE scripts...',
      '> Resolving target...',
      '> Probing common ports...',
      '> Probing port 22... OPEN',
      '> Probing port 80... OPEN',
      '> Probing port 443... OPEN',
      '> Discovering OS and service versions...',
      '> Running vulnerability scripts...',
      '> Analyzing responses...',
      '> Compiling risk report...',
    ];

    _logTimer = Timer.periodic(const Duration(milliseconds: 1500), (timer) {
      if (_currentStep < _scanSequence.length) {
        setState(() {
          _logs.add(_scanSequence[_currentStep]);
          _currentStep++;
        });
        _scrollToBottom();
      } else {
        // All log lines shown — stop the log timer and start the spinner
        timer.cancel();
        setState(() {
          _sequenceComplete = true;
        });
        _startSpinner();
      }
    });
  }

  void _startSpinner() {
    _spinnerTimer = Timer.periodic(const Duration(milliseconds: 150), (timer) {
      setState(() {
        _spinnerFrame = (_spinnerFrame + 1) % _spinnerChars.length;
      });
    });
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 50,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _logTimer?.cancel();
    _spinnerTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.surfaceHighlight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.terminal, color: AppColors.accent, size: 16),
              const SizedBox(width: 8),
              Text('SCAN IN PROGRESS', style: AppTextStyles.terminalLog),
            ],
          ),
          const Divider(color: AppColors.surfaceHighlight),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _logs.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.0),
                  child: Text(_logs[index], style: AppTextStyles.terminalLog),
                );
              },
            ),
          ),
          if (_sequenceComplete) ...[
            const SizedBox(height: 8),
            Text(
              '  ${_spinnerChars[_spinnerFrame]}  Waiting for scan results...',
              style: AppTextStyles.terminalLog,
            ),
          ],
        ],
      ),
    );
  }
}
