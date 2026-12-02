// chat_screen.dart
import 'package:flutter/material.dart';
import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'globals/NavBar.dart';
import 'globals/titles.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ChatUser _currentUser = ChatUser(id: '1', firstName: 'User');

  final ChatUser _geminiUser = ChatUser(
    id: '2',
    firstName: 'ChatBot',
  );

  final List<ChatMessage> _messages = [];
  GenerativeModel? _model;
  ChatSession? _chatSession;
  String? _eventData;

  @override
  void initState() {
    super.initState();
    _loadEventData();
  }

  Future<void> _loadEventData() async {
    try {
      _eventData =
          await rootBundle.loadString('assets/ChatbotFiles/ChatbotInfo.txt');
      _initGemini();
    } catch (e) {
      // ignore: avoid_print
      print("Error loading events file: $e");
    }
  }

  void _initGemini() {
    //Gemini API key removed from the source when this repo was made public and the previously used key has been deactivated.
    //Pass it at build time: flutter build apk --dart-define=GEMINI_API_KEY=your_key
    //Ideally it would live in a Firebase Cloud Function (key stored as a secret, the app calls the function, the function calls Gemini), but that requires the paid Blaze plan, which we avoided for this project.
    const apiKeyM = String.fromEnvironment('GEMINI_API_KEY');

    _model = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: apiKeyM,
      systemInstruction: Content.system(
        """
        Είσαι ένας εξυπηρετικός βοηθός για τις εκδηλώσεις του NTUA Map.
        Απάντησε στις ερωτήσεις αυστηρά με βάση το παρακάτω πρόγραμμα:

        $_eventData

        ΚΑΝΟΝΕΣ:
        1. Απάντησε ΠΑΝΤΑ στα Ελληνικά.
        2. Αν η απάντηση δεν υπάρχει στο πρόγραμμα, πες "Δεν έχω αυτή την πληροφορία στο πρόγραμμα."
        3. Να είσαι σύντομος και ευγενικός.
        4. Χρησιμοποίησε την "Current Date" (Τρέχουσα Ημερομηνία) που σου δίνεται κρυφά για να καταλάβεις ποια μέρα είναι "σήμερα" ή "αύριο".
        """,
      ),
    );

    _chatSession = _model!.startChat();
  }

  void _sendMessage(ChatMessage chatMessage) async {
    setState(() {
      _messages.insert(0, chatMessage);
    });

    try {
      final DateTime now = DateTime.now();
      final String dateContext =
          "Current Date & Time: ${now.toString()}. User asks: ";

      final content = Content.text(dateContext + chatMessage.text);
      final response = await _chatSession!.sendMessage(content);

      if (response.text != null) {
        setState(() {
          _messages.insert(
            0,
            ChatMessage(
              user: _geminiUser,
              createdAt: DateTime.now(),
              text: response.text!,
            ),
          );
        });
      }
    } catch (e) {
      // ignore: avoid_print
      print("Error sending message: $e");
      setState(() {
        _messages.insert(
          0,
          ChatMessage(
            user: _geminiUser,
            createdAt: DateTime.now(),
            text: "Sorry, I had trouble connecting. Please try again.",
          ),
        );
      });
    }
  }

  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: const Text(
          "Ρώτα με ότι θες σχετικά με το ωρολόγιο πρόγραμμα μαθημάτων και το πρόγραμμα εξεταστικής του τρέχοντος εξαμήνου",
          style: TextStyle(color: Colors.black),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double verticalGap = media.size.height * 0.02;

    const Color bgColor = Color(0xFFEBD9D6);
    const Color botBubble = Color(0xFFBFE7EA);
    const Color userBubble = Color(0xFFB7BCC4);
    const Color inputFill = Color(0xFFBFE7EA);

    return Scaffold(
      backgroundColor: bgColor,
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 2),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/ChatbotFiles/chatbot_bg.png',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),

          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(media.size.width * 0.04),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Keep same top spacing as Connect/Settings (but without showing XP)
                  SizedBox(height: verticalGap * 3),

                  // Title + info icon
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      const CenteredTitleBar(
                        title: aiChatbotTitle,
                        showBack: false,
                        icon: Icons.chat_bubble_outline,
                      ),
                      Positioned(
                        right: 0,
                        child: IconButton(
                          onPressed: _showInfoDialog,
                          icon: const Icon(Icons.info_outline),
                          color: Colors.black,
                          splashRadius: 18,
                          tooltip: 'Info',
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: verticalGap * 0.5),

                  Expanded(
                    child: DashChat(
                      currentUser: _currentUser,
                      onSend: _sendMessage,
                      messages: _messages,
                      messageListOptions: const MessageListOptions(
                        showDateSeparator: false,
                      ),
                      inputOptions: InputOptions(
                        inputTextStyle: const TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                        ),
                        sendButtonBuilder: (onSend) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: InkWell(
                              onTap: onSend,
                              child: const Icon(
                                Icons.send_rounded,
                                size: 20,
                                color: Colors.black,
                              ),
                            ),
                          );
                        },
                        inputDecoration: InputDecoration(
                          hintText: "Aa",
                          hintStyle: TextStyle(
                            color: Colors.black.withOpacity(0.55),
                            fontSize: 14,
                          ),
                          filled: true,
                          fillColor: inputFill.withOpacity(0.9),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(22),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        inputToolbarStyle: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(22),
                        ),
                      ),
                      messageOptions: MessageOptions(
                        showOtherUsersAvatar: true,
                        showCurrentUserAvatar: false,
                        currentUserContainerColor: userBubble,
                        containerColor: botBubble,
                        textColor: Colors.black,
                        currentUserTextColor: Colors.black,
                        messageDecorationBuilder: (
                          ChatMessage msg,
                          ChatMessage? previous,
                          ChatMessage? next,
                        ) {
                          final bool isMe = msg.user.id == _currentUser.id;

                          return BoxDecoration(
                            color: isMe ? userBubble : botBubble,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(18),
                              topRight: const Radius.circular(18),
                              bottomLeft: Radius.circular(isMe ? 18 : 4),
                              bottomRight: Radius.circular(isMe ? 4 : 18),
                            ),
                          );
                        },
                        avatarBuilder: (
                          ChatUser user,
                          Function? onPressAvatar,
                          Function? onLongPressAvatar,
                        ) {
                          if (user.id == '2') {
                            return const Padding(
                              padding: EdgeInsets.only(right: 6.0),
                              child: CircleAvatar(
                                backgroundImage: AssetImage(
                                  'assets/ChatbotFiles/chatbotimage.png',
                                ),
                                radius: 16,
                                backgroundColor: Colors.transparent,
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),

                  SizedBox(height: verticalGap * 0.3),
                ],
              ),
            ),
          ),

          // XP/HeaderRow removed (as requested)
        ],
      ),
    );
  }
}

