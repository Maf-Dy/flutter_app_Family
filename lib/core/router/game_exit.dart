/// How the host left a game screen. Null (system back) means "back to the lobby".
enum GameExit {
  newRound,
  endGame,

  /// The names were read out; the family game on everyone's phone comes next.
  play,
}
