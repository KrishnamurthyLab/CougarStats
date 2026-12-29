/* MathJax recovery.
 *
 * MathJax 2 loads itself in pieces from the CDN (MathJax.js, its config file,
 * the output code, the font data, ...) and never retries a piece that fails
 * to load. One failed request is enough to break the math for the rest of the
 * visit: if the output code is the piece that failed, every expression on the
 * page, and every one rendered later, shows "[Math Processing Error]" until
 * the page is reloaded.
 *
 * This file must be loaded before MathJax.js. It makes a failed piece recover
 * on its own:
 *   - MathJax.js itself fails        -> load it again (last try: second CDN)
 *   - a piece fails during start-up  -> start MathJax again once it has
 *                                       finished starting
 *   - a piece fails later on         -> load that piece again, then typeset
 *                                       the page again
 * Nothing here runs unless a MathJax file fails to load.
 */
(function () {
  /* Run once only, and never over a MathJax that is already on the page. */
  if (window.csMathJaxFailed || (window.MathJax && window.MathJax.Hub)) return;

  var FALLBACK = 'https://cdnjs.cloudflare.com/ajax/libs/mathjax/2.7.9/MathJax.js';
  var MAX_FILE_TRIES = 2;   // extra attempts per file
  var MAX_RESTARTS = 2;     // extra attempts for MathJax as a whole
  var fileTries = {};
  var restarts = 0;
  var restartPending = false;

  function mathJaxTags() {
    var tags = document.getElementsByTagName('script'), found = [];
    for (var i = 0; i < tags.length; i++) {
      if (/(^|\/)MathJax\.js(\?.*)?$/.test(tags[i].getAttribute('src') || '')) found.push(tags[i]);
    }
    return found;
  }

  /* Start MathJax from scratch. Only used when it never got as far as
   * typesetting, so the TeX on the page is still untouched. */
  function restart() {
    if (restarts >= MAX_RESTARTS) return;
    restarts++;
    restartPending = false;

    var tags = mathJaxTags();
    var src = tags.length ? tags[0].src : FALLBACK + '?config=TeX-AMS-MML_HTMLorMML';
    if (restarts === MAX_RESTARTS) {
      src = FALLBACK + (src.indexOf('?') >= 0 ? src.slice(src.indexOf('?')) : '');
    }
    for (var i = 0; i < tags.length; i++) tags[i].parentNode.removeChild(tags[i]);

    var message = document.getElementById('MathJax_Message');
    if (message && message.parentNode) message.parentNode.removeChild(message);

    window.MathJax = stub();
    var script = document.createElement('script');
    script.type = 'text/javascript';
    script.async = true;
    script.onerror = function () { setTimeout(restart, 1500); };
    script.src = src;
    document.head.appendChild(script);
  }

  function clearErrors() {
    var errors = document.querySelectorAll('.MathJax_Error');
    for (var i = 0; i < errors.length; i++) {
      if (errors[i].parentNode) errors[i].parentNode.removeChild(errors[i]);
    }
  }

  function watch(MJ) {
    var Hub = MJ.Hub, Ajax = MJ.Ajax;

    Hub.Register.MessageHook('file load error', function (message) {
      var file = message[1];

      /* Failed while MathJax was still starting: it carries on without that
       * piece and ends up unable to typeset. Start it again afterwards. */
      if (!MJ.isReady) {
        restartPending = true;
        return;
      }

      fileTries[file] = (fileTries[file] || 0) + 1;
      if (fileTries[file] > MAX_FILE_TRIES) return;

      /* MathJax posts this message before it has finished recording the
       * failure, hence the delay (which also spaces the attempts out). */
      setTimeout(function () {
        if (window.MathJax !== MJ) return;
        delete Ajax.loaded[file];
        Ajax.Require(file, function (status) {
          if (status !== Ajax.STATUS.OK) return;
          Hub.Queue(clearErrors, ['Reprocess', Hub]);
        });
      }, 1000 * fileTries[file]);
    });

    Hub.Register.StartupHook('End', function () {
      if (restartPending && window.MathJax === MJ) setTimeout(restart, 1000);
    });
  }

  /* MathJax calls AuthorInit() once, as soon as MathJax.js has run and
   * before it requests any other file. */
  function stub() {
    return { AuthorInit: function () { watch(window.MathJax); } };
  }

  window.MathJax = stub();

  /* Called from the onerror attribute of the MathJax.js script tag. */
  window.csMathJaxFailed = function () { setTimeout(restart, 1500); };
})();
