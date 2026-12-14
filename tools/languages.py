"""Make one 5 × 3 moving contact sheet per language from local gallery clips."""
import argparse
import tempfile
from collections import defaultdict
from pathlib import Path

from media import grid, inspect, read, root


def groups():
    ordered = defaultdict(list)
    works = read('gallery/index.json')['films']
    for key in sorted(works, key=lambda k: works[k]['number']):
        ordered[works[key]['studio']].append(key)
    assert len(ordered) == 20 and all(len(keys) == 15 for keys in ordered.values())
    return ordered


def build(folder, replace):
    # The browser reads the same order from data.js and can reflow the tiles
    # into a portrait screen without opening 15 independent video decoders.
    output = folder / 'languages'
    output.mkdir(exist_ok=True)
    for language, keys in sorted(groups().items()):
        target = output / f'{language}.mp4'
        if not target.exists() or replace:
            sources = [folder / 'gallery' / f'{key}.mp4' for key in keys]
            for path in sources:
                if not path.is_file():
                    raise SystemExit(f'Missing {path}. Build the gallery screenings first.')
            with tempfile.TemporaryDirectory(dir=output) as temp:
                candidate = Path(temp) / target.name
                grid(sources, 5, 384, candidate)
                candidate.replace(target)
        inspect(target, 144, 1920)
        print(language, target.stat().st_size, flush=True)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--media', type=Path, default=root / 'media')
    parser.add_argument('--replace', action='store_true')
    args = parser.parse_args()
    build(args.media.resolve(), args.replace)
