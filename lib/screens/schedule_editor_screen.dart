import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/sound_constants.dart';
import '../core/services/speech_service.dart';
import '../core/utils/date_time_utils.dart';
import '../core/widgets/animated_category_pill.dart';
import '../core/widgets/glass_card.dart';
import '../core/widgets/glowing_button.dart';
import '../models/task_item.dart';
import '../providers/plan_state_provider.dart';

class ScheduleEditorScreen extends ConsumerStatefulWidget {
  const ScheduleEditorScreen({super.key});

  @override
  ConsumerState<ScheduleEditorScreen> createState() => _ScheduleEditorScreenState();
}

class _ScheduleEditorScreenState extends ConsumerState<ScheduleEditorScreen> {
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _titleController = TextEditingController(text: "Today's Execution Plan");
  bool _syncWithCalendar = true;
  bool _isListeningVoice = false;

  final List<Map<String, String>> _templates = [
    {
      "name": "AI Study Schedule",
      "text": """6:00 AM Wake Up & Sunlight
6:30 AM Exercise & Mobility
7:30 AM Breakfast & Coffee
9:00 AM Study AI & Deep Learning
1:00 PM High Protein Lunch
2:00 PM Code & Build Projects
6:00 PM Gym Session
10:30 PM Sleep & Recovery"""
    },
    {
      "name": "Gym & Fitness Routine",
      "text": """05:30 AM Pre-Workout & Water
06:00 AM Gym - Heavy Squats & Cardio
07:30 AM Protein Shake & Breakfast
09:00 AM Work & Focus Block
01:00 PM Lunch & 15m Walk
04:00 PM Evening Hydration & Stretch
08:00 PM Dinner
10:00 PM Sleep"""
    },
    {
      "name": "Developer Deep Work",
      "text": """07:00 AM Morning Planning & Espresso
08:00 AM Deep Work Block 1 - Core Architecture
11:30 AM Standup Meeting & Code Review
01:00 PM Healthy Lunch
02:00 PM Deep Work Block 2 - Feature Build
05:30 PM Gym & Cardio
08:00 PM Dinner & Reading
10:45 PM Wind Down"""
    },
  ];

