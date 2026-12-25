import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riff/core/di/dependency_injection.dart';
import 'package:riff/features/home/feed/Ui/widgets/feed/feed_screen_body.dart';
import 'package:riff/features/home/feed/logic/cubit/feed/feed_cubit.dart';
import 'package:riff/features/home/core/logic/cubit/home_cubit.dart';
import 'package:riff/features/home/core/logic/cubit/home_state.dart';
import 'package:riff/core/widgets/riff_layout.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<FeedCubit>()..getPosts(),
      child: _FeedRefreshListener(
        child: BlocListener<HomeCubit, HomeState>(
          // Only on coming back from another tab: the profile loading reports
          // the tab too, and must not fetch the feed a second time.
          listenWhen: (before, now) =>
              now is ChangeScreen &&
              now.index == 0 &&
              before is ChangeScreen &&
              before.index != 0,
          listener: (context, _) =>
              context.read<FeedCubit>().getPosts(refresh: true),
          child: RiffColumn(
            maxWidth: riffPostColumn(context),
            child: const FeedScreenBody(),
          ),
        ),
      ),
    );
  }
}

/// Refreshes the feed when [FeedCubit.requestRefresh] fires (e.g. after a new
/// post finishes uploading), so the just-created post appears without the user
/// having to pull-to-refresh. Lives below the [BlocProvider] so it can reach the
/// feed cubit via context.
class _FeedRefreshListener extends StatefulWidget {
  const _FeedRefreshListener({required this.child});

  final Widget child;

  @override
  State<_FeedRefreshListener> createState() => _FeedRefreshListenerState();
}

class _FeedRefreshListenerState extends State<_FeedRefreshListener> {
  StreamSubscription<void>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = FeedCubit.refreshRequests.listen((_) {
      if (mounted) context.read<FeedCubit>().getPosts(refresh: true);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
