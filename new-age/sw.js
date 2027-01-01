'use strict';

const RESOURCES = {"assets/AssetManifest.bin":"11d26bb8","assets/AssetManifest.bin.json":"65b08154","assets/FontManifest.json":"5305c345","assets/NOTICES":"a57a15bc","assets/assets/art/3x3caps.txt":"690dfcfa","assets/assets/art/3x5caps.txt":"e6a69277","assets/assets/art/4x5caps.txt":"d50965db","assets/assets/art/5x5caps.txt":"a6d75ba8","assets/assets/art/abort.cmv":"b7b8c252","assets/assets/art/anchor.cmv":"301c0100","assets/assets/art/glamshow.cmv":"1a2bf64e","assets/assets/art/lacops.cmv":"bd8dfb8d","assets/assets/art/largecap.cpc":"727ec471","assets/assets/art/newscast.cmv":"36765ce0","assets/assets/art/newspic.cpc":"8f159f38","assets/assets/art/newstops.cpc":"a04bc5e4","assets/assets/changelog.md":"1af58244","assets/assets/flags/Anarchist.svg":"4ddfc680","assets/assets/flags/AnarchistA.svg":"2dabba8f","assets/assets/flags/AnarchistFeminism.svg":"9571587d","assets/assets/flags/AntifaBlack.svg":"57f5de87","assets/assets/flags/AntifaRed.svg":"be72c76f","assets/assets/flags/Bisexual.svg":"b8bf0315","assets/assets/flags/BlackAmericanHeritage.svg":"6570aafc","assets/assets/flags/BlackLivesMatter.svg":"91d99b1e","assets/assets/flags/EcologyTheta.svg":"8c17170b","assets/assets/flags/Environmentalist.svg":"a86e161a","assets/assets/flags/Feminist.svg":"fc4c4517","assets/assets/flags/GayMen.svg":"552d81d0","assets/assets/flags/GreenAndBlack.svg":"57f99990","assets/assets/flags/IntersexInclusiveProgress.svg":"e8cb4e98","assets/assets/flags/Lesbian.svg":"652b26a2","assets/assets/flags/PanAfrican.svg":"e71a4abf","assets/assets/flags/Pansexual.svg":"f5eaf9f3","assets/assets/flags/Progress.svg":"243e645a","assets/assets/flags/PunkAnarchist.svg":"f37d1dab","assets/assets/flags/Rainbow.svg":"339f141e","assets/assets/flags/RedAndBlack.svg":"aa40868a","assets/assets/flags/SaboTabby.svg":"b565c184","assets/assets/flags/SaboTabbyAntiGadsden.svg":"404f5940","assets/assets/flags/Socialist.svg":"73887600","assets/assets/flags/TransLabrysLesbian.svg":"7cfb875d","assets/assets/flags/Transgender.svg":"dc053e1e","assets/assets/flags/UnitedStates.svg":"ae926632","assets/assets/maps/mapCSV_Bank_Specials.csv":"259f52df","assets/assets/maps/mapCSV_Bank_Tiles.csv":"901098f8","assets/assets/maps/mapCSV_BarAndGrill_Specials.csv":"194bfd64","assets/assets/maps/mapCSV_BarAndGrill_Tiles.csv":"c633eabe","assets/assets/maps/mapCSV_BombShelter_Specials.csv":"59ffc2d4","assets/assets/maps/mapCSV_BombShelter_Tiles.csv":"45234745","assets/assets/maps/mapCSV_Bunker_Specials.csv":"97481e15","assets/assets/maps/mapCSV_Bunker_Tiles.csv":"be1d5ce2","assets/assets/maps/mapCSV_Church_Specials.csv":"85c4ad7a","assets/assets/maps/mapCSV_Church_Tiles.csv":"61c116b3","assets/assets/maps/mapCSV_Courthouse_Specials.csv":"dacf8929","assets/assets/maps/mapCSV_Courthouse_Tiles.csv":"95793b0","assets/assets/maps/mapCSV_NuclearPlant_Specials.csv":"43575ec8","assets/assets/maps/mapCSV_NuclearPlant_Tiles.csv":"40b8fbce","assets/assets/maps/mapCSV_WhiteHouse2_Specials.csv":"3a34f8c","assets/assets/maps/mapCSV_WhiteHouse2_Tiles.csv":"e618b65","assets/assets/maps/mapCSV_WhiteHouse3_Specials.csv":"27c4bf55","assets/assets/maps/mapCSV_WhiteHouse3_Tiles.csv":"e7cc23db","assets/assets/maps/mapCSV_WhiteHouse_Specials.csv":"6d4637e9","assets/assets/maps/mapCSV_WhiteHouse_Tiles.csv":"b427372c","assets/assets/maps/sitemaps.txt":"1376bdfa","assets/assets/xml/ammo.xml":"584ef407","assets/assets/xml/armor_upgrades.xml":"63519ec8","assets/assets/xml/armsdealer.xml":"d74f9999","assets/assets/xml/clothing.xml":"d8fd6c0e","assets/assets/xml/creatures.xml":"3b862fd1","assets/assets/xml/deptstore.xml":"5b95be4c","assets/assets/xml/flags.xml":"71376e31","assets/assets/xml/loot.xml":"edead534","assets/assets/xml/oubliette.xml":"27b46487","assets/assets/xml/pawnshop.xml":"7721f0f","assets/assets/xml/vehicles.xml":"bc1daa44","assets/assets/xml/weapons.xml":"116cf114","assets/fonts/MaterialIcons-Regular.otf":"8215fdd5","assets/fonts/SourceCodePro-Regular.ttf":"8cc9df78","assets/packages/cupertino_icons/assets/CupertinoIcons.ttf":"ce236572","assets/shaders/ink_sparkle.frag":"701daf9e","assets/shaders/stretch_effect.frag":"d93caea2","canvaskit/canvaskit.js":"97688331","canvaskit/canvaskit.wasm":"1ac9ed8c","canvaskit/chromium/canvaskit.js":"1c4c93ac","canvaskit/chromium/canvaskit.wasm":"fcfcec36","canvaskit/webparagraph/canvaskit.js":"4235aa63","canvaskit/webparagraph/canvaskit.wasm":"de07362e","favicon.png":"26f057e8","flutter.js":"fc366066","flutter_bootstrap.js":"6ad769a3","icons/lcs-128-basic.png":"7942bc04","icons/lcs-128-maskable.png":"287089f9","icons/lcs-256-basic.png":"22144118","icons/lcs-256-maskable.png":"bd150746","icons/lcs-512-basic.png":"9ec42a31","icons/lcs-512-maskable.png":"60377688","icons/lcs-64-basic.png":"9e74f611","icons/lcs-64-maskable.png":"a538110d","index.html":"771e0d85","main.dart.js":"abd3c6f3","manifest.json":"c280e3be","version.json":"8b751d5f"};
const VERSION = '36179318';

const CACHE_PREFIX = 'lcs-new-age-' + encodeURIComponent(self.registration.scope) + ':';
const CACHE_NAME = CACHE_PREFIX + VERSION;
const MANIFEST_KEY = '__lcs-manifest__';
const LEGACY_CACHES = [];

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
        const outdated =
            (name.startsWith(CACHE_PREFIX) && name !== CACHE_NAME) ||
            LEGACY_CACHES.includes(name);
        if (outdated) {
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
    const key = resourceUrl('index.html');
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
