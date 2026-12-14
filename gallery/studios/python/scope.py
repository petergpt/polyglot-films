"""Film operator for the Microcosmos collection."""
import sys,importlib
from optics import Film
scenes = {
    1: "valves",
    2: "wing",
    3: "frost",
    4: "pulse",
    5: "pollen",
    6: "cytokinesis",
    7: "ciliate",
    8: "lamella",
    9: "stoma",
    10: "magnetic",
    11: "mycelium",
    12: "comb",
    13: "spherulites",
    14: "carrier",
    15: "bear",
}
def lens(scene):
    return importlib.import_module(scenes[scene]).frame
def print_range(scene,width,height,first,count,total):
    film=Film(width,height)
    frame=lens(scene)
    for f in range(first,first+count):
        film.t=f/max(1,total-1)
        film.f=f
        sys.stdout.buffer.write(frame(film).tobytes())
if __name__=="__main__":
    print_range(*map(int,sys.argv[1:]))