  @override
  void dispose() {
    _textController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  void _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) {
      setState(() {
        _textController.text = data!.text!;
      });
      ref.read(planStateProvider.notifier).setRawText(data!.text!);
    }
  }

  void _toggleVoiceDictation() async {
    if (_isListeningVoice) {
      await SpeechService().stopListening();
      setState(() => _isListeningVoice = false);
    } else {
      final available = await SpeechService().initialize();
      if (!available) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Voice recognition permission unavailable.")),
        );
        return;
      }
      setState(() => _isListeningVoice = true);
      SpeechService().startListening(
        onResult: (words) {
          setState(() {
            _textController.text = words;
          });
          ref.read(planStateProvider.notifier).setRawText(words);
        },
      );
    }
  }

  void _editTaskModal(BuildContext context, int index, TaskItem task) {
    TimeOfDay startTime = task.startTime;
    TimeOfDay? endTime = task.endTime;
    TaskCategory category = task.category;
    TaskPriority priority = task.priority;
    bool isAlarm = task.isAlarmEnabled;
    bool isNotification = task.isNotificationEnabled;
    String sound = task.soundTone;
    final titleEditController = TextEditingController(text: task.title);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Edit Schedule Item",
                      style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: titleEditController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: "Task Title",
                        prefixIcon: Icon(Icons.title_rounded, color: AppColors.primaryLight),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: startTime,
                              );
                              if (picked != null) {
                                setModalState(() => startTime = picked);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.darkCard,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.darkGlassBorder),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Start Time", style: GoogleFonts.inter(fontSize: 10, color: AppColors.textMutedDark)),
                                  const SizedBox(height: 4),
                                  Text(DateTimeUtils.formatTimeOfDay(startTime), style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.accentCyan)),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: endTime ?? startTime,
                              );
                              if (picked != null) {
                                setModalState(() => endTime = picked);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.darkCard,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.darkGlassBorder),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("End Time (Optional)", style: GoogleFonts.inter(fontSize: 10, color: AppColors.textMutedDark)),
                                  const SizedBox(height: 4),
                                  Text(endTime != null ? DateTimeUtils.formatTimeOfDay(endTime!) : "Auto (1 hr)", style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primaryLight)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text("Category & Activity Sound", style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: TaskCategory.values.map((cat) {
                        return AnimatedCategoryPill(
                          category: cat,
                          isSelected: category == cat,
                          onTap: () {
                            setModalState(() {
                              category = cat;
                              sound = SoundConstants.getToneForCategory(cat.name);
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text("Alarm Active", style: GoogleFonts.inter(fontSize: 13, color: Colors.white)),
                            subtitle: Text("Full-screen ring", style: GoogleFonts.inter(fontSize: 10, color: AppColors.textMutedDark)),
                            value: isAlarm,
                            activeColor: AppColors.accentCyan,
                            onChanged: (val) => setModalState(() => isAlarm = val),
                          ),
                        ),
                        Expanded(
                          child: SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text("Notification", style: GoogleFonts.inter(fontSize: 13, color: Colors.white)),
                            subtitle: Text("Smart nudge", style: GoogleFonts.inter(fontSize: 10, color: AppColors.textMutedDark)),
                            value: isNotification,
                            activeColor: AppColors.primaryLight,
                            onChanged: (val) => setModalState(() => isNotification = val),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    GlowingButton(
                      text: "Save Changes",
                      icon: Icons.check,
                      onPressed: () {
                        final updated = task.copyWith(
                          title: titleEditController.text.trim().isNotEmpty
                              ? titleEditController.text.trim()
                              : task.title,
                          startTime: startTime,
                          endTime: endTime,
                          category: category,
                          priority: priority,
                          isAlarmEnabled: isAlarm,
                          isNotificationEnabled: isNotification,
                          soundTone: sound,
                        );
                        ref.read(planStateProvider.notifier).updateParsedTask(index, updated);
                        Navigator.pop(ctx);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final planState = ref.watch(planStateProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: Text(
          "Paste2Plan AI Engine",
          style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.paste_rounded, color: AppColors.accentCyan),
            tooltip: "Paste from Clipboard",
            onPressed: _pasteFromClipboard,
          ),
          IconButton(
            icon: Icon(
              _isListeningVoice ? Icons.mic : Icons.mic_none_rounded,
              color: _isListeningVoice ? AppColors.accentRose : AppColors.primaryLight,
            ),
            tooltip: "Voice Routine Input",
            onPressed: _toggleVoiceDictation,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Instruction Card
            GlassCard(
              padding: const EdgeInsets.all(16),
              borderRadius: 20,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Paste Schedule in Any Format",
                          style: GoogleFonts.outfit(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Extracts times, sounds, alarms, durations, and home widgets automatically.",
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Sample Routine Templates
            Text(
              "SAMPLE TEMPLATES",
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _templates.map((tmpl) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ActionChip(
                      backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
                      side: BorderSide(color: isDark ? AppColors.darkGlassBorder : AppColors.lightGlassBorder),
                      label: Text(
                        tmpl['name']!,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          _textController.text = tmpl['text']!;
                        });
                        ref.read(planStateProvider.notifier).setRawText(tmpl['text']!);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 16),

            // Plain Text Input Area
            Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? AppColors.darkGlassBorder : AppColors.lightGlassBorder,
                  width: 1.2,
                ),
              ),
              child: TextField(
                controller: _textController,
                maxLines: 8,
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 13,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
                onChanged: (val) => ref.read(planStateProvider.notifier).setRawText(val),
                decoration: InputDecoration(
                  hintText: "Paste your raw timetable or routine here...\n\nExample:\n6:00 AM Wake Up\n6:30 AM Exercise\n9:00 AM Study AI & ML\n1:00 PM Lunch\n6:00 PM Gym\n10:30 PM Sleep",
                  hintStyle: TextStyle(
                    color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
                    fontSize: 13,
                  ),
                  contentPadding: const EdgeInsets.all(16),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Parse Action Buttons (Smart Regex & Gemini AI)
            Row(
              children: [
                Expanded(
                  child: GlowingButton(
                    text: "Smart Parse Schedule",
                    icon: Icons.bolt_rounded,
                    isLoading: planState.isParsing,
                    onPressed: () {
                      ref.read(planStateProvider.notifier).parseInputText(useGemini: false);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filledTonal(
                  icon: const Icon(Icons.clear_rounded),
                  tooltip: "Clear Text",
                  onPressed: () {
                    setState(() => _textController.clear());
                    ref.read(planStateProvider.notifier).setRawText('');
                  },
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Parsed Items Preview Section
            if (planState.parsedTasks.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "EXTRACTED SCHEDULE (${planState.parsedTasks.length} EVENTS)",
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: AppColors.accentCyan,
                    ),
                  ),
                  Text(
                    "Tap to edit / customize sounds",
                    style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMutedDark),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Title input
              TextField(
                controller: _titleController,
                style: const TextStyle(fontWeight: FontWeight.w700),
                decoration: const InputDecoration(
                  labelText: "Plan Title",
                  prefixIcon: Icon(Icons.bookmark_outline_rounded, color: AppColors.primaryLight),
                ),
              ),

              const SizedBox(height: 12),

              // List of extracted tasks
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: planState.parsedTasks.length,
                itemBuilder: (context, index) {
                  final task = planState.parsedTasks[index];
                  final timeStr = DateTimeUtils.formatTimeRange(task.startTime, task.endTime);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      borderRadius: 16,
                      onTap: () => _editTaskModal(context, index, task),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              timeStr,
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryLight,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  task.title,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    AnimatedCategoryPill(category: task.category),
                                    const SizedBox(width: 6),
                                    Text(
                                      "🎵 ${SoundConstants.getToneDisplayName(task.soundTone).split(' ').first}",
                                      style: GoogleFonts.inter(fontSize: 10, color: AppColors.textMutedDark),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline_rounded, color: AppColors.accentRose, size: 20),
                            onPressed: () {
                              ref.read(planStateProvider.notifier).removeParsedTask(index);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              // Calendar Sync checkbox
              SwitchListTile(
                value: _syncWithCalendar,
                title: Text("Sync to Google / Device Calendar", style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600)),
                subtitle: Text("Creates calendar events alongside alarms", style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMutedDark)),
                activeColor: AppColors.accentCyan,
                onChanged: (val) => setState(() => _syncWithCalendar = val),
              ),

              const SizedBox(height: 20),

              // THE BIG USP ACTION: Generate Plan
              GlowingButton(
                text: "Generate Plan & Create All Alarms",
                icon: Icons.rocket_launch_rounded,
                isLoading: planState.isGenerating,
                gradient: AppColors.accentGradient,
                glowColor: AppColors.accentCyan,
                height: 58,
                onPressed: () async {
                  final success = await ref.read(planStateProvider.notifier).generateAndActivatePlan(
                        title: _titleController.text.trim(),
                        syncCalendar: _syncWithCalendar,
                      );
                  if (success && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: AppColors.accentEmerald,
                        content: Text("🎉 Alarms, reminders, timeline & widgets created successfully!"),
                      ),
                    );
                  }
                },
              ).animate().scale(duration: 300.ms),

              const SizedBox(height: 36),
            ],
          ],
        ),
      ),
    );
  }
}
