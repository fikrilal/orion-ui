import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/stays/sheets/stays_inbox_reply_sheet.dart';
import 'package:orion_ui_example/examples/stays/state/stays_controller.dart';
import 'package:orion_ui_example/examples/stays/state/stays_models.dart';

/// Clean Messages tab using an open flat list of `OrionSwipeActionRow` threads
/// separated by subtle hairlines, with a scoped bottom-sheet reply flow.
class StaysInboxScreen extends StatelessWidget {
  const StaysInboxScreen({
    super.key,
    required this.controller,
    required this.toastController,
  });

  final StaysController controller;
  final OrionToastController toastController;

  void _archiveThread(InboxThread thread) {
    controller.archiveThread(thread.id);
    OrionToast.info(
      'Conversation archived',
      description: thread.hostName,
      action: OrionToastAction(
        label: 'Undo',
        onPressed: () => controller.restoreThread(thread.id),
      ),
      controller: toastController,
    );
  }

  Future<void> _openReplySheet(BuildContext context, InboxThread thread) {
    controller.markThreadRead(thread.id);
    return showStaysInboxReplySheet(
      context: context,
      thread: thread,
      controller: controller,
      toastController: toastController,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final bool isWide = MediaQuery.sizeOf(context).width >= 760.0;
    final double hPad = isWide ? 24.0 : 16.0;
    final List<InboxThread> threads = controller.visibleThreads;
    final int unread = controller.unreadCount;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        hPad,
        safe.top + 20.0,
        hPad,
        safe.bottom + 112.0,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Messages',
                style: TextStyle(
                  fontSize: 28.0,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.6,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 4.0),
              Text(
                unread > 0
                    ? '$unread unread · Swipe rows to mark read or archive'
                    : 'All caught up · Swipe rows to organize',
                style: TextStyle(
                  fontSize: 13.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: OrionSpacing.space20),
              if (threads.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 56.0),
                  child: Column(
                    children: <Widget>[
                      Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 36.0,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: OrionSpacing.space12),
                      Text(
                        'No messages right now',
                        style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        'Messages from hosts and reservations appear here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.0,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              else
                for (int i = 0; i < threads.length; i++) ...<Widget>[
                  if (i > 0)
                    Container(height: 1.0, color: scheme.outlineVariant),
                  OrionSwipeActionRow(
                    key: ValueKey<String>('stays-thread-${threads[i].id}'),
                    leading: <OrionSwipeAction>[
                      OrionSwipeAction(
                        icon: Icon(
                          threads[i].unread
                              ? Icons.mark_email_read_outlined
                              : Icons.mark_email_unread_outlined,
                        ),
                        label: threads[i].unread ? 'Read' : 'Unread',
                        background: scheme.primary,
                        foreground: scheme.onPrimary,
                        onPressed: () =>
                            controller.toggleThreadRead(threads[i].id),
                      ),
                    ],
                    trailing: <OrionSwipeAction>[
                      OrionSwipeAction(
                        icon: const Icon(Icons.archive_outlined),
                        label: 'Archive',
                        background: OrionColors.destructiveFill(scheme),
                        foreground: OrionColors.onDestructiveFill(scheme),
                        onPressed: () => _archiveThread(threads[i]),
                      ),
                    ],
                    child: _InboxRowContent(
                      thread: threads[i],
                      onTap: () => _openReplySheet(context, threads[i]),
                    ),
                  ),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InboxRowContent extends StatelessWidget {
  const _InboxRowContent({required this.thread, required this.onTap});

  final InboxThread thread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final InboxMessage latest = thread.latestMessage;

    return ColoredBox(
      color: scheme.surface,
      child: OrionPressable(
        onTap: onTap,
        pressedScale: 0.992,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  OrionAvatar(
                    name: thread.hostName,
                    size: OrionAvatarSize.large,
                  ),
                  if (thread.unread)
                    PositionedDirectional(
                      top: 0.0,
                      end: 0.0,
                      child: Container(
                        width: 11.0,
                        height: 11.0,
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: scheme.surface, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            thread.hostName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15.0,
                              fontWeight: thread.unread
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: OrionSpacing.space8),
                        Text(
                          latest.timestamp,
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: thread.unread
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: thread.unread
                                ? scheme.onSurface
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      '${thread.stayTitle} · ${thread.dateSummary}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      latest.isMe ? 'You: ${latest.text}' : latest.text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.38,
                        fontWeight: thread.unread
                            ? FontWeight.w500
                            : FontWeight.w400,
                        color: thread.unread
                            ? scheme.onSurface
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
