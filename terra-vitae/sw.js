'use strict';

const RESOURCES = {"assets/AssetManifest.bin":"eb66f00d","assets/AssetManifest.bin.json":"d76ff46e","assets/FontManifest.json":"6f47613","assets/NOTICES":"fa678f88","assets/assets/art/3x3caps.txt":"9f395331","assets/assets/art/3x5caps.txt":"c8f44a4c","assets/assets/art/4x5caps.txt":"93eae26","assets/assets/art/5x5caps.txt":"4092cf5f","assets/assets/art/abort.cmv":"b7b8c252","assets/assets/art/anchor.cmv":"301c0100","assets/assets/art/glamshow.cmv":"1a2bf64e","assets/assets/art/lacops.cmv":"bd8dfb8d","assets/assets/art/largecap.cpc":"727ec471","assets/assets/art/newscast.cmv":"36765ce0","assets/assets/art/newspic.cpc":"8f159f38","assets/assets/art/newstops.cpc":"a04bc5e4","assets/assets/changelog.md":"eabd08b4","assets/assets/flags/Anarchist.svg":"a1e3101","assets/assets/flags/AnarchistA.svg":"84279133","assets/assets/flags/AnarchistFeminism.svg":"4128c1c4","assets/assets/flags/AntifaBlack.svg":"42ca21ee","assets/assets/flags/AntifaRed.svg":"85e6d023","assets/assets/flags/Bisexual.svg":"40e97c5e","assets/assets/flags/BlackAmericanHeritage.svg":"6a4207e3","assets/assets/flags/BlackLivesMatter.svg":"a10a1b10","assets/assets/flags/EcologyTheta.svg":"99687b47","assets/assets/flags/Environmentalist.svg":"7218f5fa","assets/assets/flags/Feminist.svg":"de4d57","assets/assets/flags/GayMen.svg":"838654c2","assets/assets/flags/GreenAndBlack.svg":"469b7ccb","assets/assets/flags/IntersexInclusiveProgress.svg":"e1d16683","assets/assets/flags/Lesbian.svg":"c059f758","assets/assets/flags/PanAfrican.svg":"e71a4abf","assets/assets/flags/Pansexual.svg":"636e0240","assets/assets/flags/Progress.svg":"cfa8319f","assets/assets/flags/PunkAnarchist.svg":"e12e6e32","assets/assets/flags/Rainbow.svg":"8c09775a","assets/assets/flags/RedAndBlack.svg":"7bbe765c","assets/assets/flags/SaboTabby.svg":"bfe5c2a0","assets/assets/flags/SaboTabbyAntiGadsden.svg":"5608a95b","assets/assets/flags/Socialist.svg":"8fa1eae0","assets/assets/flags/TransLabrysLesbian.svg":"ea1d017c","assets/assets/flags/Transgender.svg":"9ee1cd07","assets/assets/flags/UnitedStates.svg":"16fbea87","assets/assets/maps/mapCSV_Bank_Specials.csv":"3cdfa0e1","assets/assets/maps/mapCSV_Bank_Tiles.csv":"12446ceb","assets/assets/maps/mapCSV_BarAndGrill_Specials.csv":"527fdf77","assets/assets/maps/mapCSV_BarAndGrill_Tiles.csv":"2e600886","assets/assets/maps/mapCSV_BombShelter_Specials.csv":"af715cab","assets/assets/maps/mapCSV_BombShelter_Tiles.csv":"96e00101","assets/assets/maps/mapCSV_Bunker_Specials.csv":"621937b8","assets/assets/maps/mapCSV_Bunker_Tiles.csv":"67a8c8f2","assets/assets/maps/mapCSV_Church_Specials.csv":"980ac69f","assets/assets/maps/mapCSV_Church_Tiles.csv":"26463a92","assets/assets/maps/mapCSV_Courthouse_Specials.csv":"da71af9a","assets/assets/maps/mapCSV_Courthouse_Tiles.csv":"a62a4361","assets/assets/maps/mapCSV_NuclearPlant_Specials.csv":"fd439bac","assets/assets/maps/mapCSV_NuclearPlant_Tiles.csv":"96f94f5c","assets/assets/maps/mapCSV_WhiteHouse2_Specials.csv":"ce67dfeb","assets/assets/maps/mapCSV_WhiteHouse2_Tiles.csv":"53fd6182","assets/assets/maps/mapCSV_WhiteHouse3_Specials.csv":"6b5ae0","assets/assets/maps/mapCSV_WhiteHouse3_Tiles.csv":"19cc525c","assets/assets/maps/mapCSV_WhiteHouse_Specials.csv":"fb4343fa","assets/assets/maps/mapCSV_WhiteHouse_Tiles.csv":"331e5d29","assets/assets/maps/sitemaps.txt":"9daf167a","assets/assets/mods/empty.xml":"ca540d88","assets/assets/xml/ammo.xml":"42ce486e","assets/assets/xml/armor_upgrades.xml":"1bbc9e63","assets/assets/xml/armsdealer.xml":"6dae066d","assets/assets/xml/clothing.xml":"93026101","assets/assets/xml/creatures.xml":"4436784d","assets/assets/xml/deptstore.xml":"5e5d7092","assets/assets/xml/flags.xml":"f91e646f","assets/assets/xml/loot.xml":"88221a","assets/assets/xml/oubliette.xml":"4335a834","assets/assets/xml/pawnshop.xml":"38d54d12","assets/assets/xml/vehicles.xml":"5219b73f","assets/assets/xml/weapons.xml":"64bbcd76","assets/fonts/MaterialIcons-Regular.otf":"bdbd7ec8","assets/fonts/Roboto-Regular.ttf":"d5989cee","assets/fonts/SourceCodePro-Regular.ttf":"8cc9df78","assets/packages/cupertino_icons/assets/CupertinoIcons.ttf":"ce236572","assets/shaders/ink_sparkle.frag":"701daf9e","assets/shaders/stretch_effect.frag":"d93caea2","assets/terra/art/mapCSV_Bank_Specials.csv":"259f52df","assets/terra/art/mapCSV_Bank_Tiles.csv":"901098f8","assets/terra/art/mapCSV_BarAndGrill_Specials.csv":"194bfd64","assets/terra/art/mapCSV_BarAndGrill_Tiles.csv":"c633eabe","assets/terra/art/mapCSV_BombShelter_Specials.csv":"59ffc2d4","assets/terra/art/mapCSV_BombShelter_Tiles.csv":"45234745","assets/terra/art/mapCSV_Bunker_Specials.csv":"97481e15","assets/terra/art/mapCSV_Bunker_Tiles.csv":"be1d5ce2","assets/terra/art/mapCSV_Church_Specials.csv":"85c4ad7a","assets/terra/art/mapCSV_Church_Tiles.csv":"61c116b3","assets/terra/art/mapCSV_Courthouse_Specials.csv":"dacf8929","assets/terra/art/mapCSV_Courthouse_Tiles.csv":"95793b0","assets/terra/art/mapCSV_MafiaMansion_Specials.csv":"c4ddbbaa","assets/terra/art/mapCSV_MafiaMansion_Tiles.csv":"46ceb57e","assets/terra/art/mapCSV_Movies_Specials.csv":"cdc88001","assets/terra/art/mapCSV_Movies_Tiles.csv":"5e4abb3","assets/terra/art/mapCSV_NuclearPlant_Specials.csv":"43575ec8","assets/terra/art/mapCSV_NuclearPlant_Tiles.csv":"40b8fbce","assets/terra/art/mapCSV_Plaza_Specials.csv":"0","assets/terra/art/mapCSV_Plaza_Tiles.csv":"ce5e9cd7","assets/terra/art/mapCSV_Reservation_Specials.csv":"0","assets/terra/art/mapCSV_Reservation_Tiles.csv":"c550e8de","assets/terra/art/mapCSV_TerraVitaeHouse_Specials.csv":"65e6ae45","assets/terra/art/mapCSV_TerraVitaeHouse_Tiles.csv":"80af0c00","assets/terra/art/mapCSV_TerraVitaeOffice_Specials.csv":"272717b9","assets/terra/art/mapCSV_TerraVitaeOffice_Tiles.csv":"aedc199c","assets/terra/art/mapCSV_WhiteHouse2_Specials.csv":"1f7ad334","assets/terra/art/mapCSV_WhiteHouse2_Tiles.csv":"f99bf38","assets/terra/art/mapCSV_WhiteHouse3_Specials.csv":"27c4bf55","assets/terra/art/mapCSV_WhiteHouse3_Tiles.csv":"e7cc23db","assets/terra/art/mapCSV_WhiteHouse_Specials.csv":"6d4637e9","assets/terra/art/mapCSV_WhiteHouse_Tiles.csv":"b427372c","canvaskit/canvaskit.js":"97688331","canvaskit/canvaskit.wasm":"1ac9ed8c","canvaskit/chromium/canvaskit.js":"1c4c93ac","canvaskit/chromium/canvaskit.wasm":"fcfcec36","canvaskit/webparagraph/canvaskit.js":"4235aa63","canvaskit/webparagraph/canvaskit.wasm":"de07362e","favicon.png":"26f057e8","flutter.js":"fc366066","flutter_bootstrap.js":"b185d3ce","icons/lcs-128-basic.png":"7942bc04","icons/lcs-128-maskable.png":"287089f9","icons/lcs-256-basic.png":"22144118","icons/lcs-256-maskable.png":"bd150746","icons/lcs-512-basic.png":"9ec42a31","icons/lcs-512-maskable.png":"60377688","icons/lcs-64-basic.png":"9e74f611","icons/lcs-64-maskable.png":"a538110d","index.html":"9d6ab305","main.dart.js":"e4c142a1","manifest.json":"6504c1fe","saves.html":"b2ad8aae","terra/art/Lobbies.txt":"ef5069cd","terra/art/Revolutionary_Armies.txt":"5e17fed3","terra/art/abort.cmv":"b7b8c252","terra/art/anchor.cmv":"301c0100","terra/art/armors.xml":"2d9a9e0b","terra/art/armsdealer.xml":"a3b00aad","terra/art/clips.xml":"edb540bc","terra/art/creatures.xml":"a76c8639","terra/art/deptstore.xml":"5bdb34f8","terra/art/glamshow.cmv":"1a2bf64e","terra/art/lacops.cmv":"bd8dfb8d","terra/art/largecap.cpc":"727ec471","terra/art/licenses.txt":"71d42197","terra/art/loot.xml":"60519dbb","terra/art/mapCSV_Bank_Specials.csv":"259f52df","terra/art/mapCSV_Bank_Tiles.csv":"901098f8","terra/art/mapCSV_BarAndGrill_Specials.csv":"194bfd64","terra/art/mapCSV_BarAndGrill_Tiles.csv":"c633eabe","terra/art/mapCSV_BombShelter_Specials.csv":"59ffc2d4","terra/art/mapCSV_BombShelter_Tiles.csv":"45234745","terra/art/mapCSV_Bunker_Specials.csv":"97481e15","terra/art/mapCSV_Bunker_Tiles.csv":"be1d5ce2","terra/art/mapCSV_Church_Specials.csv":"85c4ad7a","terra/art/mapCSV_Church_Tiles.csv":"61c116b3","terra/art/mapCSV_Courthouse_Specials.csv":"dacf8929","terra/art/mapCSV_Courthouse_Tiles.csv":"95793b0","terra/art/mapCSV_MafiaMansion_Specials.csv":"c4ddbbaa","terra/art/mapCSV_MafiaMansion_Tiles.csv":"46ceb57e","terra/art/mapCSV_Movies_Specials.csv":"cdc88001","terra/art/mapCSV_Movies_Tiles.csv":"5e4abb3","terra/art/mapCSV_NuclearPlant_Specials.csv":"43575ec8","terra/art/mapCSV_NuclearPlant_Tiles.csv":"40b8fbce","terra/art/mapCSV_Plaza_Specials.csv":"0","terra/art/mapCSV_Plaza_Tiles.csv":"ce5e9cd7","terra/art/mapCSV_Reservation_Specials.csv":"0","terra/art/mapCSV_Reservation_Tiles.csv":"c550e8de","terra/art/mapCSV_TerraVitaeHouse_Specials.csv":"65e6ae45","terra/art/mapCSV_TerraVitaeHouse_Tiles.csv":"80af0c00","terra/art/mapCSV_TerraVitaeOffice_Specials.csv":"272717b9","terra/art/mapCSV_TerraVitaeOffice_Tiles.csv":"aedc199c","terra/art/mapCSV_WhiteHouse2_Specials.csv":"1f7ad334","terra/art/mapCSV_WhiteHouse2_Tiles.csv":"f99bf38","terra/art/mapCSV_WhiteHouse3_Specials.csv":"27c4bf55","terra/art/mapCSV_WhiteHouse3_Tiles.csv":"e7cc23db","terra/art/mapCSV_WhiteHouse_Specials.csv":"6d4637e9","terra/art/mapCSV_WhiteHouse_Tiles.csv":"b427372c","terra/art/masks.xml":"ce6fb628","terra/art/newscast.cmv":"36765ce0","terra/art/newspic.cpc":"8f159f38","terra/art/newstops.cpc":"a04bc5e4","terra/art/ogg/abort.ogg":"5d5779c0","terra/art/ogg/activate.ogg":"df79cac1","terra/art/ogg/alarmed.ogg":"34165aa0","terra/art/ogg/anchor.ogg":"2db35a60","terra/art/ogg/basemode.ogg":"4d306159","terra/art/ogg/carchase.ogg":"68ee1e8a","terra/art/ogg/cartheft.ogg":"665e1d84","terra/art/ogg/conquer.ogg":"a990bdb8","terra/art/ogg/dating.ogg":"aefa3598","terra/art/ogg/defeat.ogg":"1a96fc46","terra/art/ogg/defense.ogg":"1db18884","terra/art/ogg/disbanded.ogg":"4db1e490","terra/art/ogg/elections.ogg":"fdeb6af","terra/art/ogg/finances.ogg":"9627294d","terra/art/ogg/footchase.ogg":"a4a459f0","terra/art/ogg/glamshow.ogg":"45ca2e9f","terra/art/ogg/heavycombat.ogg":"87c2b44a","terra/art/ogg/interrogation.ogg":"92ee5f2d","terra/art/ogg/lacops.ogg":"8df6ceed","terra/art/ogg/liberalagenda.ogg":"5e985298","terra/art/ogg/newgame.ogg":"66b1f1e7","terra/art/ogg/newscast.ogg":"205f9272","terra/art/ogg/newspaper.ogg":"af3d1c66","terra/art/ogg/reaganified.ogg":"df98f221","terra/art/ogg/recruiting.ogg":"3f625a9f","terra/art/ogg/reviewmode.ogg":"ec2cee75","terra/art/ogg/shopping.ogg":"fb089b7d","terra/art/ogg/siege.ogg":"5657d9f","terra/art/ogg/sitemode.ogg":"674bba76","terra/art/ogg/sleepers.ogg":"643109e9","terra/art/ogg/stalinized.ogg":"2d10e753","terra/art/ogg/stopevil.ogg":"367171ba","terra/art/ogg/suspicious.ogg":"4a862082","terra/art/ogg/titlemode.ogg":"db388cb9","terra/art/ogg/trial.ogg":"79c0ed34","terra/art/ogg/victory.ogg":"e76891ca","terra/art/oubliette.xml":"b2d93550","terra/art/pawnshop.xml":"6774f281","terra/art/sitemaps.txt":"a560ea0c","terra/art/vehicles.xml":"48ae16bc","terra/art/weapons.xml":"fe2cca2d","terra/backups.js":"4ebe8b4a","terra/content.json":"8b621850","terra/host.js":"38359e16","terra/init.txt":"931e7883","terra/simulation.js":"50cc5850","terra/storage.js":"6ec66890","terra/vendor/Decoder-LICENSE.txt":"bc4a3eb7","terra/vendor/Parser-LICENSE.txt":"b2bf5383","terra/vendor/README.md":"658725ff","terra/vendor/Vorbis-LICENSE.txt":"4f9424ef","terra/vendor/ogg-vorbis-decoder.min.js":"5d7089a7","terra/vorbis.js":"48789a94","terra/worker.js":"7ea8738b","version.json":"8b751d5f"};
const VERSION = '9201132a';

