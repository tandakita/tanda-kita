import 'package:flutter/material.dart';
import '../../domain/entities/sentence.dart';
import '../../domain/entities/word.dart';
import '../../domain/entities/detected_sign.dart';

class SentenceDisplayWidget extends StatelessWidget {
  final Sentence sentence;
  final Word? currentWord;
  final DetectedSign? lastDetectedSign;
  final List<String> wordSuggestions;
  final VoidCallback? onSpeakSentence;
  final Function(String)? onSuggestionSelected;

  const SentenceDisplayWidget({
    Key? key,
    required this.sentence,
    this.currentWord,
    this.lastDetectedSign,
    this.wordSuggestions = const [],
    this.onSpeakSentence,
    this.onSuggestionSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with title and speak button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sentence',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              if (sentence.fullText.isNotEmpty && onSpeakSentence != null)
                IconButton(
                  icon: const Icon(Icons.volume_up),
                  onPressed: onSpeakSentence,
                  tooltip: 'Speak sentence',
                ),
            ],
          ),
          const SizedBox(height: 8),
          
          // Sentence display
                     Container(
             width: double.infinity,
             constraints: const BoxConstraints(minHeight: 60),
             padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: sentence.fullText.isEmpty
                ? Text(
                    'Start signing to build your sentence...',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[500],
                      fontStyle: FontStyle.italic,
                    ),
                  )
                : RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.black,
                        height: 1.4,
                      ),
                      children: [
                        // Completed words
                        for (int i = 0; i < sentence.words.length; i++) ...[
                          TextSpan(
                            text: sentence.words[i].text,
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (i < sentence.words.length - 1)
                            const TextSpan(text: ' '),
                        ],
                        
                        // Current word being built
                        if (currentWord != null && currentWord!.isNotEmpty) ...[
                          if (sentence.words.isNotEmpty)
                            const TextSpan(text: ' '),
                          TextSpan(
                            text: currentWord!.text,
                            style: TextStyle(
                              color: Colors.blue[600],
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                        
                        // Blinking cursor
                        if (currentWord != null)
                          const TextSpan(
                            text: '|',
                            style: TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
          
          // Current word info
          if (currentWord != null && currentWord!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.edit,
                  size: 16,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text(
                  'Building: ${currentWord!.text}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const Spacer(),
                if (currentWord!.signs.isNotEmpty)
                  Text(
                    'Confidence: ${(currentWord!.averageConfidence * 100).toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
              ],
            ),
          ],
          
          // Last detected sign
          if (lastDetectedSign != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.gesture,
                  size: 16,
                  color: Colors.green[600],
                ),
                const SizedBox(width: 4),
                Text(
                  'Last sign: ${lastDetectedSign!.letter}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const Spacer(),
                Text(
                  '${(lastDetectedSign!.confidence * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
          
          // Word suggestions
          if (wordSuggestions.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Suggestions:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: wordSuggestions.map((suggestion) {
                return InkWell(
                  onTap: () => onSuggestionSelected?.call(suggestion),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.blue[200]!),
                    ),
                    child: Text(
                      suggestion,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          
          // Statistics
          if (sentence.words.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.analytics,
                  size: 14,
                  color: Colors.grey[500],
                ),
                const SizedBox(width: 4),
                Text(
                  '${sentence.wordCount} words • ${sentence.letterCount} letters',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
} 