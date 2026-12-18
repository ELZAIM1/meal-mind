import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/recipe.dart';
import '../services/ai_cooking_service.dart';

class AiKitchenScreen extends StatefulWidget {
  const AiKitchenScreen({super.key, this.recipe});
  final Recipe? recipe;

  @override
  State<AiKitchenScreen> createState() => _AiKitchenScreenState();
}

class _AiKitchenScreenState extends State<AiKitchenScreen> {
  final _service = AiCookingService();
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final List<AiTurn> _conversation = [];
  String? _error;
  bool _isSending = false;

  static const _suggestions = [
    'What can I use instead of butter?',
    'How can I make this vegetarian?',
    'Explain this step more simply',
    'Suggest a quick side dish',
  ];

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send([String? suggestion]) async {
    final text = (suggestion ?? _controller.text).trim();
    if (text.isEmpty || _isSending) return;
    _controller.clear();
    setState(() {
      _conversation.add(AiTurn(text: text, fromUser: true));
      _isSending = true;
      _error = null;
    });
    _scrollToBottom();
    try {
      final reply = await _service.ask(_conversation, recipe: widget.recipe);
      if (!mounted) return;
      setState(() {
        _conversation.add(AiTurn(text: reply, fromUser: false));
        _isSending = false;
      });
    } on DioException catch (error) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _error = error.response?.statusCode == 429
            ? 'The AI helper is busy. Wait a moment and try again.'
            : 'Could not reach the AI helper. Check your connection and try again.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _error = error is StateError
            ? 'Add your Gemini API key to enable this helper. See the setup note below.'
            : 'The AI helper could not answer just now. Please try again.';
      });
    }
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 260), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
        child: Column(children: [
      Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
          child: Row(children: [
            IconButton(
                onPressed: () =>
                    context.canPop() ? context.pop() : context.go('/home'),
                icon: const Icon(Icons.arrow_back_rounded)),
            Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(15)),
                child: Icon(Icons.auto_awesome_rounded, color: colors.primary)),
            const SizedBox(width: 11),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text('Kitchen companion',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  Text('Powered by Gemini 3.5 Flash-Lite',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant)),
                ])),
          ])),
      if (widget.recipe != null)
        Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(15)),
            child: Row(children: [
              const Icon(Icons.restaurant_menu_rounded, size: 18),
              const SizedBox(width: 8),
              Expanded(
                  child: Text('Talking about ${widget.recipe!.name}',
                      maxLines: 1, overflow: TextOverflow.ellipsis))
            ])),
      Expanded(
          child: _conversation.isEmpty
              ? _WelcomePanel(
                  isConfigured: _service.isConfigured,
                  suggestions: _suggestions,
                  onSuggestion: _send)
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
                  itemCount: _conversation.length + (_isSending ? 1 : 0),
                  itemBuilder: (context, index) => index == _conversation.length
                      ? const _ChatBubble(
                          text: 'Thinking up something helpful…',
                          fromUser: false,
                          isLoading: true)
                      : _ChatBubble(
                          text: _conversation[index].text,
                          fromUser: _conversation[index].fromUser))),
      if (_error != null)
        Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: colors.errorContainer,
                borderRadius: BorderRadius.circular(14)),
            child: Text(_error!,
                style: TextStyle(color: colors.onErrorContainer))),
      if (!_service.isConfigured && _conversation.isEmpty)
        Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
            child: Text(
                'To turn on AI, add a Gemini key with --dart-define=GEMINI_API_KEY=your_key',
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant))),
      Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
                child: TextField(
                    controller: _controller,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: const InputDecoration(
                        hintText: 'Ask about cooking…',
                        prefixIcon: Icon(Icons.chat_bubble_outline_rounded)))),
            const SizedBox(width: 9),
            SizedBox(
                height: 54,
                width: 54,
                child: FilledButton(
                    onPressed: _isSending ? null : _send,
                    style: FilledButton.styleFrom(
                        padding: EdgeInsets.zero, shape: const CircleBorder()),
                    child: const Icon(Icons.arrow_upward_rounded))),
          ])),
    ]));
  }
}

class _WelcomePanel extends StatelessWidget {
  const _WelcomePanel(
      {required this.isConfigured,
      required this.suggestions,
      required this.onSuggestion});
  final bool isConfigured;
  final List<String> suggestions;
  final ValueChanged<String> onSuggestion;
  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.fromLTRB(22, 35, 22, 20), children: [
        Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondaryContainer,
                shape: BoxShape.circle),
            child: const Text('👩‍🍳', style: TextStyle(fontSize: 36))),
        const SizedBox(height: 18),
        Text('Let’s figure it out together.',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text(
            isConfigured
                ? 'Ask for a swap, a simpler explanation, or a little dinner inspiration.'
                : 'Gemini can suggest ingredient swaps, explain recipe steps, adjust portions, and dream up side dishes.',
            style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 20),
        ...suggestions.map((suggestion) => Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: ActionChip(
                avatar: const Icon(Icons.auto_awesome_rounded, size: 17),
                label: Text(suggestion),
                onPressed: () => onSuggestion(suggestion)))),
      ]);
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble(
      {required this.text, required this.fromUser, this.isLoading = false});
  final String text;
  final bool fromUser;
  final bool isLoading;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Align(
        alignment: fromUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          margin: const EdgeInsets.only(bottom: 11),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: BoxDecoration(
              color: fromUser ? colors.primary : colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(19).copyWith(
                  bottomRight: fromUser ? const Radius.circular(5) : null,
                  bottomLeft: fromUser ? null : const Radius.circular(5))),
          child: isLoading
              ? Row(mainAxisSize: MainAxisSize.min, children: [
                  const SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(strokeWidth: 2)),
                  const SizedBox(width: 10),
                  Text(text),
                ])
              : Text(text,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(color: fromUser ? Colors.white : null)),
        ));
  }
}
