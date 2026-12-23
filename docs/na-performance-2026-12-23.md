# Startup and UI performance, 23 December 2026

Compared with local Git revision `4d3a902`. Changes are in the split runtime and loader template. Both launchers and the manifest were regenerated. A local launcher still points to the published remote distribution by default. Keep the matching chunks and launcher together for integration testing.

## Windows client measurements

Single paired runs of isolated Luau sections on Potassium 2.7.4. The client was running at about 239 FPS before testing. Timings include scheduler waits. The UI tests selected the low-impact branch on desktop. They do not predict low-end device FPS or full script startup.

| Workload | Baseline | Edited | Check |
| --- | ---: | ---: | --- |
| Stable sort of 1,016 synthetic rows | 2,914.52 ms | 0.76 ms | 700 waits fell to 0, ties kept their order |
| Build 1,016 synthetic names with two aliases each plus two integration fixtures | 3,032.41 ms | 27.70 ms | 728 waits fell to 7, fixed category for this benchmark |
| Filter those rows for label10 | 66.42 ms | 0.57 ms | Same 27 hits |
| Search 400 detached GUI rows and check section visibility | 87.61 ms | 1.07 ms | Same 32 visible rows, original visibility restored on clear |
| 32 simulated 100 ms fetches | 3,404.99 ms | 1,224.56 ms | Serial fallback compared with lookahead, 32 calls each, at most 3 in flight |

The sort is part of the index build. Do not add these times together. Fetch tests used scheduler delays and small placeholder responses. Real network latency, bandwidth, validation and compilation can change the outcome.

## Maintenance

- Command indexing samples elapsed time and targets 1.5 ms slices for low-impact UI or 2.5 ms otherwise. It reuses normalized aliases and alternates buffers during stable sorting.
- Settings search handles headers in a reverse pass. A newer query or tab switch stops older work. Closed color pickers disconnect the RGB update. Dashboard snapshots wait until a dashboard field is visible.
- The loader requests up to two upcoming changed chunks alongside the current chunk. Validation, execution and cache writes stay in order. Unsupported scheduling falls back to serial reads. Slow or blocked HTTP providers can still delay a request once it has started.
- Change the loader in `tools/build_split_na.py`. Run `python tools/build_split_na.py --refresh-metadata` after runtime edits.

## Reproduce the offline checks

Run in PowerShell from the repository root with the sibling Luau installation.

```powershell
$l = '..\..\luau-windows'
python tools/check_na_performance.py --luau "$l\luau.exe" --baseline 4d3a902
python tools/check_startup_loading.py --luau "$l\luau.exe"
python tools/check_source_labels.py --luau "$l\luau.exe"
python tools/check_ui_prompt_changes.py --compiler "$l\luau-compile.exe"
python tools/build_split_na.py --check-metadata
```

The catalog fixture uses 1,011 distinct names from 1,016 records in commands.json plus two integration entries. It compares category, order, display text, aliases, filter results, scores and top suggestions for selected queries. The offline wait counter does not sleep. Other fixtures cover scheduling, cache hits, corruption, retries, cancellation, row recycling, dashboard visibility, settings sections and interrupted search. The checks do not run command bodies, load third-party plugins or contact remote services.

## Follow-up on seven diagnostic screenshots

The three revisions checked were 1533b1d, 7736bc2 and 4d3a902. The reported lines in parts 006, 016 and 023 point to function definitions or task scheduling. They do not identify a unique failing statement. When the original message has no location, opt-in diagnostics can now use a matching line from the callback's own split file in the local traceback. The traceback itself is not sent. The existing consent and redaction logic is unchanged.

