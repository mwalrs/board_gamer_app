
import 'package:flutter/material.dart';

import '../../../data/datasources/delay_notice_remote_data_source.dart';
import '../../../data/datasources/user_remote_data_source.dart';
import '../../../data/repositories/delay_notice_repository_impl.dart';
import '../../../data/repositories/user_repository_impl.dart';
import '../../../domain/entities/delay_notice_display.dart';
import '../../../domain/repositories/delay_notice_repository.dart';
import '../../../domain/repositories/user_repository.dart';
import '../../../domain/usecases/delay_display_usecase.dart';
import '../../../domain/usecases/user_display_name_usecase.dart';

class DelayNoticeList extends StatefulWidget {
  final String eventId;
  final DelayNoticeRepository? repository;
  final UserRepository? userRepository;

  const DelayNoticeList({
    super.key,
    required this.eventId,
    this.repository,
    this.userRepository,
  });

  @override
  State<DelayNoticeList> createState() => _DelayNoticeListState();
}

class _DelayNoticeListState extends State<DelayNoticeList> {
  late final DelayDisplayUseCase _displayUseCase =
  DelayDisplayUseCase(
    widget.repository ??
        DelayNoticeRepositoryImpl(
          DelayNoticeRemoteDataSource(),
        ),
  );

  late final UserDisplayNameUseCase _userUseCase =
  UserDisplayNameUseCase(
    widget.userRepository ??
        UserRepositoryImpl(
          UserRemoteDataSource(),
        ),
  );

  late Future<List<DelayNoticeDisplay>> _delayFuture;

  @override
  void initState() {
    super.initState();
    _loadDelays();
  }

  void _loadDelays() {
    _delayFuture = _displayUseCase.execute(widget.eventId);
  }

  Future<String> _getDisplayName(String userId) {
    return _userUseCase.execute(userId);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FutureBuilder<List<DelayNoticeDisplay>>(
      future: _delayFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return const Text(
            'Verspätungen konnten nicht geladen werden.',
          );
        }

        final notices = snapshot.data ?? [];

        if (notices.isEmpty) {
          return const SizedBox.shrink();
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Verspätungen',
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: 12),

                ...notices.map((notice) {
                  return FutureBuilder<String>(
                    future: _getDisplayName(notice.senderId),
                    builder: (context, nameSnapshot) {
                      final displayName =
                          nameSnapshot.data ?? 'Lade Teilnehmer...';

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.person_outline),
                            const SizedBox(width: 12),
                            Text(
                              displayName,
                              style: textTheme.bodyMedium,
                            ),
                            const SizedBox(width: 16),
                            Text(
                              '${notice.delayMinutes} Minuten',
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}
