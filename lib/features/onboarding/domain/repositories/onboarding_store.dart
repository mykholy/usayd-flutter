/// Remembers that the learner has seen the welcome pages on this device.
abstract interface class OnboardingStore {
  Future<bool> seen();

  Future<void> markSeen();
}