| Reports | Reproduction and limits |
| --- | --- |
| Real, part 023 | On Potassium a TextLabel rejected 340,793 characters, exactly the length of the line numbers 1 through 58,650. Rendering a 38-row viewport plus two buffer rows used 110 characters and the 117,299-byte test input remained intact. The offline test also checked the complete document after replacing a selection. |
| Delta, part 025 twice | With a boolean substituted for the global time function the old clock call failed. The os.clock loop ran four test iterations with that binding on Potassium. No physical Delta test. |
| Arceus X, part 001 | A missing source returns an explicit error before reaching the host. Tested with a stub. The caller that produced the missing input is unknown. |
| Solara, part 006 | Guards for nil failure messages and thrown request or compilation errors passed simulated queue tests. The original cause remains unconfirmed. |
| Delta and Madium, part 016 | External Hydroxide callback. Neither integration error was reproduced or fixed. |

The full NAUI.lua layout was built on the Windows client using the loader's instance-budget prelude. Each mounted test created 2,198 descendants and briefly showed Commands. The test UI was removed. Across three alternating detached runs per configuration, median desktop construction went from 155.51 ms to 120.68 ms, and the mobile budget on the same PC went from 268.06 ms to 128.93 ms. The slowest measured construction frame in the new desktop runs was 9.00 ms versus 7.01 ms before. The mounted command window had a worst frame of 34.93 ms on the updated desktop run. The tests exclude compilation, plugins, command execution and full NA startup. A desktop budget toggle is not a mobile device benchmark.

## Full client continuation, 23 December (16:18–16:34)

The interrupted Work test left a render callback throwing UI permission errors after the runtime state had been cleared. In a 60-second sample of that session, 28,348 matching errors were emitted, averaging 236 FPS on this PC. The NA-side fallback directly called host UI getters outside a protected call; the fallback could also recurse. The revised resolver catches unsupported getters, deduplicates aliases, limits failed probes to once per second, uses the ordinary available UI fallback, and destroys the owned UI wrapper during unload. The regression harness includes 1,000 repeated denied callbacks, later recovery, and recursion checks.

After rejoining, we staged the exact 32 validated chunks on a loopback-only server with an instrumented loader and separate cache/settings profile (no personal plugins, autoexec commands, or gameplay commands). The figures below are localhost measurements, not public CDN timings. The normal user cache and preferences were not removed.

| Measurement | Cold | Warm |
| --- | ---: | ---: |
| Baseline FPS, 5 s | 442.6 | 436.1 |
| Full launcher elapsed | 2.268 s | 1.520 s |
| Chunk/manifest requests | 33 | 1 |
| Local chunk hits | 0/32 | 32/32 |
| Settings build elapsed | 1.704 s | 1.340 s |
| Initializer work idle, from startup profiler | 6.943 s | 6.382 s |
| Worst frame during loading | 83.3 ms | 90.1 ms |
| Worst frame during subsequent settings/startup completion | 197.7 ms | 171.2 ms |
| Frames over 100 ms during subsequent settings/startup completion | 3 | 2 |
| Idle FPS (60 s) | 450.4 | 479.2 |
| Idle p95 / p99 | 5 / 6 ms | 4 / 5 ms |
| Worst idle frame | 82.4 ms | 52.1 ms |
| Idle frames over 100 ms | 0 | 0 |
| Matching UI permission errors, all measured stages | 0 | 0 |
| Unload cleanup errors | 0 | 0 |

The real Commands open path loaded 1,018 entries in 124 ms (includes polling interval), filtered help to four matches in 2.84 ms, and reset to all 1,018 rows. The Settings window rendered and reported ready. Both unloads returned success; a subsequent five-second observation had zero matching errors. The isolated cache and profile were removed and the loopback server stopped.

Remaining: initialization still contains short hitches, including a warm 171 ms frame while the Waypoints-menu startup task was running; the correlation is not proof that the menu caused the hitch. Overall engine memory increased during idle while executor Lua heap declined, so a long-term leak is not established or ruled out. No physical low-end/Android or multi-hour gameplay run was performed. Raw measurements: `na-performance-client-2026-12-23.json`. All 38 Luau files compiled, all 12 startup groups and two source-label groups passed, the extended performance harness passed, and split metadata matched all chunks.

## Unchanged main versus optimized build

