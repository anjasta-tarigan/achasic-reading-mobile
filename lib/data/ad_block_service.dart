import 'package:reading_apps/domain/ad_block_repository.dart';

class AdBlockService implements AdBlockRepository {
  @override
  List<String> getBlockedSelectors() {
    return const [
      // Google AdSense
      'ins.adsbygoogle',
      'div.adsbygoogle',

      // Google Ad Manager (GPT)
      'div[id^="div-gpt-ad"]',
      'div[id^="google_ads"]',

      // Ad network iframes (specific sources only)
      'iframe[src*="doubleclick.net"]',
      'iframe[src*="googlesyndication.com"]',
      'iframe[src*="adservice.google"]',
      'iframe[src*="ad.doubleclick"]',

      // Common ad wrapper IDs/classes (exact patterns)
      'div[class^="ad-container"]',
      'div[class^="ad-wrapper"]',
      'div[class^="ad-box"]',
      'div[class^="sticky-ad"]',
      'div[class^="popup-ad"]',
      'div[id^="popup-ad"]',

      // Gambling/scam links
      'a[href*="betting"]',
      'a[href*="casino"]',
      'a[href*="slot-"]',
    ];
  }

  @override
  String getInjectionScript() {
    final selectors = getBlockedSelectors();
    final selectorStr = selectors.map((s) => "'$s'").join(',');

    return '''
(function() {
  var selectors = [$selectorStr];
  var authKeywords = ['login', 'signin', 'sign-in', 'oauth', 'auth',
    'register', 'signup', 'sign-up', 'daftar', 'masuk'];

  function isInsideAuth(el) {
    var node = el;
    while (node && node !== document.body) {
      var id = (node.id || '').toLowerCase();
      var cls = (node.className || '').toString().toLowerCase();
      for (var i = 0; i < authKeywords.length; i++) {
        if (id.indexOf(authKeywords[i]) !== -1 ||
            cls.indexOf(authKeywords[i]) !== -1) {
          return true;
        }
      }
      node = node.parentElement;
    }
    return false;
  }

  function removeAds() {
    selectors.forEach(function(sel) {
      try {
        var els = document.querySelectorAll(sel);
        els.forEach(function(el) {
          if (isInsideAuth(el)) return;
          el.style.display = 'none';
          el.style.visibility = 'hidden';
          el.style.height = '0';
          el.style.overflow = 'hidden';
        });
      } catch(e) {}
    });
  }
  removeAds();
  ${getMutationObserverScript()}
})();
''';
  }

  @override
  String getMutationObserverScript() {
    final selectors = getBlockedSelectors();
    final selectorStr = selectors.map((s) => "'$s'").join(',');

    return '''
var adSelectors = [$selectorStr];
var authKeywords = ['login', 'signin', 'sign-in', 'oauth', 'auth',
  'register', 'signup', 'sign-up', 'daftar', 'masuk'];

function isInsideAuthCtx(el) {
  var node = el;
  while (node && node !== document.body) {
    var id = (node.id || '').toLowerCase();
    var cls = (node.className || '').toString().toLowerCase();
    for (var i = 0; i < authKeywords.length; i++) {
      if (id.indexOf(authKeywords[i]) !== -1 ||
          cls.indexOf(authKeywords[i]) !== -1) {
        return true;
      }
    }
    node = node.parentElement;
  }
  return false;
}

var observer = new MutationObserver(function(mutations) {
  mutations.forEach(function(mutation) {
    mutation.addedNodes.forEach(function(node) {
      if (node.nodeType === 1) {
        adSelectors.forEach(function(sel) {
          try {
            if (node.matches && node.matches(sel) &&
                !isInsideAuthCtx(node)) {
              node.style.display = 'none';
              node.style.height = '0';
            }
            var children = node.querySelectorAll(sel);
            children.forEach(function(child) {
              if (!isInsideAuthCtx(child)) {
                child.style.display = 'none';
                child.style.height = '0';
              }
            });
          } catch(e) {}
        });
      }
    });
  });
});
observer.observe(document.body, {
  childList: true,
  subtree: true
});
''';
  }
}
