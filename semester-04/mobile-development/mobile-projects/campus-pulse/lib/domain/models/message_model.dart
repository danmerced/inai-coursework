enum MessageType {
  text,
  poll,
  file,
  deadline,
}

class PollOption {
  const PollOption({
    required this.id,
    required this.text,
    this.voterIds = const [],
  });

  final String id;
  final String text;
  final List<String> voterIds;

  PollOption copyWith({List<String>? voterIds}) {
    return PollOption(
      id: id,
      text: text,
      voterIds: voterIds ?? this.voterIds,
    );
  }
}

class FileAttachment {
  const FileAttachment({
    required this.fileName,
    required this.fileSize,
    required this.extension,
  });

  final String fileName;
  final String fileSize;
  final String extension; // PDF, PPTX, ZIP, DART
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.text,
    required this.timestamp,
    this.type = MessageType.text,
    this.replyToId,
    this.replyPreviewText,
    this.replySenderName,
    this.reactions = const {},
    this.pollOptions = const [],
    this.attachment,
    this.deadlineDue,
    this.isRead = true,
  });

  final String id;
  final String chatId;
  final String senderId;
  final String text;
  final DateTime timestamp;
  final MessageType type;

  final String? replyToId;
  final String? replyPreviewText;
  final String? replySenderName;

  /// Emoji -> list of user IDs who reacted
  final Map<String, List<String>> reactions;

  /// Used when type == MessageType.poll
  final List<PollOption> pollOptions;

  /// Used when type == MessageType.file
  final FileAttachment? attachment;

  /// Used when type == MessageType.deadline
  final DateTime? deadlineDue;

  final bool isRead;

  int get totalVotes =>
      pollOptions.fold<int>(0, (sum, opt) => sum + opt.voterIds.length);

  ChatMessage copyWith({
    Map<String, List<String>>? reactions,
    List<PollOption>? pollOptions,
    bool? isRead,
  }) {
    return ChatMessage(
      id: id,
      chatId: chatId,
      senderId: senderId,
      text: text,
      timestamp: timestamp,
      type: type,
      replyToId: replyToId,
      replyPreviewText: replyPreviewText,
      replySenderName: replySenderName,
      reactions: reactions ?? this.reactions,
      pollOptions: pollOptions ?? this.pollOptions,
      attachment: attachment,
      deadlineDue: deadlineDue,
      isRead: isRead ?? this.isRead,
    );
  }
}
