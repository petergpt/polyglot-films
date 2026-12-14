# Polyglot study data

Twenty-five studios each made six films from the same briefs. A studio includes its language, tools and renderer. Rust led on blind quality (86.875/100). GLSL led after weighting cost and render time (84.9295). The 300 original gallery films form a separate collection.

Run `python3 analyze.py` here with Python 3.9 or later. It verifies CSV checksums and recomputes the results from the votes. Add `--json` for rankings, totals and sensitivity results. Only the standard library is needed.

## Tables

Join these UTF-8 CSVs on `film`, `studio` or `scene`. Times are seconds. Blanks mean unavailable unless specified.

| File | Contents |
| --- | --- |
| [scenes.csv](scenes.csv) | Six prompts, dimensions, duration and frame rate |
| [films.csv](films.csv) | 150 films, mean ratings, lowest and highest vote, technique and attributed production figures |
| [ballots.csv](ballots.csv) | 600 votes with judge code, board, seat, four ratings, score and original comment |
| [studios.csv](studios.csv) | Six-film totals, shared work, rendering credits and scores |
| [sampling.csv](sampling.csv) | Viewing windows for each of the 120 boards, indexed by judge and board |
| [requests.csv](requests.csv) | 5,127 authoring requests for the comparison with token counts and the attribution rule |
| [masters.csv](masters.csv) | SHA-256, byte size and poster frame for the 150 full-size study films |
| [gallery-requests.csv](gallery-requests.csv) | 2,481 requests attributed to individual gallery films |
| [credits.csv](credits.csv) | Coding model, reasoning setting, scene code and pixel renderer per comparison film |
| [source-lines.csv](source-lines.csv) | Counts by studio, film and file type. Blank film means shared code. Reassigned lines are already included |
| [files.csv](files.csv) | All 408 counted files with production and release SHA-256 checksums |
| [sql-text.csv](sql-text.csv) | Quoted text and remaining source in SQL |
| [shader-text.csv](shader-text.csv) | Shader text embedded in Three.js programs |
| [frontier.csv](frontier.csv) | Nine studios on the cost–quality frontier |
| [leave-one-out.csv](leave-one-out.csv) | Quality and rank for each studio after omitting each brief |
| [gallery.csv](gallery.csv) | 300 original films and their coding credits, keyed by `number`. Titles can recur in the benchmark |

## Who wrote the code?

Codex used **Persistent** reasoning for every coding assignment. **GPT-6.3 Astra wrote all 25 pelican programs.** The other five briefs were split by production batch. Helio Alpha wrote 100 entries for the first 20 approaches. GPT-6.3 Astra wrote 25 for the five added approaches (Three.js, Blender, Rust, PyTorch and SQL). Helio Alpha also wrote the 300 earlier gallery programs.

`coding_model` and `reasoning_effort` come from the original authoring records. They identify who wrote each scene program, including its custom helpers. The renderer is listed separately. The judges used separate sessions and we priced all authoring at the same GPT-6.3 Astra rates. As the coding model changed between batches, these results cannot isolate the effect of language alone.

## Blind comparison

Five briefs used HD and Pelican Express used UHD. Each film lasts six seconds at 24 fps. For each brief four fresh GPT-6.3 Astra judges saw five anonymous boards of five films, without production figures. Each film occupied four different seats (TL, TC, TR, BL, BR) with 16 distinct neighbours. Judges sampled the full shot, checked key motion at 12–24 samples per second and inspected the ending. One model family judged all films at 672 × 378 pixels each. Treat small differences cautiously.

In [sampling.csv](sampling.csv), windows are arrays of start second, end second, sampling frequency and requested image width. The screen hash identifies the temporary anonymous panel used in judging. [The original protocol](protocol.md) explains the arrangement. The panels can be reconstructed from [ballots.csv](ballots.csv) and the full-size masters by grouping on judge and board.

Weights and seating were fixed before voting. Ratings run from 0 to 10 in half steps. Average four votes per film, then average six films per studio.

```text
vote      = 3.5 × motion + 3 × image + 2 × brief + 1.5 × finish
all_round = quality − 4 × log2(estimated_usd / 14.7646782)
                    − 2 × log2(render_seconds / 477.395)
```

The denominators are six-film medians for the original 20 studios (`baseline = 1`). Each doubling of cost loses four points and each doubling of render time loses two. Halving earns the same points.

The frontier keeps a studio unless another costs no more and scores at least as well, with one strict improvement. Comparisons use unrounded quality and total cost. Studio scores are published to seven decimal places and per-film frontier costs to nine.

Omitting one brief and reranking by quality gives Rust four wins. PyTorch wins when the butterfly or pelican is omitted. Tied studios share a rank and the next rank is skipped.

## Production figures

The original 20 studios shared authoring work across the five HD briefs. Film rows include work linked directly or by timing. The `shared_*` columns give the remaining work, already included in studio totals. Use studio totals for cost comparisons.

Estimated USD covers AI authoring, testing and revisions, including the first PyTorch wave. It excludes judging, editing, hardware and energy. The study priced fresh input, cache reads, cache writes and output at $8, $0.40, $10 and $40 per million tokens respectively. Above 272,000 input tokens per request the rates were $16, $0.80, $20 and $60. Tokens include input and output, with reasoning counted once in output.

The request tables contain only counts and attribution fields. The request index restarts for each studio and film. A blank film is shared authoring work. `ordinary`, `read` and `write` sum to input. `reasoning` is a subset of `output`. None of these requests reached the extended price tier. `single_film` denotes a dedicated artist. The remaining basis labels describe links to a source edit, a numbered proof or the surrounding requests. Studio setup, closeout and requests spanning several films remain shared. Total AI authoring across the 25 approaches was $428.370716. This is a study estimate, independent of any subscription or actual bill.

Artist time includes testing and waiting. Render time covers the accepted pass through encoding, excluding queueing. Jobs overlapped, so summing durations cannot recover elapsed project time.

Physical lines include blanks, comments and project helpers. They exclude the comparison runner, library implementations and editor. File type describes the containing source. The final file audit moved 886 Go lines and 66 Perl and C lines from shared work to The Rose Court. The index and results use that same attribution. Each of the 408 files retains its physical line count. We adapted 28 build or render scripts and one Python helper for distribution. Both digests are in [files.csv](files.csv). Text counts exclude whitespace. Only the SQL pelican has quoted text classified into SVG markup or transforms, paths and other strings. These counts describe source text.

Gallery estimates cover original HD production and exclude shared work, later repairs and UHD work. Each title and master digest matched one production summary. Lines refer to delivered source. Eight `source_at_render` entries are false and one is blank, leaving nine source matches at render time unconfirmed. A later [two-frame replay](../gallery/replays.csv) for each of the nine matched both archived RGB frame samples. This checks the delivered programs at those frames only.
