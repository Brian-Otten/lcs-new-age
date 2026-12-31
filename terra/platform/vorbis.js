// Optional codec for browsers without native Ogg playback. Convert the
// selected recording to a temporary PCM buffer off the rendering thread.
// No sound or music is composed here.
'use strict';
importScripts('vendor/ogg-vorbis-decoder.min.js');

function wave({channelData, samplesDecoded, sampleRate}) {
  const count = channelData.length;
  if (!count || !samplesDecoded || !sampleRate) throw Error('Empty recording');
  const bytes = samplesDecoded * count * 2;
  const result = new ArrayBuffer(44 + bytes);
  const header = new DataView(result);
  const word = (offset, value) => header.setUint16(offset, value, true);
  const dword = (offset, value) => header.setUint32(offset, value, true);
  function tag(offset, value) {
    for (let i=0; i<value.length; ++i) header.setUint8(offset+i, value.charCodeAt(i));
  }
  tag(0,'RIFF'); dword(4,36+bytes); tag(8,'WAVEfmt ');
  dword(16,16); word(20,1); word(22,count);
  dword(24,sampleRate); dword(28,sampleRate*count*2);
  word(32,count*2); word(34,16); tag(36,'data'); dword(40,bytes);
  let position = 44;
  for (let frame=0; frame<samplesDecoded; ++frame) {
    for (const channel of channelData) {
      const sample = Math.max(-1, Math.min(1, channel[frame]));
      header.setInt16(position, Math.round(sample * (sample < 0 ? 32768 : 32767)), true);
      position += 2;
    }
  }
  return result;
}

self.onmessage = async ({data}) => {
  const decoder = new self['ogg-vorbis-decoder'].OggVorbisDecoder();
  try {
    await decoder.ready;
    const response = await fetch(data);
    if (!response.ok) throw Error('Recording unavailable');
    const decoded = await decoder.decodeFile(new Uint8Array(await response.arrayBuffer()));
    const bytes = wave(decoded);
    self.postMessage({bytes}, [bytes]);
  } catch (reason) {
    self.postMessage({error:reason.message});
  } finally {
    decoder.free();
    self.close();
  }
};
