import 'package:flutter/material.dart';

import '../models/poll.dart';
import '../services/api_service.dart';
import '../state/app_state.dart';
import '../widgets/poll_card.dart';

/// A single poll, opened from a https://vaaradhinews.com/poll/{id}/ link or a
/// poll notification. Accepts a prefetched poll or loads the poll by ID.
class PollDetailScreen extends StatefulWidget {
  const PollDetailScreen({super.key, this.poll, this.pollId})
      : assert((poll == null) != (pollId == null));

  final Poll? poll;
  final String? pollId;

  @override
  State<PollDetailScreen> createState() => _PollDetailScreenState();
}

class _PollDetailScreenState extends State<PollDetailScreen> {
  late Future<Poll?> _poll = _load();
  Future<Poll?> _load() => widget.poll != null
      ? Future.value(widget.poll)
      : ApiService.instance.getPollDetails(widget.pollId!);
  @override
  void didUpdateWidget(PollDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.poll != widget.poll || oldWidget.pollId != widget.pollId) {
      _poll = _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final telugu = AppState.instance.language == 'Telugu';
    return Scaffold(
      appBar: AppBar(title: Text(telugu ? 'పోల్' : 'Poll')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: FutureBuilder<Poll?>(
              future: _poll,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                final poll = snapshot.data;
                if (poll == null) {
                  return Text(
                      telugu ? 'పోల్ అందుబాటులో లేదు' : 'Poll unavailable',
                      key: const Key('poll_unavailable'));
                }
                return PollCard(poll: poll, trackExposure: false);
              }),
        ),
      ),
    );
  }
}
