# Optional Vorbis playback

The [Ogg Vorbis decoder](https://github.com/eshaz/wasm-audio-decoders/tree/main/src/ogg-vorbis)
is the unchanged browser build from
[@wasm-audio-decoders/ogg-vorbis 0.1.20](https://www.npmjs.com/package/@wasm-audio-decoders/ogg-vorbis/v/0.1.20).
The npm tarball's integrity value is
```
sha512-zaQPasU5usRjUDXtXOHYED5tfkR4QMXd+EH3Nrz1+4+M5pCsdD+s9YxJqb0oqnTyRu/KUujOmu5Z/m/NT47vwg==
```

To replace the decoder, copy the package's dist/ogg-vorbis-decoder.min.js
here and rebuild the offline manifest. The independent worker in ../vorbis.js
is the only consumer. It decodes the supplied recordings into temporary
PCM audio when HTML media cannot play Ogg directly.

* The decoder and its common runtime use the MIT license. See Decoder-LICENSE.txt.
* The [libvorbis sources](https://github.com/xiph/vorbis) are available from Xiph.Org.
  See Vorbis-LICENSE.txt.
* [codec-parser 2.5.0](https://www.npmjs.com/package/codec-parser/v/2.5.0)
  is provided under the LGPL. See Parser-LICENSE.txt and the
  [parser source](https://github.com/eshaz/codec-parser).
