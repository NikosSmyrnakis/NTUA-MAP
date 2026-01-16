// chat_screen.dart
import 'package:flutter/material.dart';
import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'globals/NavBar.dart'; // ✅ σωστό
import 'globals/titles.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  // 1. SETUP CHAT USERS
  final ChatUser _currentUser = ChatUser(id: '1', firstName: 'User');

  final ChatUser _geminiUser = ChatUser(id: '2', firstName: 'ChatBot');

  final List<ChatMessage> _messages = [];
  GenerativeModel? _model;
  ChatSession? _chatSession;
  String? _eventData;

  @override
  void initState() {
    super.initState();
    _loadEventData();
  }

  // 2. LOAD THE FILE ON STARTUP
  Future<void> _loadEventData() async {
    try {
      _eventData = await rootBundle.loadString(
        'assets/ChatbotFiles/ChatbotInfo.txt',
      );
      _initGemini();
    } catch (e) {
      // ignore: avoid_print
      print("Error loading events file: $e");
    }
  }

  // 3. INITIALIZE GEMINI
  void _initGemini() {
    const apiKeyM = 'AIzaSyBhhQUjeoOpvTz0BCR861rqXRJw_dChR7k';

    _model = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: apiKeyM,
      systemInstruction: Content.system("""
        Είσαι ένας εξυπηρετικός βοηθός για τις εκδηλώσεις του NTUA Map.
        Απάντησε στις ερωτήσεις αυστηρά με βάση το παρακάτω πρόγραμμα:

        $_eventData

        ΚΑΝΟΝΕΣ:
        1. Απάντησε ΠΑΝΤΑ στα Ελληνικά.
        2. Αν η απάντηση δεν υπάρχει στο πρόγραμμα, πες "Δεν έχω αυτή την πληροφορία στο πρόγραμμα."
        3. Να είσαι σύντομος και ευγενικός.
        4. Χρησιμοποίησε την "Current Date" (Τρέχουσα Ημερομηνία) που σου δίνεται κρυφά για να καταλάβεις ποια μέρα είναι "σήμερα" ή "αύριο".
        """),
    );

    _chatSession = _model!.startChat();
  }

  // 4. SEND MESSAGE FUNCTION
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

  @override
  Widget build(BuildContext context) {
    // --- colors close to your figma ---
    const Color bgColor = Color(0xFFEBD9D6);
    const Color botBubble = Color(0xFFBFE7EA); // γαλάζιο
    const Color userBubble = Color(0xFFB7BCC4); // γκρι
    const Color inputFill = Color(0xFFBFE7EA); // κάτω bar
    final media = MediaQuery.of(context);
    final double verticalGap = media.size.height * 0.02; // ~2% ύψος

    return Scaffold(
      backgroundColor: bgColor,

      // ✅ Χρησιμοποιούμε ΑΥΤΟ ακριβώς χωρίς αλλαγές
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 2),

      body: Stack(
        children: [
          // ✅ Background image/pattern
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
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: verticalGap * 3),

                  const CenteredTitleBar(
                    title: 'AI Chatbot',
                    showBack: false,
                    icon: Icons.chat_bubble_outline,
                  ),

                  SizedBox(height: verticalGap),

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
                        messageDecorationBuilder:
                            (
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
                        avatarBuilder:
                            (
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

                  const SizedBox(height: 6),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