// CacheStorage is shared by the origin. Do not evict other editions or
// sibling deployments, even if they run an older Flutter service worker.
const CACHE_PREFIX =
    'lcs-terra-vitae:' + encodeURIComponent(self.registration.scope) + ':';
const CACHE_NAME = CACHE_PREFIX + VERSION;
const MANIFEST_KEY = '__lcs-manifest__';

function resourceUrl(path) {
  return new URL(path, self.registration.scope).toString();
}

async function stripRedirect(response) {
  if (!response.redirected) {
    return response;
  }
  return new Response(await response.blob(), {
    status: response.status,
    statusText: response.statusText,
    headers: response.headers,
  });
}

async function previousCache() {
  const names = await caches.keys();
  const name =
      names.find((n) => n.startsWith(CACHE_PREFIX) && n !== CACHE_NAME);
  if (!name) {
    return { cache: null, manifest: {} };
  }
  const cache = await caches.open(name);
  const stored = await cache.match(resourceUrl(MANIFEST_KEY));
  if (!stored) {
    return { cache, manifest: {} };
  }
  try {
    return { cache, manifest: await stored.json() };
  } catch (e) {
    return { cache, manifest: {} };
  }
}

self.addEventListener('install', (event) => {
  if (RESOURCES === null) {
    return;
  }
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE_NAME);
    const previous = await previousCache();
    const failures = [];
    await Promise.all(Object.keys(RESOURCES).map(async (path) => {
      const url = resourceUrl(path);
      try {
        if (previous.cache && previous.manifest[path] === RESOURCES[path]) {
          const reused = await previous.cache.match(url);
          if (reused) {
            await cache.put(url, reused);
            return;
          }
        }
        const response = await fetch(url, { cache: 'reload' });
        if (!response.ok) {
          throw new Error('HTTP ' + response.status);
        }
        await cache.put(url, await stripRedirect(response));
      } catch (e) {
        failures.push(path + ' — ' + e.message);
      }
    }));
    if (failures.length > 0) {
      console.error(
        'LCS service worker: precache failed, offline play unavailable. ' +
        'Failed resources:', failures);
      throw new Error('Precache failed for ' + failures.length + ' resource(s)');
    }
    await cache.put(resourceUrl(MANIFEST_KEY), new Response(
        JSON.stringify(RESOURCES),
        { headers: { 'Content-Type': 'application/json' } }));
  })());
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    if (RESOURCES !== null) {
      const names = await caches.keys();
      await Promise.all(names.map(async (name) => {
        if (name.startsWith(CACHE_PREFIX) && name !== CACHE_NAME) {
          await caches.delete(name);
        }
      }));
    }
    await self.clients.claim();
  })());
});

