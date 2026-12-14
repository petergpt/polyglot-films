import Darwin
import simd

func compose(_ g:Scene) {
    switch g.shot {
    case 1: scarab(g)
    case 2: flourish(g)
    case 3: prism(g)
    case 4: moonWatch(g)
    case 5: sillage(g)
    case 6: musicBox(g)
    case 7: pearlDrop(g)
    case 8: repair(g)
    case 9: jadeFan(g)
    case 10: furnace(g)
    case 11: geode(g)
    case 12: lapidary(g)
    case 13: lastGrain(g)
    case 14: groove(g)
    case 15: magnolia(g)
    default: fatalError("Shot not yet built")
    }
}
