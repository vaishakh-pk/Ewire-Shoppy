/// Shared timing for the flying-heart and bottom-nav favorites reaction.
class WishlistAnimationTiming {
  WishlistAnimationTiming._();

  static const flightDuration = Duration(milliseconds: 700);
  static const navReactionDuration = Duration(milliseconds: 650);

  /// Normalized flight progress when the heart reaches the nav icon.
  static const landingTriggerT = 0.86;

  /// Flying heart scale at landing (nav icon is 22px, overlay heart is 28px).
  static const landingHeartScale = 22 / 28;
}
