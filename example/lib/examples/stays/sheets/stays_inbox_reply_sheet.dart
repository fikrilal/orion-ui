import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/stays/state/stays_controller.dart';
import 'package:orion_ui_example/examples/stays/state/stays_models.dart';

/// Opens a clean host reply bottom sheet scoped to the local [Navigator].
Future<void> showStaysInboxReplySheet({
  required BuildContext context,
  required InboxThread thread,
  required StaysController controller,
  required OrionToastController toastController,
}) {
  return showOrionBottomSheet<void>(
    context: context,
    useRootNavigator: false,
    fitContent: true,
    maxHeightFraction: 0.85,
    title: thread.hostName,
    subtitle: '${thread.stayTitle} · ${thread.dateSummary}',
    showCloseButton: true,
    builder: (BuildContext sheetContext, ScrollController scrollController) {
      return _InboxReplySheetBody(
        threadId: thread.id,
        controller: controller,
        toastController: toastController,
        scrollController: scrollController,
      );
    },
  );
}

class _InboxReplySheetBody extends StatefulWidget {
  const _InboxReplySheetBody({
    required this.threadId,
    required this.controller,
    required this.toastController,
    required this.scrollController,
  });

  final String threadId;
  final StaysController controller;
  final OrionToastController toastController;
  final ScrollController scrollController;

  @override
  State<_InboxReplySheetBody> createState() => _InboxReplySheetBodyState();
}

class _InboxReplySheetBodyState extends State<_InboxReplySheetBody> {
  late final TextEditingController _replyController;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _replyController = TextEditingController();
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _sendReply() async {
    final String text = _replyController.text.trim();
    if (_sending || text.isEmpty) return;
    setState(() => _sending = true);
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (!mounted) return;
    widget.controller.sendReply(widget.threadId, text);
    _replyController.clear();
    setState(() => _sending = false);
    OrionToast.success(
      'Reply sent',
      description: text,
      controller: widget.toastController,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, Widget? _) {
        final InboxThread? thread = widget.controller.findThread(
          widget.threadId,
        );
        if (thread == null) return const SizedBox.shrink();

        return SingleChildScrollView(
          controller: widget.scrollController,
          padding: const EdgeInsets.fromLTRB(
            OrionSpacing.space20,
            OrionSpacing.space8,
            OrionSpacing.space20,
            OrionSpacing.space20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (int i = 0; i < thread.messages.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(height: 10.0),
                Align(
                  alignment: thread.messages[i].isMe
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 320.0),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14.0,
                      vertical: 10.0,
                    ),
                    decoration: BoxDecoration(
                      color: thread.messages[i].isMe
                          ? scheme.primary
                          : scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(OrionRadii.radius16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          thread.messages[i].text,
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.4,
                            color: thread.messages[i].isMe
                                ? scheme.onPrimary
                                : scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        Text(
                          thread.messages[i].timestamp,
                          style: TextStyle(
                            fontSize: 11.0,
                            color: thread.messages[i].isMe
                                ? scheme.onPrimary
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: OrionSpacing.space20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    child: OrionTextField(
                      key: const ValueKey<String>('stays-inbox-reply-input'),
                      controller: _replyController,
                      hint: 'Write a message…',
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendReply(),
                    ),
                  ),
                  const SizedBox(width: OrionSpacing.space8),
                  OrionButton(
                    key: const ValueKey<String>('stays-inbox-reply-send'),
                    label: 'Send',
                    size: OrionButtonSize.medium,
                    isLoading: _sending,
                    onPressed: _sendReply,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
