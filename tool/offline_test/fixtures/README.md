# Regression saves

These gzip files contain computer-generated snapshots from local automated tests with the founder alias `TestFounder`. They are never installed as player saves.

- `civil-war-original.dat.gz` was written by the WebAssembly build before the army lobby fix. `terra_armies.cjs` checks that the original bad pointers can be recovered from matching stock data, with no change to the random stream.
- `siege-saveTV3.0.dat.gz` and `siege-TVRecord.txt.gz` are the January 6, 2009 checkpoint and companion record from a National Mode test. The playthrough chose B on the founder questions and waited five times. A new city's siege date and opponents can change with the seed. `terra_routes.cjs --siege` replays this particular siege twice to cover both actions reliably.

The fixtures use the 32-bit WebAssembly save layout. Do not refresh them on normal builds.
