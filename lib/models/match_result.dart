/// MatchResult — represents a scored match between roles.
/// Used by all three dashboards (Farmer, Buyer, Logistics).
class MatchResult {
  final String id;
  final String name;

  /// 'buyer', 'farmer', 'logistics'
  final String role;

  /// One-line description shown on the card
  final String detail;
  final String state;
  final String phone;

  /// 0–100 composite score
  final int score;

  /// Excellent / Good / Fair / Low
  final String scoreLabel;

  /// Extra tag e.g. commodity, vehicle type
  final String tag;

  const MatchResult({
    required this.id,
    required this.name,
    required this.role,
    required this.detail,
    required this.state,
    required this.phone,
    required this.score,
    required this.scoreLabel,
    required this.tag,
  });

  static String labelFor(int score) {
    if (score >= 95) return 'Perfect Match';
    if (score >= 80) return 'Excellent';
    if (score >= 60) return 'Good';
    if (score >= 40) return 'Fair';
    return 'Low';
  }
}
