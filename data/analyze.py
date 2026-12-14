"""Verify the public CSVs and recompute Polyglot's comparison. Python 3.9+."""
import csv
import hashlib
import json
import sys
from collections import Counter, defaultdict
from decimal import Decimal as D
from math import log2
from pathlib import Path
from statistics import mean, median

ROOT = Path(__file__).resolve().parent
WEIGHTS = {'motion': D('3.5'), 'image': 3, 'brief': 2, 'finish': D('1.5')}
METRICS = ('estimated_usd', 'tokens', 'lines', 'artist_seconds', 'render_seconds')


def check(ok, message):
    if not ok:
        raise ValueError(message)


def table(name, size=None):
    with (ROOT / (name + '.csv')).open(encoding='utf-8', newline='') as f:
        rows = list(csv.DictReader(f))
    check(size is None or len(rows) == size, f'{name}: expected {size} rows')
    return rows


def index(name, key, size):
    rows = {r[key]: r for r in table(name, size)}
    check(len(rows) == size and '' not in rows, f'{name}: duplicate or empty {key}')
    return rows


def ballots(films):
    votes, screens, judges = defaultdict(list), defaultdict(set), defaultdict(set)
    notes = set()
    for row in table('ballots', 600):
        film, judge = row['film'], row['judge']
        board = judge, row['board']
        scores = {key: D(row[key]) for key in WEIGHTS}
        check(all(0 <= x <= 10 and x * 2 % 1 == 0 for x in scores.values()), film + ' scale')
        check(sum(scores[k] * w for k, w in WEIGHTS.items()) == D(row['score']), film + ' weight')
        check(row['note'].strip(), film + ' empty comment')
        notes.add(row['note'])
        judges[judge].add(films[film]['scene'])
        screens[board].add((film, row['seat']))
        votes[film].append(row)
    check(len(notes) == 600 and len(judges) == 24 and len(screens) == 120, 'Panel counts')
    check(all(len(v) == 1 for v in judges.values()), 'A judge saw multiple scenes')
    check(Counter(j for j,_ in screens) == {j:5 for j in judges}, 'Boards per judge')
    for cells in screens.values():
        check({seat for _, seat in cells} == {'TL','TC','TR','BL','BR'}, 'Screen positions')

    scores = {}
    for film, row in films.items():
        panel = votes[film]
        peers = {other for v in panel for other, _ in screens[v['judge'], v['board']]} - {film}
        check(len(panel) == len({v['judge'] for v in panel}) == len({v['seat'] for v in panel}) == 4
              and len(peers) == 16, film + ' allocation')
        for key in WEIGHTS:
            check(mean(D(v[key]) for v in panel) == D(row[key]), film + ' ' + key)
        marks = [D(v['score']) for v in panel]
        scores[film] = mean(marks)
        check((min(marks), scores[film], max(marks)) == tuple(D(row[k]) for k in ('low','quality','high')),
              film + ' quality')
    return scores


def source_checks(films, studios):
    credits = index('credits', 'film', 150)
    check(credits.keys() == films.keys() and all(c['pixels'] and c['scene_code'] for c in credits.values()),
          'Credits')
    for key, row in films.items():
        later = row['scene'] == '6' or studios[row['studio']]['baseline'] == '0'
        model = 'gpt-6.3-astra' if later else 'helio-alpha'
        check(credits[key]['coding_model'] == model and credits[key]['reasoning_effort'] == 'persistent',
              key + ' coding credit')
    counts = Counter()
    for row in table('source-lines'):
        s, film = row['studio'], row['film']
        check(s in studios and (not film or films[film]['studio'] == s), 'Source attribution')
        counts[s, film] += int(row['lines'])
    expected = {(r['studio'], f): int(r['lines']) for f, r in films.items()}
    expected.update({(s, ''): int(r['shared_lines']) for s, r in studios.items() if int(r['shared_lines'])})
    check(dict(counts) == expected, 'Source totals')
    for s, title in [('sql','sql-text'), ('three','shader-text')]:
        rows = index(title,'film',6)
        check(rows.keys() == {f for f, r in films.items() if r['studio'] == s}, title + ' coverage')
        for film, r in rows.items():
            if s == 'three':
                check(0 < int(r['shader_text']) <= int(r['characters']), film + ' shaders')
                continue
            check(r['lines'] == films[film]['lines'] and int(r['sql']) + int(r['quoted']) == int(r['characters']),
                  film + ' SQL split')
            for key, suffix in [('quoted',''), ('literals','_literals')]:
                parts = [r[k + suffix] for k in ('svg_markup','svg_path','other')]
                check(sum(map(int,parts)) == int(r[key]) if film == 'sql-06' else not any(parts), film + ' SVG')


