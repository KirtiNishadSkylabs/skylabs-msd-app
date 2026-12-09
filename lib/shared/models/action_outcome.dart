/// Result of a user action (add to cart, wishlist) to show as a message.
class ActionOutcome {
  final String message;
  final bool success;

  /// The user is signed out: offer the sign-in screen.
  final bool needsLogin;

  const ActionOutcome.ok(this.message) : success = true, needsLogin = false;

  const ActionOutcome.failed(this.message)
    : success = false,
      needsLogin = false;

  const ActionOutcome.signInRequired(this.message)
    : success = false,
      needsLogin = true;
}
