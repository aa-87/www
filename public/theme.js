(function () {
  var root = document.documentElement;
  var saved;
  try { saved = localStorage.getItem('mio-theme'); } catch (e) {}
  if (saved === 'light' || saved === 'dark') root.setAttribute('data-theme', saved);
  document.addEventListener('DOMContentLoaded', function () {
    var button = document.getElementById('theme');
    if (!button) return;
    button.hidden = false;
    function dark() {
      return root.getAttribute('data-theme') === 'dark' ||
        (!root.hasAttribute('data-theme') && window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches);
    }
    function label() { var night = dark(); button.textContent = night ? 'Light mode' : 'Dark mode'; button.setAttribute('aria-label', night ? 'Switch to light mode' : 'Switch to dark mode'); }
    label();
    button.addEventListener('click', function () {
      var next = dark() ? 'light' : 'dark';
      root.setAttribute('data-theme', next);
      try { localStorage.setItem('mio-theme', next); } catch (e) {}
      label();
    });
    if (window.matchMedia) {
      var media = window.matchMedia('(prefers-color-scheme: dark)');
      if (media.addEventListener) media.addEventListener('change', label);
    }
  });
}());
