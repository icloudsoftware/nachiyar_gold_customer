class LoanState {
  final bool isLoading;
  final String errorMessage;

  const LoanState({
    this.isLoading = false,
    this.errorMessage = '',
  });

  LoanState copyWith({
    bool? isLoading,
    String? errorMessage,
  }) {
    return LoanState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

 
}
