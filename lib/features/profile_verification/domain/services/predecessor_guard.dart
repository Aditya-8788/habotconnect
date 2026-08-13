class PredecessorGuard {
  const PredecessorGuard();

  bool isValid(String? predecessorId) {
    if (predecessorId == null) return false;
    return predecessorId.trim().isNotEmpty;
  }
}