// Host for the optional Emscripten reference in headless comparisons.
// The packaged browser game runs the Dart worker directly.
'use strict';
(function (root) {
  const HOME = '/home/web_user';
  const DATA = HOME + '/.lcs/';
  const persistentNames = ['saveTV3.0.dat', 'score.dat', 'TVRecord.txt'];
  const same = (a, b) => a === b || (a && b && a.length === b.length &&
      a.every((byte, i) => byte === b[i]));

  async function start(createTerra, files, restored, host) {
    let runtime, previous = restored, exitCode;
    // Asyncify only resumes on a fulfilled host promise. Surface a rejected
    // input or storage operation to the owner, leaving the failed simulation
    // suspended so it cannot overwrite the last successful checkpoint.
    let stop;
    const failed = new Promise((_, reject) => { stop = reject; });
    const suspend = task => async (...args) => {
      try {
        return await task(...args);
      } catch (reason) {
        stop(reason);
        return new Promise(() => {});
      }
    };
    const commit = async () => {
      const current = {};
      let changed = false;
      for (const name of persistentNames) {
        const path = DATA + name;
        if (runtime.FS.analyzePath(path).exists) current[name] = runtime.FS.readFile(path);
        if (!same(previous[name], current[name])) changed = true;
      }
      if (changed) {
        await host.persist(current);
        previous = current;
      }
    };
    const tv = {
      frame: host.frame, music: host.music, volume: host.volume, poll: host.poll,
      sleep: suspend(host.sleep), commit: suspend(commit),
      read: suspend(async () => {
        await commit();
        return await host.read(runtime.FS);
      }),
    };
    runtime = await createTerra({
      noInitialRun: true, tv, printErr: host.log, print: host.log,
      preRun: module => {
        if (host.seed !== undefined) module.ENV.TV_REPLAY_SEED = String(host.seed >>> 0);
      },
      onAbort: host.fail, onExit(code) { exitCode = code; host.exit(code); },
    });
    runtime.ENV.HOME = HOME;
    const fs = runtime.FS;
    fs.mkdirTree(DATA);
    fs.mkdirTree('/art');
    for (const [name, bytes] of Object.entries(files)) {
      if (name === 'init.txt') fs.writeFile(DATA + name, bytes);
      else if (/^art\/[\w .-]+$/.test(name) && !name.includes('..')) {
        fs.writeFile('/' + name, bytes);
      } else {
        throw new Error('Invalid simulation data file ' + name);
      }
    }
    for (const name of persistentNames) {
      if (restored[name]) fs.writeFile(DATA + name, restored[name]);
    }
    // ccall tracks the Asyncify continuation across all blocking reads. The
    // original end_game() calls exit even on normal save and quit.
    try {
      const simulation = runtime.ccall('main', 'number', ['number', 'number'], [0, 0], {async: true});
      await Promise.race([simulation, failed]);
    } catch (reason) {
      if (reason?.name !== 'ExitStatus' || exitCode !== 0 || reason.status !== 0) throw reason;
    }
  }

  root.TerraSession = {start, persistentNames, DATA};
})(globalThis);
