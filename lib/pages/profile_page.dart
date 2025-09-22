import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth/auth_service.dart';
import '../theme_provider.dart';
import 'glossary_page.dart';
import 'login_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final themeProvider = Provider.of<ThemeProvider>(context);
    final userEmail = auth.getCurrentUserEmail() ?? "Guest";

    void signOut() async {
      await auth.signOut();
      if (context.mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
        );
      }
    }

    final Color primaryColor = themeProvider.isDarkMode
        ? Colors.tealAccent.shade700
        : Colors.green.shade700;
    final Color textColor = Colors.white;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: primaryColor,
        title: Text(
          "Profile",
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(
              themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
              color: textColor,
            ),
            onPressed: () => themeProvider.toggleTheme(),
          ),
          IconButton(
            onPressed: signOut,
            icon: Icon(Icons.logout, color: textColor),
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        color: themeProvider.isDarkMode ? Colors.black : Colors.white,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: primaryColor,
              child: const Icon(Icons.person, size: 50, color: Colors.white),
            ),
            const SizedBox(height: 15),
            Text(
              "Logged in as:",
              style: TextStyle(
                color: themeProvider.isDarkMode
                    ? Colors.white70
                    : Colors.black54,
                fontSize: 16,
              ),
            ),
            Text(
              userEmail,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: themeProvider.isDarkMode ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GlossaryPage()),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text("Open Glossary"),
            ),
          ],
        ),
      ),
    );
  }
}
