abstract class AdBlockRepository {
  String getInjectionScript();
  String getMutationObserverScript();
  List<String> getBlockedSelectors();
}