Compared the current published main (4d3a902, identical launcher and manifest blobs on the deployed gh-pages branch) using the same loopback server instrumentation and fresh isolated settings/cache. Both main runs and both optimized runs completed and unloaded successfully. Each idle segment was 60 seconds. Both builds still have short initialization hitches. The game session and background conditions differed over time: baseline FPS before loading was 384/423 on main versus 443/436 on the optimized runs. These are paired-to-their-own-baseline snapshots, not controlled causal FPS guarantees.

| Test | Published main | Optimized | Change |
| --- | ---: | ---: | ---: |
| Cold loader | 4.502 s | 2.268 s | 49.6% shorter |
| Warm loader | 1.902 s | 1.520 s | 20.1% shorter |
| Cold loader + initialization through idle readiness | 13.877 s | 7.371 s | 46.9% shorter |
| Warm loader + initialization through idle readiness | 10.515 s | 6.721 s | 36.1% shorter |
| Cold max frame during loader | 196.5 ms | 83.3 ms | 57.6% shorter |
| Commands search help (4 matches) | 66.13 ms | 2.84 ms | 23.3x faster |
| Commands catalog after reset | 1,018 | 1,018 | Same |
| Cold idle FPS vs own baseline | 340/384 | 450/443 | main -11.4%; optimized +1.8% |
| Warm idle FPS vs own baseline | 371/423 | 479/436 | main -12.4%; optimized +9.9% |
| Idle frames >100 ms (both passes) | 0 | 0 | Same |
| Idle Lua heap change (cold/warm) | +30,789/+6,549 KiB | -858/-7,792 KiB | Observed decrease, not leak proof |

Source sizes are effectively unchanged: 7,042,438 versus 7,043,344 bytes across the 32 chunks. This is a runtime responsiveness improvement, not a smaller distribution. Whole-client memory changes were noisy and mixed, so reduced RAM cannot be established. Raw main capture: `na-main-comparison-2026-12-23.json`. Temporary caches/profiles and server were cleaned; production cache was untouched. No publish.

## Physical Android comparison (17:00 local)

Actual RedMagic phone, Arceus X 2.4.5 on the alt account, 60 FPS cap; Windows main remained connected but untouched. Both snapshots used the same restricted LAN test server approach, 32 original validated chunks, separate cache and isolated default profile. No gameplay commands were executed. Each idle interval lasted 60 seconds.

| Test | Published main | Optimized |
| --- | ---: | ---: |
| Cold loader | 10.12 s | 6.76 s |
| Warm loader | 3.41 s | 2.22 s |
| Cold loader + initialization through idle readiness | 21.62 s | 11.23 s |
| Warm loader + initialization through idle readiness | 16.27 s | 7.45 s |
| Cold loader FPS | 58.5 | 57.8 |
| Cold idle FPS | 59.97 | 59.20 |
| Warm idle FPS | 60.00 | 60.00 |
| Cold idle worst frame | 63.8 ms | 791.1 ms |
| Warm idle worst frame | 37.2 ms | 40.2 ms |
| Commands entries/reset | 1,013 | 1,013 |
| Commands help search (4 matches) | 270.37 ms | 2.67 ms |
| Matching UI permission errors | 0 | 0 |
| Unload cleanup errors | 0 | 0 |

Optimized startup was 33% shorter cold and 35% shorter warm. Full initialization elapsed was 48% and 54% shorter respectively. The actual Commands open path loaded the same mobile catalog and scrolling reached the middle of the canvas; Settings was ready. The apparent negative absolute Y of the menu rectangles is consistent with the measured parent origin of -58 and top GUI inset of 58; the frames were within the parent. Physical touch gestures were not exercised manually. The optimized cold sample contained one 791 ms idle hitch that did not recur in the warm sample; main also had a 116 ms frame before NA loaded. The source of that once-off cold hitch is unconfirmed. Both warm idle samples stayed at 60 FPS without any >100 ms frames. Overall client memory remained variable, so these captures do not establish lower steady-state RAM or prove no leak. Raw results in `na-mobile-performance-2026-12-23.json`.
