import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/app_providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _goal = 'Quick & easy';

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (!_formKey.currentState!.validate()) return;
    await saveOnboardingComplete(ref, _nameController.text);
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
            builder: (context, constraints) => Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Form(
                        key: _formKey,
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                  height:
                                      constraints.maxWidth > 650 ? 330 : 265,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(28),
                                      color: colors.surfaceContainerHighest,
                                      image: const DecorationImage(
                                          image: AssetImage(
                                              'assets/images/meal_placeholder.png'),
                                          fit: BoxFit.cover))),
                              const SizedBox(height: 28),
                              Text('A little more joy,\none meal at a time.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(height: 1.12)),
                              const SizedBox(height: 10),
                              Text('Let’s make this feel like your kitchen.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(
                                          color: colors.onSurfaceVariant)),
                              const SizedBox(height: 25),
                              TextFormField(
                                controller: _nameController,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(
                                    labelText: 'What should we call you?',
                                    hintText: 'Your name',
                                    prefixIcon: Icon(Icons.person_outline)),
                                validator: (value) =>
                                    value == null || value.trim().length < 2
                                        ? 'Please enter at least 2 characters.'
                                        : null,
                              ),
                              const SizedBox(height: 15),
                              DropdownButtonFormField<String>(
                                value: _goal,
                                decoration: const InputDecoration(
                                    labelText: 'What are you in the mood for?',
                                    prefixIcon: Icon(Icons.tune_rounded)),
                                items: const [
                                  'Quick & easy',
                                  'Healthy ideas',
                                  'Comfort food',
                                  'A little adventure'
                                ]
                                    .map((item) => DropdownMenuItem(
                                        value: item, child: Text(item)))
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null)
                                    setState(() => _goal = value);
                                },
                              ),
                              const SizedBox(height: 23),
                              SizedBox(
                                  width: double.infinity,
                                  height: 54,
                                  child: FilledButton.icon(
                                      onPressed: _continue,
                                      icon: const Icon(
                                          Icons.arrow_forward_rounded),
                                      label: const Text('Let’s get cooking'))),
                            ]),
                      ),
                    ),
                  ),
                )),
      ),
    );
  }
}
