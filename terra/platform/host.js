// UI thread. Rendering and keyboard focus are owned by New Age's Flutter
// console. The simulation owns timing, key interpretation and music choice.
'use strict';
(function (root) {
  let worker, recovery, ended = false;
  let frameId;
  const audio = new Audio();
  let decoder, decodedUrl;
  audio.loop = true;
  audio.volume = 0.5;
  audio.preload = 'auto';

  function playIfAllowed() {
    if (!audio.hasAttribute('src') || !audio.paused) return;
    audio.play().catch(error => {
      // Autoplay may be blocked until the next trusted keyboard/pointer event.
      if (error.name !== 'NotAllowedError' && error.name !== 'AbortError') {
        console.warn('Terra Vitae music:', error.message);
      }
    });
  }
  function music(path) {
    decoder?.terminate();
    decoder = null;
    audio.pause();
    audio.removeAttribute('src');
    if (decodedUrl) URL.revokeObjectURL(decodedUrl);
    decodedUrl = null;
    if (path && /^\.\/art\/ogg\/[A-Za-z0-9_-]+\.ogg$/.test(path)) {
      const url = new URL('terra/' + path.slice(2), document.baseURI).href;
      if (audio.canPlayType('audio/ogg; codecs=vorbis')) {
        audio.src = url;
        playIfAllowed();
      } else {
        const job = new Worker(new URL('terra/vorbis.js', document.baseURI), {name:'Vorbis'});
        decoder = job;
        job.onmessage = ({data}) => {
          if (decoder !== job) return;
          decoder = null;
          if (data.error) { console.warn('Terra Vitae music:', data.error); return; }
          decodedUrl = URL.createObjectURL(new Blob([data.bytes], {type:'audio/wav'}));
          audio.src = decodedUrl;
          playIfAllowed();
        };
        job.postMessage(url);
      }
    } else {
      audio.load();
    }
  }
  function start(draw, status, action) {
    if (worker) return;
    function finish(message) {
      recovery = null;
      worker?.terminate();
      worker = null;
      music(null);
      ended = true;
      status(message + '\nPress Enter to reload.');
    }
    function error(message) {
      finish('Terra Vitae stopped.\n' + message + '\nM - XML Mods     L - Manage Saves');
    }
    window.addEventListener('keydown', playIfAllowed, true);
    window.addEventListener('pointerdown', playIfAllowed, true);
    try {
      worker = new Worker(new URL('terra/worker.js', document.baseURI), {name:'Terra Vitae'});
    } catch (reason) {
      error(reason.message);
      return;
    }
    worker.onerror = event => error(event.message || 'Unable to start the game worker.');
    worker.onmessage = ({data}) => {
      switch (data.type) {
        case 'frame':
          frameId = data.frameId;
          draw(data.bytes, data.position, data.choices);
          break;
        case 'music': music(data.data); break;
        case 'volume': audio.volume = Math.max(0, Math.min(1, data.data)); break;
        case 'title': {
          const {name, value} = data.data;
          if (name === 'saves') location.assign('saves.html');
          else if (name === 'import') location.assign('saves.html?import');
          else if (name === 'mods') location.assign('mods.html');
          else action(name, value);
          break;
        }
        case 'saveFailure':
          recovery = data.data;
          status('Save failed. The game is paused.\n' + recovery.message +
            (recovery.backup ? '\nE — Download pending campaign (.tvsave)' : '') +
            '\nR — Retry save\nReloading discards unsaved progress.');
          break;
        case 'saved':
          recovery = null;
          status('');
          break;
        case 'exit': finish('Terra Vitae closed.'); break;
        case 'error': error(data.data); break;
      }
    };
  }
  function input(key, repeat) {
    if (recovery) {
      if (repeat) return;
      const command = String.fromCharCode(key).toLowerCase();
      if (command === 'r') worker.postMessage({type:'retry'});
      if (command === 'e' && recovery.backup) {
        const link = document.createElement('a');
        link.download = 'terra-' + recovery.profile + '-pending.tvsave';
        link.href = URL.createObjectURL(new Blob([recovery.backup], {type:'application/json'}));
        link.click();
        setTimeout(() => URL.revokeObjectURL(link.href), 5000);
      }
      return;
    }
    if (ended && !repeat && (key === 109 || key === 77)) location.assign('mods.html');
    else if (ended && !repeat && (key === 108 || key === 76)) location.assign('saves.html');
    else if (ended && key === 10 && !repeat) location.reload();
    else if (worker) worker.postMessage({type:'key', key, repeat});
  }

  function click(key) {
    if (!recovery && worker) worker.postMessage({type:'click', key, frameId});
  }
  root.terraHost = {start, input, click};
})(globalThis);
