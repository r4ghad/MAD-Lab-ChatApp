import 'package:flutter/material.dart';

class MessageModel {
  final String id;
  String text;
  final bool isSent;
  final String time;
  bool isEdited;
  String? replyTo;
  bool isReplySent;

  MessageModel({
    required this.id,
    required this.text,
    required this.isSent,
    required this.time,
    this.isEdited = false,
    this.replyTo,
    this.isReplySent = false,
  });
}

class ChatDetailsScreen extends StatefulWidget {
  const ChatDetailsScreen(
      {super.key, required this.name, required this.imagePath});
  final String name;
  final String imagePath;

  @override
  State<ChatDetailsScreen> createState() => _ChatDetailsScreenState();
}

class _ChatDetailsScreenState extends State<ChatDetailsScreen> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  MessageModel? _replyMessage;
  MessageModel? _editMessage;

  // متغيرات الإيموجي
  bool _showEmojiPicker = false;

  // متغيرات التسجيل الصوتي
  bool _isRecording = false;
  Duration _recordDuration = Duration.zero;

  // قائمة الإيموجيات
  final List<String> _emojiList = [
    '😀', '😃', '😄', '😁', '😆', '😅', '😂', '🤣', '😊', '😇',
    '🙂', '🙃', '😉', '😌', '😍', '🥰', '😘', '😗', '😙', '😚',
    '😋', '😛', '😝', '😜', '🤪', '🤨', '🧐', '🤓', '😎', '🥸',
    '🤩', '🥳', '😏', '😒', '😞', '😔', '😟', '😕', '🙁', '😣',
    '😖', '😫', '😩', '🥺', '😢', '😭', '😤', '😠', '😡', '🤬',
    '👍', '👎', '👊', '✊', '🤛', '🤜', '🤞', '✌️', '🤟', '🤘',
    '❤️', '🧡', '💛', '💚', '💙', '💜', '🖤', '🤍', '💔', '💕',
  ];

  final List<MessageModel> _messages = [
    MessageModel(id: '1', text: 'Hello!', isSent: false, time: '5:00'),
    MessageModel(id: '2', text: 'Hi there!', isSent: true, time: '5:01'),
    MessageModel(id: '3', text: 'How are you?', isSent: false, time: '5:02'),
    MessageModel(
        id: '4',
        text: 'I am doing great, and you?',
        isSent: true,
        time: '5:03'),
    MessageModel(
        id: '5', text: 'I am fine too 😊', isSent: false, time: '5:04'),
    MessageModel(
        id: '6',
        text: 'What are you doing right now?',
        isSent: false,
        time: '5:05'),
    MessageModel(
        id: '7',
        text: 'Working on a Flutter project',
        isSent: true,
        time: '5:06'),
    MessageModel(
        id: '8',
        text: 'Awesome! Learning Flutter is fun',
        isSent: false,
        time: '5:07'),
    MessageModel(
        id: '9', text: 'Yes, I love it 💙', isSent: true, time: '5:08'),
  ];

  void _sendMessage() {
    if (_msgController.text.trim().isEmpty) return;

    final now = TimeOfDay.now();
    final timeStr = '${now.hour}:${now.minute.toString().padLeft(2, '0')}';

    if (_editMessage != null) {
      setState(() {
        _editMessage!.text = _msgController.text.trim();
        _editMessage!.isEdited = true;
        _editMessage = null;
        _msgController.clear();
      });
    } else {
      setState(() {
        _messages.add(MessageModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: _msgController.text.trim(),
          isSent: true,
          time: timeStr,
          replyTo: _replyMessage?.text,
          isReplySent: _replyMessage?.isSent ?? false,
        ));
        _replyMessage = null;
        _msgController.clear();
      });

      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  void _showMessageOptions(MessageModel message) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1F2C34),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: message.isSent
                      ? const Color(0xFF005C4B)
                      : const Color(0xFF1E2D35),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  message.text,
                  style: const TextStyle(color: Colors.white),
                  textDirection: TextDirection.rtl,
                ),
              ),
              const Divider(color: Colors.white24),
              ListTile(
                leading: const Icon(Icons.reply, color: Colors.white70),
                title: const Text('رد', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _replyMessage = message;
                    _editMessage = null;
                  });
                },
              ),
              if (message.isSent)
                ListTile(
                  leading: const Icon(Icons.edit, color: Colors.white70),
                  title: const Text('تعديل',
                      style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      _editMessage = message;
                      _replyMessage = null;
                      _msgController.text = message.text;
                    });
                  },
                ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('حذف', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDelete(message);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _confirmDelete(MessageModel message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1F2C34),
        title: const Text('حذف الرسالة', style: TextStyle(color: Colors.white)),
        content: const Text('هل تريد حذف هذه الرسالة؟',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _messages.removeWhere((m) => m.id == message.id);
              });
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // ==================== دوال الإيموجي ====================
  void _toggleEmojiPicker() {
    setState(() {
      _showEmojiPicker = !_showEmojiPicker;
    });
  }

  void _addEmoji(String emoji) {
    _msgController.text += emoji;
    setState(() {});
  }

  // ==================== دوال التسجيل الصوتي ====================
  void _startRecording() {
    setState(() {
      _isRecording = true;
      _recordDuration = Duration.zero;
    });
    _startTimer();
  }

  void _startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (_isRecording) {
        setState(() {
          _recordDuration += const Duration(seconds: 1);
        });
        _startTimer();
      }
    });
  }

  void _stopRecordingAndSend() {
    if (!_isRecording) return;

    final now = TimeOfDay.now();
    final timeStr = '${now.hour}:${now.minute.toString().padLeft(2, '0')}';
    final durationSeconds = _recordDuration.inSeconds;

    String durationText = '';
    if (durationSeconds < 60) {
      durationText = '$durationSeconds ثانية';
    } else {
      final minutes = durationSeconds ~/ 60;
      final seconds = durationSeconds % 60;
      durationText = '$minutes:${seconds.toString().padLeft(2, '0')} دقيقة';
    }

    setState(() {
      _messages.add(MessageModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: '🎙️ مقطع صوتي ($durationText)',
        isSent: true,
        time: timeStr,
      ));
      _isRecording = false;
      _recordDuration = Duration.zero;
    });

    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _cancelRecording() {
    setState(() {
      _isRecording = false;
      _recordDuration = Duration.zero;
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  void _onCallPressed() {
    _showSnackBar('المكالمات تعمل فقط على الأجهزة الحقيقية');
  }

  void _onVideoCallPressed() {
    _showSnackBar('المكالمات المرئية تعمل فقط على الأجهزة الحقيقية');
  }

  void _onCameraPressed() {
    _showSnackBar('الكاميرا تعمل فقط على الأجهزة الحقيقية');
  }

  void _onAttachPressed() {
    _showSnackBar('المرفقات تعمل فقط على الأجهزة الحقيقية');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF1F2C34),
        duration: const Duration(seconds: 2),
      ),
    );
  }
  // ====================================================

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF0B141A),
        appBar: AppBar(
          actions: [
            IconButton(
              onPressed: _onVideoCallPressed,
              icon: const Icon(Icons.videocam, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _onCallPressed,
              icon: const Icon(Icons.call, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.more_vert, color: Colors.white, size: 20),
            const SizedBox(width: 8),
          ],
          title: Row(
            children: [
              CircleAvatar(
                radius: 18,
                foregroundImage: AssetImage(widget.imagePath),
                backgroundColor: Colors.grey,
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.name,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const Text(
                    'متصل الآن',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
          ),
          backgroundColor: const Color(0xFF1F2C34),
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  return _buildMessageBubble(_messages[index]);
                },
              ),
            ),
            if (_showEmojiPicker)
              Container(
                height: 250,
                color: const Color(0xFF1F2C34),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: const Text(
                        'الإيموجي',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.all(8),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 8,
                          childAspectRatio: 1,
                        ),
                        itemCount: _emojiList.length,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () => _addEmoji(_emojiList[index]),
                            child: Container(
                              margin: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2A3942),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  _emojiList[index],
                                  style: const TextStyle(fontSize: 24),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            if (_replyMessage != null || _editMessage != null)
              _buildReplyEditBar(),
            if (_isRecording)
              _buildRecordingBar()
            else
              _buildInputBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(MessageModel message) {
    return GestureDetector(
      onLongPress: () => _showMessageOptions(message),
      child: Align(
        alignment:
            message.isSent ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          decoration: BoxDecoration(
            color: message.isSent
                ? const Color(0xFF005C4B)
                : const Color(0xFF1E2D35),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(5),
              topRight: const Radius.circular(5),
              bottomLeft: message.isSent
                  ? const Radius.circular(5)
                  : const Radius.circular(0),
              bottomRight: message.isSent
                  ? const Radius.circular(0)
                  : const Radius.circular(5),
            ),
          ),
          child: Column(
            crossAxisAlignment: message.isSent
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (message.replyTo != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(6),
                    border: Border(
                      left: BorderSide(
                        color: message.isReplySent ? Colors.green : Colors.blue,
                        width: 3,
                      ),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message.isReplySent ? 'أنت' : '${widget.name}',
                        style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.bold),
                        maxLines: 2,
                        textAlign: TextAlign.left,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.ltr,
                      ),
                      Text(
                        message.replyTo!,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 11),
                        maxLines: 2,
                        textAlign: TextAlign.left,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.ltr,
                      ),
                    ],
                  ),
                ),
              Text(
                message.text,
                style: const TextStyle(color: Colors.white, fontSize: 12),
                textDirection: TextDirection.ltr,
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (message.isEdited)
                    const Text(
                      'معدلة',
                      style: TextStyle(color: Colors.white54, fontSize: 10),
                    ),
                  Text(
                    message.time,
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                  if (message.isSent) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.done_all,
                        size: 14, color: Color(0xFF53BDEB)),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReplyEditBar() {
    final isEdit = _editMessage != null;
    final message = isEdit ? _editMessage! : _replyMessage!;

    return Container(
      color: const Color(0xFF1F2C34),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF2A3942),
                borderRadius: BorderRadius.circular(8),
                border: Border(
                  left: BorderSide(
                    color: isEdit ? Colors.yellow : Colors.green,
                    width: 3,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isEdit
                        ? 'تعديل الرسالة'
                        : (message.isSent ? 'أنت' : widget.name),
                    style: TextStyle(
                      color: isEdit ? Colors.yellow : Colors.green,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message.text,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                _replyMessage = null;
                _editMessage = null;
                _msgController.clear();
              });
            },
            icon: const Icon(Icons.close, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordingBar() {
    return Container(
      color: const Color(0xFF1F2C34),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: _cancelRecording,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.red, size: 24),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF2A3942),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.mic, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    _formatDuration(_recordDuration),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ...List.generate(3, (index) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      width: 3,
                      height: 12 + (index * 4),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          GestureDetector(
            onTap: _stopRecordingAndSend,
            child: Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0xFF00A884),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.send, color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    final bool isTextEmpty = _msgController.text.trim().isEmpty && _editMessage == null;

    return Container(
      color: const Color(0xFF1F2C34),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF2A3942),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: _toggleEmojiPicker,
                    child: Icon(
                      _showEmojiPicker ? Icons.keyboard : Icons.emoji_emotions_outlined,
                      color: Colors.white54,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _msgController,
                      style: const TextStyle(color: Colors.white),
                      textDirection: TextDirection.rtl,
                      maxLines: 4,
                      minLines: 1,
                      onChanged: (value) {
                        setState(() {});
                      },
                      decoration: const InputDecoration(
                        hintText: 'رسالة',
                        hintStyle: TextStyle(color: Colors.white54),
                        border: InputBorder.none,
                        hintTextDirection: TextDirection.rtl,
                      ),
                      cursorColor: const Color(0xFF00A884),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _onAttachPressed,
                    child: const Icon(Icons.attach_file,
                        color: Colors.white54, size: 22),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _onCameraPressed,
                    child: const Icon(Icons.camera_alt_outlined,
                        color: Colors.white54, size: 22),
                  ),
                  const SizedBox(width: 12),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (isTextEmpty)
            GestureDetector(
              onTap: _startRecording,
              child: Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Color(0xFF00A884),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.mic, color: Colors.white, size: 22),
              ),
            )
          else
            GestureDetector(
              onTap: _sendMessage,
              child: Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Color(0xFF00A884),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _editMessage != null ? Icons.check : Icons.send,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}