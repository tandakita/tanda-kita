import 'package:flutter/material.dart';

class TranslationControlsWidget extends StatelessWidget {
  final VoidCallback? onWordComplete;
  final VoidCallback? onRemoveWord;
  final VoidCallback? onClearSentence;
  final VoidCallback? onSaveSentence;
  final VoidCallback? onPause;
  final VoidCallback? onResume;
  final bool isPaused;
  final bool canCompleteWord;
  final bool canRemoveWord;
  final bool canSaveSentence;

  const TranslationControlsWidget({
    Key? key,
    this.onWordComplete,
    this.onRemoveWord,
    this.onClearSentence,
    this.onSaveSentence,
    this.onPause,
    this.onResume,
    this.isPaused = false,
    this.canCompleteWord = false,
    this.canRemoveWord = false,
    this.canSaveSentence = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          
          // Primary controls row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Pause/Resume button
              _ControlButton(
                icon: isPaused ? Icons.play_arrow : Icons.pause,
                label: isPaused ? 'Resume' : 'Pause',
                onPressed: isPaused ? onResume : onPause,
                isPrimary: true,
                color: isPaused ? Colors.green : Colors.orange,
              ),
              
              // Complete word button
              _ControlButton(
                icon: Icons.check_circle,
                label: 'Complete Word',
                onPressed: canCompleteWord ? onWordComplete : null,
                color: Colors.blue,
              ),
              
              // Remove word button
              _ControlButton(
                icon: Icons.backspace,
                label: 'Remove Word',
                onPressed: canRemoveWord ? onRemoveWord : null,
                color: Colors.red,
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Secondary controls row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Clear sentence button
              _ControlButton(
                icon: Icons.clear_all,
                label: 'Clear All',
                onPressed: onClearSentence,
                color: Colors.grey,
              ),
              
              // Save sentence button
              _ControlButton(
                icon: Icons.save,
                label: 'Save',
                onPressed: canSaveSentence ? onSaveSentence : null,
                color: Colors.green,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final bool isPrimary;

  const _ControlButton({
    Key? key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.color = Colors.grey,
    this.isPrimary = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null;
    final effectiveColor = isEnabled ? color : Colors.grey;
    
    return Opacity(
      opacity: isEnabled ? 1.0 : 0.5,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onPressed,
            child: Container(
              width: isPrimary ? 64 : 56,
              height: isPrimary ? 64 : 56,
              decoration: BoxDecoration(
                color: effectiveColor.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: effectiveColor,
                  width: isPrimary ? 2 : 1,
                ),
              ),
              child: Icon(
                icon,
                color: effectiveColor,
                size: isPrimary ? 32 : 24,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: isPrimary ? 14 : 12,
              color: effectiveColor,
              fontWeight: isPrimary ? FontWeight.w600 : FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class TranslationControlsSettings extends StatelessWidget {
  final double confidenceThreshold;
  final int wordCompletionTimeout;
  final bool enableWordSuggestions;
  final bool enableAutoComplete;
  final Function(double)? onConfidenceChanged;
  final Function(int)? onTimeoutChanged;
  final Function(bool)? onWordSuggestionsChanged;
  final Function(bool)? onAutoCompleteChanged;

  const TranslationControlsSettings({
    Key? key,
    required this.confidenceThreshold,
    required this.wordCompletionTimeout,
    required this.enableWordSuggestions,
    required this.enableAutoComplete,
    this.onConfidenceChanged,
    this.onTimeoutChanged,
    this.onWordSuggestionsChanged,
    this.onAutoCompleteChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Translation Settings',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 16),
          
          // Confidence threshold
          Text(
            'Confidence Threshold: ${(confidenceThreshold * 100).toStringAsFixed(0)}%',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          Slider(
            value: confidenceThreshold,
            min: 0.3,
            max: 0.9,
            divisions: 6,
            onChanged: onConfidenceChanged,
          ),
          const SizedBox(height: 16),
          
          // Word completion timeout
          Text(
            'Word Completion Timeout: ${wordCompletionTimeout}ms',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          Slider(
            value: wordCompletionTimeout.toDouble(),
            min: 500,
            max: 3000,
            divisions: 10,
            onChanged: (value) => onTimeoutChanged?.call(value.toInt()),
          ),
          const SizedBox(height: 16),
          
          // Settings switches
          SwitchListTile(
            title: const Text('Enable Word Suggestions'),
            subtitle: const Text('Show word completion suggestions'),
            value: enableWordSuggestions,
            onChanged: onWordSuggestionsChanged,
          ),
          SwitchListTile(
            title: const Text('Enable Auto-Complete'),
            subtitle: const Text('Automatically complete words when possible'),
            value: enableAutoComplete,
            onChanged: onAutoCompleteChanged,
          ),
        ],
      ),
    );
  }
} 