import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_colors.dart';
import '../core/services/gemini_ai_service.dart';
import '../core/services/local_storage_service.dart';
import '../core/widgets/glass_card.dart';
import '../providers/gamification_provider.dart';
import '../providers/theme_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final TextEditingController _apiKeyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _apiKeyController.text = LocalStorageService().loadApiKey();
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  void _saveApiKey() {
    final key = _apiKeyController.text.trim();
    LocalStorageService().saveApiKey(key);
    GeminiAIService().setApiKey(key);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.accentEmerald,
        content: Text("Gemini API key saved! Online AI parsing enabled."),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userStats = ref.watch(gamificationProvider);

    final badges = [
      {"name": "Early Bird", "icon": "🌅", "desc": "Woke up before 6 AM"},
      {"name": "AI Strategist", "icon": "🤖", "desc": "Parsed 5 AI schedules"},
      {"name": "Streak Runner", "icon": "🔥", "desc": "7 days streak maintained"},
      {"name": "Deep Worker", "icon": "🧠", "desc": "Logged 300+ focus minutes"},
    ];

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: Text(
          "Profile & Ranks",
          style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Rank Card
            GlassCard(
              borderRadius: 24,
              padding: const EdgeInsets.all(20),
              borderColor: AppColors.primary.withOpacity(0.4),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.primaryGradient,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.4),
                              blurRadius: 16,
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(Icons.shield_rounded, color: Colors.white, size: 36),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userStats.rankTitle,
                              style: GoogleFonts.outfit(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "Level ${userStats.level} • ${userStats.totalXp} Total XP",
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.accentCyan,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: userStats.levelProgress,
                      minHeight: 8,
                      backgroundColor: isDark ? AppColors.darkSurface : Colors.grey.shade300,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryLight),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Level ${userStats.level}", style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMutedDark)),
                      Text("${userStats.currentLevelXp} / 250 XP to Level ${userStats.level + 1}", style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.accentCyan)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Achievement Badges
            Text(
              "ACHIEVEMENT BADGES",
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
              ),
            ),
            const SizedBox(height: 12),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.1,
              ),
              itemCount: badges.length,
              itemBuilder: (context, index) {
                final b = badges[index];
                return GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  borderRadius: 16,
                  child: Row(
                    children: [
                      Text(b['icon']!, style: const TextStyle(fontSize: 26)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(b['name']!, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700)),
                            Text(b['desc']!, style: GoogleFonts.inter(fontSize: 10, color: AppColors.textMutedDark), maxLines: 1),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            // Preferences & API Key Settings
            Text(
              "SETTINGS & INTEGRATIONS",
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
              ),
            ),
            const SizedBox(height: 12),

            GlassCard(
              borderRadius: 20,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text("Dark Mode Theme", style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600)),
                    subtitle: Text("Sleek neon glassmorphic palette", style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMutedDark)),
                    value: isDark,
                    activeColor: AppColors.primary,
                    onChanged: (val) => ref.read(themeProvider.notifier).toggleTheme(),
                  ),
                  const Divider(color: AppColors.darkGlassBorder),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _apiKeyController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: "Google Gemini API Key (Optional)",
                      hintText: "AIzaSy...",
                      prefixIcon: const Icon(Icons.key_rounded, color: AppColors.accentCyan),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.save_rounded, color: AppColors.accentEmerald),
                        onPressed: _saveApiKey,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Optional: Paste2Plan works 100% offline with built-in intelligent regex extraction if no API key is provided.",
                    style: GoogleFonts.inter(fontSize: 10, color: AppColors.textMutedDark),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
