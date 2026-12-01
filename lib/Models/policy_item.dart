import 'package:flutter/material.dart';

class PolicyItem {
  final int id;
  final String authorName;
  final String title;
  final String summary;
  final String category;
  final String country;
  final String status;
  final String statusLabel;
  final String? targetAgency;
  final String? adminNote;
  final String? attachmentUrl;
  final String timeAgo;
  final String? statusUpdatedAgo;

  const PolicyItem({
    required this.id,
    required this.authorName,
    required this.title,
    required this.summary,
    required this.category,
    required this.country,
    required this.status,
    required this.statusLabel,
    this.targetAgency,
    this.adminNote,
    this.attachmentUrl,
    required this.timeAgo,
    this.statusUpdatedAgo,
  });

  String get authorInitial {
    final trimmed = authorName.trim();
    if (trimmed.isEmpty) return 'P';
    return trimmed[0].toUpperCase();
  }

  Color get statusColor {
    switch (status) {
      case 'under_review':
        return const Color(0xFF38BDF8); // Sky Blue
      case 'escalated':
        return const Color(0xFFA78BFA); // Indigo / Purple
      case 'in_progress':
        return const Color(0xFF2DD4BF); // Teal / Cyan
      case 'implemented':
        return const Color(0xFF34D399); // Emerald Green
      case 'declined':
        return const Color(0xFFFB7185); // Rose
      case 'pending':
      default:
        return const Color(0xFFF39C12); // Gold
    }
  }

  factory PolicyItem.fromJson(Map<String, dynamic> json) {
    final userMap = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'])
        : null;

    final resolvedAuthor = (json['submitter_name'] ??
        userMap?['name'] ??
        'Policy Contributor')
        .toString()
        .trim();

    final rawStatus = (json['status'] ?? 'pending').toString().trim();
    final rawLabel = (json['status_label'] ?? '').toString().trim();

    final rawAgency = (json['target_agency'] ?? '').toString().trim();
    final rawNote = (json['admin_note'] ?? '').toString().trim();
    final rawAttachment = (json['attachment_path'] ?? '').toString().trim();
    final rawStatusUpdated = (json['status_updated_at'] ?? '').toString().trim();

    return PolicyItem(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      authorName: resolvedAuthor.isEmpty ? 'Policy Contributor' : resolvedAuthor,
      title: (json['title'] ?? 'Untitled Policy').toString(),
      summary: (json['description'] ?? '').toString(),
      category: (json['category'] ?? 'General').toString(),
      country: (json['country'] ?? 'Africa').toString(),
      status: rawStatus,
      statusLabel: rawLabel.isNotEmpty ? rawLabel : _fallbackStatusLabel(rawStatus),
      targetAgency: rawAgency.isEmpty ? null : rawAgency,
      adminNote: rawNote.isEmpty ? null : rawNote,
      attachmentUrl: rawAttachment.isEmpty
          ? null
          : 'https://africapublicpolicyfix.com/storage/${rawAttachment.replaceFirst(RegExp(r'^/+'), '')}',
      timeAgo: _formatTimeAgo((json['created_at'] ?? '').toString()),
      statusUpdatedAgo:
      rawStatusUpdated.isEmpty ? null : _formatTimeAgo(rawStatusUpdated),
    );
  }

  static String _fallbackStatusLabel(String status) {
    switch (status) {
      case 'under_review':
        return 'Under Review';
      case 'escalated':
        return 'Submitted to Agency';
      case 'in_progress':
        return 'Agency Reviewing';
      case 'implemented':
        return 'Resolved / Implemented';
      case 'declined':
        return 'Not Feasible / Closed';
      case 'pending':
      default:
        return 'Pending Review';
    }
  }

  static String _formatTimeAgo(String raw) {
    if (raw.isEmpty) return 'Recently';
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;

    final diff = DateTime.now().difference(parsed.toLocal());
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${(diff.inDays / 7).floor()}w ago';
  }
}