part of 'analytics_cubit.dart';

sealed class AnalyticsState extends Equatable {
  const AnalyticsState();

  @override
  List<Object?> get props => [];
}

class AnalyticsIdle extends AnalyticsState {
  const AnalyticsIdle();
}

class AnalyticsLoading extends AnalyticsState {
  const AnalyticsLoading();
}

class AnalyticsSuccess extends AnalyticsState {
  const AnalyticsSuccess();
}

class AnalyticsFailure extends AnalyticsState {
  const AnalyticsFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
