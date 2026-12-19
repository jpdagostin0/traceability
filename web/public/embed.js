/*
 * Traceability embed helper (https://tr.jpld001.workers.dev/embed.js), MIT.
 * Add once before </body> on a page with Traceability iframes:
 *   <script src="https://tr.jpld001.workers.dev/embed.js" defer></script>
 * - Lazy loading: an iframe with data-src (and no src) loads when it nears the viewport.
 * - Players scrolled out of view pause and resume when they come back (data-keep-playing opts out).
 * - Embeds with theme=auto follow the page: PreTeXt's dark-mode class on <html>, else
 *   prefers-color-scheme (data-theme-sync="off" opts out).
 * - Scripting: window.traceabilityListeners = function (player) {...}, or
 *   data-listeners="fnName" on an iframe, is called with a player once it is ready;
 *   Traceability.get(idOrElement) returns a player. A player has id, element, play(),
 *   pause(), seek(t), setTheme(mode), setCamera(view), setParam(name, value),
 *   setCaptions(on), setVoice({ muted, speaker, speed }), getState() (a Promise)
 *   and on(event, fn) / off(event, fn).
 * Plain ES2017 without dependencies; it speaks the embed's postMessage API (version 2).
 */
(function () {
  'use strict';
  if (window.Traceability && window.Traceability.version) return;

  var VERSION = 2;
  var script = document.currentScript;
  var origin = script && script.src ? new URL(script.src, location.href).origin : location.origin;
  var players = [];
  var counter = 0;

  function embedUrl(frame) {
    var src = frame.getAttribute('src') || frame.getAttribute('data-src') || '';
    try {
      return new URL(src, location.href);
    } catch (e) {
      return null;
    }
  }

  function isEmbed(frame) {
    if (frame.hasAttribute('data-traceability')) return true;
    var url = embedUrl(frame);
    return !!url && url.origin === origin && url.hash.indexOf('#/embed') === 0;
  }

  /** The embed's own theme option: only `auto` follows the page. */
  function embedTheme(frame) {
    var url = embedUrl(frame);
    var query = url ? url.hash.split('?')[1] || '' : '';
    return new URLSearchParams(query).get('theme') || 'auto';
  }

  function isPretext() {
    return !!document.querySelector('script[src*="pretext-core"], link[href*="_static/pretext"]');
  }

  /** The page's colour mode: PreTeXt's dark-mode class, common theme markers, else the system's. */
  function pageMode() {
    var root = document.documentElement;
    if (root.getAttribute('data-darkmode') === 'disabled') return 'light';
    if (root.classList.contains('dark-mode') || root.classList.contains('dark')) return 'dark';
    var marked = root.getAttribute('data-theme') || root.getAttribute('data-bs-theme') || root.getAttribute('data-color-scheme');
    if (marked === 'dark' || marked === 'light') return marked;
    // PreTeXt marks dark mode with the class, so a PreTeXt page without it is light.
    if (isPretext()) return 'light';
    return window.matchMedia && matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
  }

  function Player(frame) {
    this.element = frame;
    this.id = frame.id || 'traceability-' + ++counter;
    this.ready = false;
    this.playing = false;
    this.autoPaused = false;
    this._handlers = {};
    this._queue = [];
    this._replies = {};
    this._nextId = 1;
  }

  Player.prototype._post = function (message) {
    var target = this.element.contentWindow;
    if (target) target.postMessage(message, '*');
  };

  /** Sends a command; resolves with the embed's result, rejects with its error. */
  Player.prototype.send = function (command, args) {
    var self = this;
    return new Promise(function (resolve, reject) {
      var id = self.id + ':' + self._nextId++;
      var message = Object.assign({ traceability: VERSION, id: id, command: command }, args || {});
      self._replies[id] = { resolve: resolve, reject: reject };
      if (self.ready) self._post(message);
      else self._queue.push(message);
    });
  };

  Player.prototype.play = function () { return this.send('play'); };
  Player.prototype.pause = function () { return this.send('pause'); };
  Player.prototype.seek = function (time) { return this.send('seek', { time: Number(time) }); };
  Player.prototype.setTheme = function (theme) { return this.send('setTheme', { theme: theme }); };
  Player.prototype.setCamera = function (view) { return this.send('setCamera', { view: view }); };
  Player.prototype.setParam = function (name, value) { return this.send('setParam', { name: name, value: value }); };
  Player.prototype.setCaptions = function (on) { return this.send('setCaptions', { on: Boolean(on) }); };
  Player.prototype.setVoice = function (voice) { return this.send('setVoice', voice || {}); };
  Player.prototype.getState = function () { return this.send('getState'); };

  Player.prototype.on = function (event, fn) {
    (this._handlers[event] = this._handlers[event] || []).push(fn);
    return this;
  };

  Player.prototype.off = function (event, fn) {
    var list = this._handlers[event] || [];
    var at = list.indexOf(fn);
    if (at >= 0) list.splice(at, 1);
    return this;
  };

  Player.prototype._emit = function (event, data) {
    (this._handlers[event] || []).slice().forEach(function (fn) {
      try {
        fn(data);
      } catch (error) {
        console.error(error);
      }
    });
  };

  Player.prototype._receive = function (message) {
    if (message.type === 'reply' && message.id === this.id + ':probe') {
      // A frame that loaded its scene before this script ran answers the probe instead of `ready`.
      if (message.ok && message.result && message.result.duration !== null) this._becomeReady(message.result);
      return;
    }
    if (message.type === 'reply') {
      var waiting = this._replies[message.id];
      if (!waiting) return;
      delete this._replies[message.id];
      if (message.ok) waiting.resolve(message.result);
      else waiting.reject(new Error(message.error));
      return;
    }
    if (message.type !== 'event') return;
    if (message.event === 'play') this.playing = true;
    if (message.event === 'pause') this.playing = false;
    if (message.event === 'ready') this._becomeReady(message.data);
    else this._emit(message.event, message.data);
  };

  Player.prototype._becomeReady = function (state) {
    if (this.ready) return;
    this.ready = true;
    this.playing = !!(state && state.playing);
    var queued = this._queue;
    this._queue = [];
    queued.forEach(this._post, this);
    syncTheme(this);
    var named = this.element.getAttribute('data-listeners');
    var listener = named ? window[named] : window.traceabilityListeners;
    if (typeof listener === 'function') {
      try {
        listener(this);
      } catch (error) {
        console.error(error);
      }
    }
    this._emit('ready', state);
  };

  /** Asks a frame that may have announced `ready` before this script ran. */
  Player.prototype._probe = function () {
    var self = this;
    var tries = 0;
    var timer = setInterval(function () {
      if (self.ready || ++tries > 40) return clearInterval(timer);
      self._post({ traceability: VERSION, id: self.id + ':probe', command: 'getState' });
    }, 500);
  };

  function syncTheme(player) {
    if (!player.ready || embedTheme(player.element) !== 'auto') return;
    if (player.element.getAttribute('data-theme-sync') === 'off') return;
    player.setTheme(pageMode()).catch(function () {});
  }

  var lazy = 'IntersectionObserver' in window
    ? new IntersectionObserver(function (entries) {
        entries.forEach(function (entry) {
          if (!entry.isIntersecting) return;
          lazy.unobserve(entry.target);
          entry.target.setAttribute('src', entry.target.getAttribute('data-src'));
        });
      }, { rootMargin: '300px' })
    : null;

  var visibility = 'IntersectionObserver' in window
    ? new IntersectionObserver(function (entries) {
        entries.forEach(function (entry) {
          var player = find(entry.target);
          if (!player || !player.ready || player.element.hasAttribute('data-keep-playing')) return;
          if (!entry.isIntersecting && player.playing) {
            player.autoPaused = true;
            player.pause().catch(function () {});
          } else if (entry.isIntersecting && player.autoPaused) {
            player.autoPaused = false;
            player.play().catch(function () {});
          }
        });
      })
    : null;

  function find(element) {
    for (var i = 0; i < players.length; i++) if (players[i].element === element) return players[i];
    return null;
  }

  function register(frame) {
    if (find(frame) || !isEmbed(frame)) return;
    var player = new Player(frame);
    players.push(player);
    frame.addEventListener('load', function () {
      player._probe();
    });
    if (!frame.getAttribute('src') && frame.getAttribute('data-src')) {
      if (lazy) lazy.observe(frame);
      else frame.setAttribute('src', frame.getAttribute('data-src'));
    } else {
      player._probe();
    }
    if (visibility) visibility.observe(frame);
  }

  function scan(root) {
    var frames = (root || document).querySelectorAll('iframe');
    for (var i = 0; i < frames.length; i++) register(frames[i]);
  }

  window.addEventListener('message', function (event) {
    var message = event.data;
    if (!message || message.traceability !== VERSION) return;
    for (var i = 0; i < players.length; i++) {
      if (players[i].element.contentWindow === event.source) return players[i]._receive(message);
    }
  });

  function syncAll() {
    players.forEach(syncTheme);
  }
  new MutationObserver(syncAll).observe(document.documentElement, {
    attributes: true,
    attributeFilter: ['class', 'data-darkmode', 'data-theme', 'data-bs-theme', 'data-color-scheme'],
  });
  if (window.matchMedia) {
    var scheme = matchMedia('(prefers-color-scheme: dark)');
    if (scheme.addEventListener) scheme.addEventListener('change', syncAll);
  }

  // Frames added later (single-page apps, PreTeXt knowls) are picked up too.
  new MutationObserver(function (records) {
    records.forEach(function (record) {
      record.addedNodes.forEach(function (node) {
        if (node.nodeType !== 1) return;
        if (node.tagName === 'IFRAME') register(node);
        else scan(node);
      });
    });
  }).observe(document.documentElement, { childList: true, subtree: true });

  window.Traceability = {
    version: VERSION,
    /** The player of an iframe, by element or id; null for anything else. */
    get: function (target) {
      if (typeof target === 'string') {
        for (var i = 0; i < players.length; i++) if (players[i].id === target) return players[i];
        target = document.getElementById(target);
      }
      if (target && target.tagName === 'IFRAME') register(target);
      return target ? find(target) : null;
    },
    /** Every Traceability player on the page. */
    players: function () {
      return players.slice();
    },
  };

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', function () { scan(); });
  else scan();
})();
