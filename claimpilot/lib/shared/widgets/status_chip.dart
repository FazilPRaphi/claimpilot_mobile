import 'package:flutter/material.dart';

/// A colorful chip indicating claim status or execution stage.
class StatusChip extends StatelessWidget {
  final String status;
  final bool isStage;

  const StatusChip({
    super.key,
    required this.status,
    this.isStage = false,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;

    final norm = status.toLowerCase();

    if (isStage) {
      // Stage coloring
      switch (norm) {
        case 'upload':
          backgroundColor = const Color(0xFFE8F0FE);
          textColor = const Color(0xFF1967D2);
          break;
        case 'ocr':
        case 'ocr processing':
          backgroundColor = const Color(0xFFFEF7E0);
          textColor = const Color(0xFFB06000);
          break;
        case 'analysis':
        case 'ai analysis':
          backgroundColor = const Color(0xFFF3E8FD);
          textColor = const Color(0xFF681DA8);
          break;
        case 'readiness':
        case 'readiness result':
        case 'done':
          backgroundColor = const Color(0xFFE6F4EA);
          textColor = const Color(0xFF137333);
          break;
        default:
          backgroundColor = const Color(0xFFF1F3F4);
          textColor = const Color(0xFF5F6368);
      }
    } else {
      // Status coloring (draft, approved, etc.)
      switch (norm) {
        case 'draft':
          backgroundColor = const Color(0xFFE8EAED);
          textColor = const Color(0xFF5F6368);
          break;
        case 'submitted':
        case 'pending':
          backgroundColor = const Color(0xFFE8F0FE);
          textColor = const Color(0xFF1967D2);
          break;
        case 'approved':
        case 'completed':
          backgroundColor = const Color(0xFFE6F4EA);
          textColor = const Color(0xFF137333);
          break;
        case 'rejected':
        case 'failed':
          backgroundColor = const Color(0xFFFCE8E6);
          textColor = const Color(0xFFC5221F);
          break;
        default:
          backgroundColor = const Color(0xFFF1F3F4);
          textColor = const Color(0xFF5F6368);
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
