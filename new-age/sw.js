'use strict';

const RESOURCES = {"AUTHORS.md":"ce50f6f2","LICENSE":"4e46f4a1","assets/AssetManifest.bin":"a747e7cf","assets/AssetManifest.bin.json":"44779680","assets/FontManifest.json":"5305c345","assets/NOTICES":"fa678f88","assets/assets/art/3x3caps.txt":"9f395331","assets/assets/art/3x5caps.txt":"c8f44a4c","assets/assets/art/4x5caps.txt":"93eae26","assets/assets/art/5x5caps.txt":"4092cf5f","assets/assets/art/abort.cmv":"b7b8c252","assets/assets/art/anchor.cmv":"301c0100","assets/assets/art/glamshow.cmv":"1a2bf64e","assets/assets/art/lacops.cmv":"bd8dfb8d","assets/assets/art/largecap.cpc":"727ec471","assets/assets/art/newscast.cmv":"36765ce0","assets/assets/art/newspic.cpc":"8f159f38","assets/assets/art/newstops.cpc":"a04bc5e4","assets/assets/changelog.md":"725e7be3","assets/assets/flags/Anarchist.svg":"a1e3101","assets/assets/flags/AnarchistA.svg":"84279133","assets/assets/flags/AnarchistFeminism.svg":"4128c1c4","assets/assets/flags/AntifaBlack.svg":"42ca21ee","assets/assets/flags/AntifaRed.svg":"85e6d023","assets/assets/flags/Bisexual.svg":"40e97c5e","assets/assets/flags/BlackAmericanHeritage.svg":"6a4207e3","assets/assets/flags/BlackLivesMatter.svg":"a10a1b10","assets/assets/flags/EcologyTheta.svg":"99687b47","assets/assets/flags/Environmentalist.svg":"7218f5fa","assets/assets/flags/Feminist.svg":"de4d57","assets/assets/flags/GayMen.svg":"838654c2","assets/assets/flags/GreenAndBlack.svg":"469b7ccb","assets/assets/flags/IntersexInclusiveProgress.svg":"e1d16683","assets/assets/flags/Lesbian.svg":"c059f758","assets/assets/flags/PanAfrican.svg":"e71a4abf","assets/assets/flags/Pansexual.svg":"636e0240","assets/assets/flags/Progress.svg":"cfa8319f","assets/assets/flags/PunkAnarchist.svg":"e12e6e32","assets/assets/flags/Rainbow.svg":"8c09775a","assets/assets/flags/RedAndBlack.svg":"7bbe765c","assets/assets/flags/SaboTabby.svg":"bfe5c2a0","assets/assets/flags/SaboTabbyAntiGadsden.svg":"5608a95b","assets/assets/flags/Socialist.svg":"8fa1eae0","assets/assets/flags/TransLabrysLesbian.svg":"ea1d017c","assets/assets/flags/Transgender.svg":"9ee1cd07","assets/assets/flags/UnitedStates.svg":"16fbea87","assets/assets/maps/mapCSV_Bank_Specials.csv":"3cdfa0e1","assets/assets/maps/mapCSV_Bank_Tiles.csv":"12446ceb","assets/assets/maps/mapCSV_BarAndGrill_Specials.csv":"527fdf77","assets/assets/maps/mapCSV_BarAndGrill_Tiles.csv":"2e600886","assets/assets/maps/mapCSV_BombShelter_Specials.csv":"af715cab","assets/assets/maps/mapCSV_BombShelter_Tiles.csv":"96e00101","assets/assets/maps/mapCSV_Bunker_Specials.csv":"621937b8","assets/assets/maps/mapCSV_Bunker_Tiles.csv":"67a8c8f2","assets/assets/maps/mapCSV_Church_Specials.csv":"980ac69f","assets/assets/maps/mapCSV_Church_Tiles.csv":"26463a92","assets/assets/maps/mapCSV_Courthouse_Specials.csv":"da71af9a","assets/assets/maps/mapCSV_Courthouse_Tiles.csv":"a62a4361","assets/assets/maps/mapCSV_NuclearPlant_Specials.csv":"fd439bac","assets/assets/maps/mapCSV_NuclearPlant_Tiles.csv":"96f94f5c","assets/assets/maps/mapCSV_WhiteHouse2_Specials.csv":"3a34f8c","assets/assets/maps/mapCSV_WhiteHouse2_Tiles.csv":"e618b65","assets/assets/maps/mapCSV_WhiteHouse3_Specials.csv":"6b5ae0","assets/assets/maps/mapCSV_WhiteHouse3_Tiles.csv":"19cc525c","assets/assets/maps/mapCSV_WhiteHouse_Specials.csv":"fb4343fa","assets/assets/maps/mapCSV_WhiteHouse_Tiles.csv":"331e5d29","assets/assets/maps/sitemaps.txt":"9daf167a","assets/assets/xml/ammo.xml":"42ce486e","assets/assets/xml/armor_upgrades.xml":"1bbc9e63","assets/assets/xml/armsdealer.xml":"6dae066d","assets/assets/xml/backgrounds.xml":"a930db14","assets/assets/xml/clothing.xml":"93026101","assets/assets/xml/courses.xml":"98de38ed","assets/assets/xml/creatures.xml":"5ebf901c","assets/assets/xml/crimes.xml":"d13657df","assets/assets/xml/deptstore.xml":"5e5d7092","assets/assets/xml/disguises.xml":"ce618f7e","assets/assets/xml/economy.xml":"77e56b5f","assets/assets/xml/encounters.xml":"6e6c6bce","assets/assets/xml/flags.xml":"f91e646f","assets/assets/xml/fundraising.xml":"6a84c42b","assets/assets/xml/gameplay.xml":"6638306","assets/assets/xml/juice_ranks.xml":"f7e5fe9c","assets/assets/xml/loot.xml":"88221a","assets/assets/xml/news_weights.xml":"d9e59428","assets/assets/xml/origins.xml":"666e795c","assets/assets/xml/oubliette.xml":"4335a834","assets/assets/xml/patient_visits.xml":"c164c54e","assets/assets/xml/pawnshop.xml":"38d54d12","assets/assets/xml/pursuits.xml":"89fde786","assets/assets/xml/residents.xml":"232709f","assets/assets/xml/scenarios.xml":"5a0ae402","assets/assets/xml/security_posts.xml":"1415171c","assets/assets/xml/siege_units.xml":"2768faed","assets/assets/xml/site_loot.xml":"bc75ed10","assets/assets/xml/site_news.xml":"fcf2bae7","assets/assets/xml/site_rewards.xml":"31386660","assets/assets/xml/sites.xml":"ed6c527b","assets/assets/xml/variants.xml":"63bf3f16","assets/assets/xml/vehicles.xml":"5219b73f","assets/assets/xml/weapons.xml":"f413eec6","assets/assets/xml/world.xml":"5223f50e","assets/assets/xml/world_conditions.xml":"7a2728d9","assets/fonts/MaterialIcons-Regular.otf":"8215fdd5","assets/fonts/SourceCodePro-Regular.ttf":"8cc9df78","assets/mods/README.md":"509d5e6f","assets/mods/RULES.md":"4cdee54f","assets/mods/bike_shop.xml":"e0c247d7","assets/mods/neighborhood.xml":"40f06059","assets/mods/rose_city.xml":"224313b8","assets/mods/street_music.xml":"5612da28","assets/packages/cupertino_icons/assets/CupertinoIcons.ttf":"ce236572","assets/shaders/ink_sparkle.frag":"701daf9e","assets/shaders/stretch_effect.frag":"d93caea2","canvaskit/canvaskit.js":"97688331","canvaskit/canvaskit.wasm":"1ac9ed8c","canvaskit/chromium/canvaskit.js":"1c4c93ac","canvaskit/chromium/canvaskit.wasm":"fcfcec36","canvaskit/webparagraph/canvaskit.js":"4235aa63","canvaskit/webparagraph/canvaskit.wasm":"de07362e","favicon.png":"26f057e8","flutter.js":"fc366066","flutter_bootstrap.js":"6b5bdf27","icons/lcs-128-basic.png":"7942bc04","icons/lcs-128-maskable.png":"287089f9","icons/lcs-256-basic.png":"22144118","icons/lcs-256-maskable.png":"bd150746","icons/lcs-512-basic.png":"9ec42a31","icons/lcs-512-maskable.png":"60377688","icons/lcs-64-basic.png":"9e74f611","icons/lcs-64-maskable.png":"a538110d","index.html":"dc1d1946","main.dart.js":"fd8c9e69","manifest.json":"b0ad4cbc","version.json":"8b751d5f"};
const VERSION = '682c25e6';

const CACHE_PREFIX = 'lcs-new-age-' + encodeURIComponent(self.registration.scope) + ':';
const CACHE_NAME = CACHE_PREFIX + VERSION;
const MANIFEST_KEY = '__lcs-manifest__';
const GAMEPLAY_INI = resourceUrl('gameplay.ini');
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
    // The first page may read the file before this worker controls it.
    // Keep an offline copy without making the file a required asset.
    await gameplayIni(cache);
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

// A manual edit does not produce a new build or a new cache version.
async function gameplayIni(cache) {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 3000);
  try {
    const response = await fetch(GAMEPLAY_INI, {
      cache: 'no-store',
      signal: controller.signal,
    });
    if (response.status === 200) {
      await cachePut(cache, GAMEPLAY_INI, response.clone());
    } else if ([204, 404, 410].includes(response.status)) {
      // Deleting the file should also restore defaults when disconnected.
      await cache.delete(GAMEPLAY_INI);
      return new Response(null, { status: 204 });
    }
    return response;
  } catch (e) {
    return await cache.match(GAMEPLAY_INI) || new Response(null, { status: 204 });
  } finally {
    clearTimeout(timer);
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
  if (request.url === GAMEPLAY_INI) {
    return gameplayIni(cache);
  }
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
