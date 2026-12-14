"""Render a half-open interval of a six second shot to standard output."""
import importlib
import sys
from PIL import Image

def main():
    scene, width, height, first, count, total = map(int, sys.argv[1:])
    if not 0 <= first <= first + count <= total or min(total, width, height) <= 0:
        raise ValueError("invalid interval or dimensions")
    films = {1:'courser', 2:'monsoon', 3:'rain', 4:'offshore', 5:'rose'}
    frame = importlib.import_module(films[scene]).make(width, height)
    for i in range(first, first + count):
        picture = frame(6 * i / total)
        assert picture.mode == 'RGB' and picture.size == (width, height)
        sys.stdout.buffer.write(picture.tobytes())

if __name__ == '__main__':
    main()
