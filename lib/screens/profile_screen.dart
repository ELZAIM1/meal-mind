import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/app_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: ref.read(userNameProvider));
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await updateUserName(ref, _nameController.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Name updated. Welcome back!'),
      behavior: SnackBarBehavior.floating,
      duration: Duration(milliseconds: 1400),
    ));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final name = ref.watch(userNameProvider);
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
        child: CustomScrollView(slivers: [
      SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 35),
          sliver: SliverToBoxAdapter(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back_rounded)),
                const SizedBox(height: 14),
                Row(children: [
                  CircleAvatar(
                      radius: 33,
                      backgroundColor: colors.primaryContainer,
                      child: Text(
                          name.isEmpty
                              ? '☺'
                              : name.characters.first.toUpperCase(),
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(color: colors.onPrimaryContainer))),
                  const SizedBox(width: 15),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text('Your kitchen profile',
                            style: Theme.of(context).textTheme.titleLarge),
                        Text(
                            name.isEmpty
                                ? 'Make yourself at home.'
                                : 'Nice to see you, $name.',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: colors.onSurfaceVariant)),
                      ])),
                ]),
                const SizedBox(height: 27),
                Text('What should we call you?',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                Form(
                    key: _formKey,
                    child: TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _save(),
                      decoration: const InputDecoration(
                          labelText: 'Your name',
                          prefixIcon: Icon(Icons.person_outline_rounded)),
                      validator: (value) =>
                          value == null || value.trim().length < 2
                              ? 'Please enter at least 2 characters.'
                              : null,
                    )),
                const SizedBox(height: 13),
                SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                        onPressed: _save,
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Save my name'))),
                const SizedBox(height: 30),
                Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(19),
                    decoration: BoxDecoration(
                        color: colors.secondaryContainer.withValues(alpha: .65),
                        borderRadius: BorderRadius.circular(22)),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Icon(Icons.auto_awesome_rounded,
                                color: colors.primary),
                            const SizedBox(width: 9),
                            Text('A little AI in your kitchen',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700))
                          ]),
                          const SizedBox(height: 11),
                          const Text(
                              'MealMind uses Google Gemini 3.5 Flash-Lite as a cooking companion. Ask it to explain a step, suggest an ingredient swap, adjust portions, or think of a side dish.'),
                          const SizedBox(height: 9),
                          Text(
                              'AI replies are suggestions. Check ingredients carefully, especially for allergies.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: colors.onSurfaceVariant)),
                          const SizedBox(height: 13),
                          Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton.tonalIcon(
                                  onPressed: () => context.go('/assistant'),
                                  icon: const Icon(Icons.chat_rounded),
                                  label: const Text('Ask the AI cook'))),
                        ])),
              ]))),
    ]));
  }
}
