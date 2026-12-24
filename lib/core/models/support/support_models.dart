class FaqItem {
  final String id;
  final String question;
  final String answer;
  final String? category;

  const FaqItem({
    this.id = '',
    this.question = '',
    this.answer = '',
    this.category,
  });

  factory FaqItem.fromJson(Map<String, dynamic> json) {
    return FaqItem(
      id: (json['id'] ?? json['faq_id'] ?? json['faqId'] ?? '').toString(),
      question: (json['question'] ?? json['title'] ?? json['q'] ?? '')
          .toString(),
      answer:
          (json['answer'] ??
                  json['description'] ??
                  json['body'] ??
                  json['a'] ??
                  '')
              .toString(),
      category: (json['category'] ?? json['faq_category'] ?? json['type'])
          ?.toString(),
    );
  }
}

class FaqListResponse {
  final bool success;
  final String message;
  final List<FaqItem> items;
  final int total;

  const FaqListResponse({
    required this.success,
    required this.message,
    this.items = const [],
    this.total = 0,
  });

  factory FaqListResponse.fromJson(Map<String, dynamic> json) {
    final dataRaw = json['data'];
    List rawList;
    if (dataRaw is List) {
      rawList = dataRaw;
    } else if (dataRaw is Map<String, dynamic>) {
      final inner =
          dataRaw['items'] ??
          dataRaw['faqs'] ??
          dataRaw['faq_list'] ??
          dataRaw['faqList'] ??
          dataRaw['list'];
      rawList = inner is List ? inner : const [];
    } else if (dataRaw is Map) {
      final map = Map<String, dynamic>.from(dataRaw);
      final inner =
          map['items'] ??
          map['faqs'] ??
          map['faq_list'] ??
          map['faqList'] ??
          map['list'];
      rawList = inner is List ? inner : const [];
    } else {
      final rootInner =
          json['items'] ??
          json['faqs'] ??
          json['faq_list'] ??
          json['faqList'] ??
          json['list'];
      rawList = rootInner is List ? rootInner : const [];
    }
    final items = rawList
        .whereType<Map>()
        .map((e) => FaqItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    int total = items.length;
    final t = json['total'] ?? (dataRaw is Map ? dataRaw['total'] : null);
    if (t is int) total = t;
    return FaqListResponse(
      success: json['success'] == true,
      message: (json['message'] ?? '').toString(),
      items: items,
      total: total,
    );
  }
}

class CreateSupportTicketResponse {
  final bool success;
  final String message;
  final String? ticketId;

  const CreateSupportTicketResponse({
    required this.success,
    required this.message,
    this.ticketId,
  });

  factory CreateSupportTicketResponse.fromJson(Map<String, dynamic> json) {
    final dataRaw = json['data'];
    String? ticketId;
    if (dataRaw is Map) {
      final t =
          dataRaw['ticket_id'] ??
          dataRaw['ticketId'] ??
          dataRaw['id'] ??
          dataRaw['ticket'];
      if (t != null && t.toString().isNotEmpty) ticketId = t.toString();
    }
    final rootTicket = json['ticket_id'] ?? json['ticketId'] ?? json['ticket'];
    ticketId ??= (rootTicket != null && rootTicket.toString().isNotEmpty)
        ? rootTicket.toString()
        : null;
    return CreateSupportTicketResponse(
      success: json['success'] == true,
      message: (json['message'] ?? '').toString(),
      ticketId: ticketId,
    );
  }
}
