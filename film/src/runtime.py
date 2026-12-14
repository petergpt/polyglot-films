"""Compare two ways to execute the same Java pelican classes on one computer.

Use a HotSpot JDK (17 or later) on PATH. This separate illustration never edits
the historical study results or uses their render timings as a control.
"""
from pathlib import Path
from statistics import median
from time import perf_counter_ns
import argparse
import hashlib
import json
import platform
import re
import subprocess
import tempfile

source = Path(__file__).resolve().parents[2] / 'comparison/pelican/java'
java_sources = sorted(source.glob('*.java'))
options = ['-Djava.awt.headless=true', '-XX:ActiveProcessorCount=1',
           '-XX:+UseSerialGC', '-Xmx520m']
scene = ['Pelican', '6', '3840', '2160', '79', '1', '144']
modes = ['-Xmixed', '-Xint']


def sha(data):
    return hashlib.sha256(data).hexdigest()


def compare(classes):
    subprocess.run(['javac', '-g:none', '-encoding', 'UTF-8', '-d', classes,
                    *java_sources], check=True)
    version = subprocess.run(['java', '-version'], capture_output=True,
                             text=True, check=True).stderr.splitlines()[0]
    report = {
        'machine': [platform.system(), platform.release(), platform.machine()],
        'java': version, 'options': options, 'arguments': scene,
        'source_sha256': {p.name: sha(p.read_bytes()) for p in java_sources},
        'class_sha256': {p.name: sha(p.read_bytes()) for p in sorted(classes.glob('*.class'))},
        'clock': 'Fresh process through the last raw RGB byte and exit, including JVM startup. '
                 'Excludes javac, validation, hashing and video encoding.',
        'order': 'Three pairs with the starting mode alternated. Same classes for all six launches.',
        'runs': [],
    }
    expected = None
    for i in range(3):
        for mode in (modes if i % 2 == 0 else modes[::-1]):
            cmd = ['java', mode, *options, '-cp', classes, *scene]
            start = perf_counter_ns()
            rgb = subprocess.check_output(cmd)
            elapsed = (perf_counter_ns() - start) / 1e9
            assert len(rgb) == 3840 * 2160 * 3
            if expected is None:
                expected = rgb
            report['runs'].append(dict(mode=mode, seconds=elapsed,
                                       matches_first=rgb == expected, rgb24_sha256=sha(rgb)))
            print(mode, round(elapsed, 3), 'seconds', 'match' if rgb == expected else 'different',
                  flush=True)
    report['median_seconds'] = {mode: median(r['seconds'] for r in report['runs']
                                            if r['mode'] == mode) for mode in modes}
    # Keep tracing outside the timings. Verify that a drawing method was compiled.
    log = classes / 'compile.log'
    cmd = ['java', '-Xmixed', *options, '-Xlog:jit+compilation=debug:file=' + str(log),
           '-cp', classes, *scene]
    assert subprocess.check_output(cmd) == expected
    methods = sorted(set(re.findall(r'\bLight::[a-zA-Z0-9_]+', log.read_text())))
    report['additional_untimed_run'] = {'rgb24_sha256': sha(expected),
                                       'renderer_methods_compiled': methods}
    return report


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--out', type=Path, default=Path('build/runtime.json'))
    args = parser.parse_args()
    if args.out.exists():
        raise SystemExit('Choose a fresh --out to preserve the earlier measurement.')
    args.out.parent.mkdir(exist_ok=True, parents=True)
    with tempfile.TemporaryDirectory() as directory:
        data = compare(Path(directory))
    args.out.write_text(json.dumps(data, indent=2) + '\n')
    print(data['median_seconds'])
