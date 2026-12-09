import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/tutorial_data.dart';
import 'computer_widgets.dart';

const _welcomeCode = '''// your first C program
#include <stdio.h>

int main(void) {
  printf("Hello, world!\\n");
  return 0;
}''';

/// Full-screen welcome page of the tutorial computer in the player's room.
class ComputerScreen extends StatelessWidget {
  const ComputerScreen({
    super.key,
    required this.onStart,
    required this.onLeave,
  });

  final VoidCallback onStart;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final questionCount = allLessons.isEmpty
        ? 0
        : allLessons.first.questions.length;

    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) onLeave();
      },
      child: Focus(
        autofocus: true,
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.escape) {
            onLeave();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: ComputerFrame(
          label: 'AT YOUR COMPUTER',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(
                      width: 330,
                      child: ComputerCodeWindow(
                        filename: 'hello.c',
                        code: _welcomeCode,
                        output: 'Hello, world!',
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: ComputerCenteredScroll(
                        child: _WelcomeText(
                          lessons: allLessons.length,
                          parts: tutorialParts.length,
                          questions: questionCount,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ComputerActionRow(
                primary: ComputerPrimaryButton(
                  label: 'START TUTORIAL',
                  onPressed: onStart,
                ),
                secondary: ComputerSecondaryButton(
                  label: 'Leave computer',
                  onPressed: onLeave,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeText extends StatelessWidget {
  const _WelcomeText({
    required this.lessons,
    required this.parts,
    required this.questions,
  });

  final int lessons;
  final int parts;
  final int questions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const ComputerSectionLabel('C BASICS · TUTORIAL · WILLOWMERE HAMLET'),
        const SizedBox(height: 14),
        Text(
          'Welcome to the C Basics Tutorial',
          style: computerBody(
            22,
            ComputerColors.text,
            weight: FontWeight.w700,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Learn C one small step at a time. Each lesson has a short '
          'explanation, an example program and a two-question test.',
          style: computerBody(13, ComputerColors.body, height: 1.55),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 55,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _StatCard(value: '$lessons', label: 'LESSONS'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(value: '$parts', label: 'PARTS'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(value: '$questions', label: 'QUESTION TESTS'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return ComputerPanel(
      padding: const EdgeInsets.fromLTRB(13, 11, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            value,
            style: computerPixel(14, ComputerColors.yellow, height: 1),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: computerBody(
              10,
              ComputerColors.soft,
              weight: FontWeight.w600,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}