def price_rows(name, expected, count):
    """Reprice the anonymous token counts at the study's two rate tiers."""
    sums, requests = defaultdict(Counter), Counter()
    for r in table(name, count):
        key = r['studio'], r['film']
        requests[key] += 1
        check(requests[key] == int(r['request']), str(key) + ' sequence')
        fresh, read, write, output, reasoning, total = (
            int(r[c]) for c in ('ordinary','read','write','output','reasoning','total'))
        check(min(fresh, read, write, output, reasoning) >= 0 and reasoning <= output, str(key))
        incoming = fresh + read + write
        check(total == incoming + output, str(key) + ' token total')
        extended = incoming > 272000
        cost = ((fresh*8 + read*D('.4') + write*10) * (2 if extended else 1)
                + output*(60 if extended else 40)) / 1000000
        check(cost == D(r['estimated_usd']), str(key) + ' price')
        sums[key].update(tokens=total, estimated_usd=cost, requests=1)
    check(sums.keys() == expected.keys(), name + ' coverage')
    for key, result in sums.items():
        for field, value in result.items():
            if field in expected[key]:
                check(value == D(expected[key][field]), str(key) + ' ' + field)
    return requests


def audit_inputs(films, studios, gallery):
    checks = {(r['studio'], name): r for name, r in films.items()}
    for k, v in studios.items():
        if int(v['shared_tokens']):
            checks[k,''] = {c:v['shared_'+c] for c in ('tokens', 'estimated_usd')}
    counts = price_rows('requests', checks, 5127)
    for k, v in studios.items():
        check(int(v['requests']) == sum(n for (s,_), n in counts.items() if k == s), k + ' requests')
    # The gallery rotates through the original twenty studios once per sequence number.
    items = {(r['studio'], '{}-{:02}'.format(r['studio'], (int(i)-1)//20 + 1)):r
             for i, r in gallery.items()}
    price_rows('gallery-requests', items, 2481)
    panels = {(r['judge'],r['board'],r['scene']) for r in table('sampling',120)}
    actual = {(r['judge'],r['board'],films[r['film']]['scene']) for r in table('ballots',600)}
    check(actual == panels, 'Sampling schedule')
    for r in table('sampling'):
        windows = json.loads(r['windows'])
        check(len(r['sha256']) == 64 and all(0 <= a < b <= 6 and hz > 0 and w > 0
                                            for a,b,hz,w in windows), 'Viewing windows')
    masters = index('masters', 'film', 150)
    check(masters.keys() == films.keys() and len({r['sha256'] for r in masters.values()}) == 150,
          'Master inventory')


def analyze():
    scenes = index('scenes','scene',6)
    films = index('films','film',150)
    studios = index('studios','studio',25)
    scores = ballots(films)
    source_checks(films, studios)
    by_scene = {(r['studio'],r['scene']): scores[f] for f,r in films.items()}
    check(by_scene.keys() == {(s,t) for s in studios for t in scenes}, 'Incomplete comparison')
    baseline = [s for s,r in studios.items() if r['baseline'] == '1']
    check(len(baseline) == 20, 'Reference set')
    gallery = index('gallery','number',300)
    check(all(r['coding_model'] == 'helio-alpha' and r['reasoning_effort'] == 'persistent'
              for r in gallery.values()), 'Gallery coding credits')
    check(Counter(r['studio'] for r in gallery.values()) == {s:15 for s in baseline}, 'Gallery coverage')

    audit_inputs(films, studios, gallery)
    costs, times, quality, adjusted = {}, {}, {}, {}
    for s, row in studios.items():
        group = [r for r in films.values() if r['studio'] == s]
        check(len(group) == int(row['films']) == 6, s + ' count')
        for k in METRICS:
            shared = D(row.get('shared_' + k, 0))
            check(shared + sum(D(r[k]) for r in group) == D(row[k]), s + ' ' + k)
        costs[s], times[s] = D(row['estimated_usd']), D(row['render_seconds'])
        quality[s] = mean(by_scene[s,t] for t in scenes)
        check(round(quality[s],7) == D(row['quality']), s + ' mean')
    c0, t0 = (median(values[s] for s in baseline) for values in (costs, times))
    for s in studios:
        adjusted[s] = float(quality[s]) - 4 * log2(costs[s]/c0) - 2 * log2(times[s]/t0)
        check(abs(adjusted[s] - float(studios[s]['all_round'])) < 5.001e-8, s + ' all-round')

    def dominates(a, b):
        return (costs[a] <= costs[b] and quality[a] >= quality[b]
                and (costs[a] < costs[b] or quality[a] > quality[b]))

    front = [s for s in sorted(studios, key=costs.get) if not any(dominates(a,s) for a in studios)]
    for i,(s,row) in enumerate(zip(front,table('frontier',len(front))),1):
        check(s == row['studio'] and int(row['position']) == i and costs[s] == D(row['estimated_usd'])
              and round(costs[s]/6,9) == D(row['usd_per_film']) and round(quality[s],7) == D(row['quality']),
              s + ' frontier')

    omissions, winners = [], {}
    for omit, scene in scenes.items():
        reduced = {s: mean(by_scene[s,t] for t in scenes if t != omit) for s in studios}
        order = sorted(studios,key=reduced.get,reverse=True)
        for s in order:
            # Tied entries share the rank of the first studio at that score.
            rank = 1 + sum(value > reduced[s] for value in reduced.values())
            omissions.append((omit,rank,s,reduced[s]))
        best = max(studios, key=lambda s: by_scene[s,omit])
        winners[scene['title']] = dict(scene=best, score=by_scene[best,omit],
                                       without=order[0], without_score=reduced[order[0]])
    published = [(r['omit_scene'],int(r['rank']),r['studio'],D(r['quality'])) for r in table('leave-one-out',150)]
    check(sorted(omissions) == sorted(published), 'Leave-one-out results')
    totals = {k:sum(D(r[k]) for r in studios.values()) for k in METRICS}
    for key in ('tokens','lines','requests'):
        totals[key] = sum(int(r[key]) for r in studios.values())
    ranking = [dict(studio=s, version=studios[s]['version'], quality=round(quality[s],7),
                    all_round=round(adjusted[s],7), estimated_usd=costs[s],
                    render_seconds=times[s], frontier=s in front)
               for s in sorted(studios,key=quality.get,reverse=True)]
    return dict(totals=totals, reference_usd=c0, reference_seconds=t0, ranking=ranking,
                quality_leader=ranking[0]['studio'], all_round_leader=max(studios,key=adjusted.get),
                frontier=front, scenes=winners)


def verify_files():
    manifest = (ROOT / 'SHA256SUMS').read_text(encoding='utf-8').splitlines()
    expected = dict(line.split('  ',1)[::-1] for line in manifest)
    files = {p.name:p for p in ROOT.glob('*.csv')}
    check(files.keys() == expected.keys(), 'CSV inventory mismatch')
    for name, path in files.items():
        check(hashlib.sha256(path.read_bytes()).hexdigest() == expected[name], name + ' checksum mismatch')


if __name__ == '__main__':
    if sys.argv[1:] not in ([], ['--json']):
        sys.exit('Usage: python3 analyze.py [--json]')
    result = analyze()
    verify_files()
    if '--json' in sys.argv:
        print(json.dumps(result,default=float,ensure_ascii=False,indent=2))
    else:
        print('Verified 600 ballots, 150 films, 25 studios, 150 sensitivity ranks, 300 gallery entries and 7,608 request prices.')
        print(f'{"Studio":24} {"Quality":>8} {"All-round":>10} {"USD (6)":>10} {"Seconds":>10}')
        for r in result['ranking']:
            print(f"{r['version']:24} {r['quality']:8.3f} {r['all_round']:10.3f} "
                  f"{r['estimated_usd']:10.4f} {r['render_seconds']:10.3f}")
        names = {r['studio']:r['version'] for r in result['ranking']}
        print('Highest quality:', names[result['quality_leader']])
        print('Highest all-round score:', names[result['all_round_leader']])
        print('Cost–quality frontier:', ', '.join(names[s] for s in result['frontier']))
        for title,r in result['scenes'].items():
            print(f"{title:22} winner {names[r['scene']]:14} when omitted {names[r['without']]}")
