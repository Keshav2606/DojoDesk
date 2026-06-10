import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppStage { splash, login, home }

class AppStageController extends Notifier<AppStage> {
  @override
  AppStage build() => AppStage.splash;

  void setStage(AppStage stage) {
    state = stage;
  }
}

class SelectedNavIndexController extends Notifier<int> {
  @override
  int build() => 0;

  void setIndex(int index) {
    state = index;
  }
}

class SelectedMoreIndexController extends Notifier<int> {
  @override
  int build() => 0;

  void setIndex(int index) {
    state = index;
  }
}

class AddStudentFormIntentController extends Notifier<int> {
  @override
  int build() => 0;

  void requestOpen() {
    state += 1;
  }
}

final appStageProvider = NotifierProvider<AppStageController, AppStage>(
  AppStageController.new,
);

final selectedNavIndexProvider =
    NotifierProvider<SelectedNavIndexController, int>(
      SelectedNavIndexController.new,
    );

final selectedMoreIndexProvider =
    NotifierProvider<SelectedMoreIndexController, int>(
      SelectedMoreIndexController.new,
    );

final addStudentFormIntentProvider =
    NotifierProvider<AddStudentFormIntentController, int>(
      AddStudentFormIntentController.new,
    );
