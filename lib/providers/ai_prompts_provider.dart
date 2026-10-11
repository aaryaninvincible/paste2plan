import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/gemini_ai_service.dart';

class AIPromptsState {
  final bool isLoading;
  final String generatedText;
  final String? error;

  const AIPromptsState({
    this.isLoading = false,
    this.generatedText = '',
    this.error,
  });

  AIPromptsState copyWith({
    bool? isLoading,
    String? generatedText,
    String? error,
  }) {
    return AIPromptsState(
      isLoading: isLoading ?? this.isLoading,
      generatedText: generatedText ?? this.generatedText,
      error: error,
    );
  }
}

class AIPromptsNotifier extends StateNotifier<AIPromptsState> {
  AIPromptsNotifier() : super(const AIPromptsState());

  Future<void> generateRoutinePreset({
    required String goalType,
    required String details,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await GeminiAIService().generateRoutine(
        goalType: goalType,
        promptDetails: details,
      );
      state = state.copyWith(isLoading: false, generatedText: result);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: "Failed to generate routine: $e");
    }
  }

  void clearGenerated() {
    state = const AIPromptsState();
  }
}

final aiPromptsProvider = StateNotifierProvider<AIPromptsNotifier, AIPromptsState>((ref) {
  return AIPromptsNotifier();
});