self.addEventListener('message', (event) => {
  if (event.data === 'skipWaiting') {
    self.skipWaiting();
  }
});

async function cachePut(cache, key, response) {
  try {
    await cache.put(key, await stripRedirect(response));
  } catch (e) {
    console.warn('LCS service worker: failed to cache ' + key, e);
  }
}

function cacheKey(request) {
  const url = new URL(request.url);
  url.search = '';
  const path = url.toString().substring(self.registration.scope.length);
  if (Object.hasOwn(RESOURCES, path)) {
    return url.toString();
  }
  return request.url;
}

async function respond(request) {
  const cache = await caches.open(CACHE_NAME);
  if (request.mode === 'navigate') {
    const key = cacheKey(request) === resourceUrl('saves.html')
      ? resourceUrl('saves.html') : resourceUrl('index.html');
    try {
      const response = await fetch(request);
      if (response.status === 200) {
        await cachePut(cache, key, response.clone());
      }
      return response;
    } catch (e) {
      const cached = await cache.match(key);
      if (cached) {
        return cached;
      }
      throw e;
    }
  }
  const key = cacheKey(request);
  const cached = await cache.match(key);
  if (cached) {
    return cached;
  }
  const response = await fetch(request);
  if (response.status === 200) {
    await cachePut(cache, key, response.clone());
  }
  return response;
}

self.addEventListener('fetch', (event) => {
  if (RESOURCES === null) {
    return;
  }
  if (event.request.method !== 'GET') {
    return;
  }
  const url = new URL(event.request.url);
  if (url.origin !== self.location.origin) {
    return;
  }
  if (!url.href.startsWith(self.registration.scope)) {
    return;
  }
  event.respondWith(respond(event.request));
});
