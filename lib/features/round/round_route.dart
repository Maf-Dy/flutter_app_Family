import '../../core/router/game_exit.dart';
import '../room/domain/room.dart';

/// What the round screen needs from the room: plain values, no room state.
final class RoundArgs {
  const RoundArgs({required this.category, required this.slips, required this.players, this.readingOnly = false});

  final GameCategory category;
  final List<Slip> slips;

  /// Player ids in join order, so avatars keep the colours they had in the lobby.
  final List<String> players;

  /// Family online: only read the names out, then pop with [GameExit.play] to play on everyone's phone.
  final bool readingOnly;
}
