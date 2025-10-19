import 'package:flutter/material.dart';

class InterpretationResult extends StatelessWidget {
  final String overallResult;
  final String candidateInterpretation;
  final bool isProcessing;

  const InterpretationResult({
    super.key,
    required this.overallResult,
    required this.candidateInterpretation,
    required this.isProcessing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: overallResult.isEmpty
                ? Center(
                    child: Text(
                      'No translations yet',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 16,
                      ),
                    ),
                  )
                : ListView(
                    children: [
                      // Overall Result Card
                      _buildResultCard(
                        context: context,
                        title: 'Overall Result',
                        content: overallResult,
                        icon: Icons.article,
                        backgroundColor: Colors.blue[50]!,
                        iconColor: Colors.blue[600]!,
                      ),
                      const SizedBox(height: 12),
                      // Candidate Interpretation Card
                      isProcessing
                          ? Center(
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.blue[600]!,
                                ),
                              ),
                            )
                          : candidateInterpretation.isNotEmpty
                              ? _buildResultCard(
                                  context: context,
                                  title: 'Latest Detection',
                                  content: candidateInterpretation,
                                  icon: Icons.new_label,
                                  backgroundColor: Colors.green[50]!,
                                  iconColor: Colors.green[600]!,
                                )
                              : SizedBox.shrink(),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard({
    required BuildContext context,
    required String title,
    required String content,
    required IconData icon,
    required Color backgroundColor,
    required Color iconColor,
  }) {
    return Card(
      elevation: 2,
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: iconColor,
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: iconColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              content,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
