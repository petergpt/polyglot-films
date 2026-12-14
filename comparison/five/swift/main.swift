import Darwin
let args=CommandLine.arguments.dropFirst().compactMap{Int($0)}
guard args.count==5, args[0]>0, args[1]>0, args[2]>=0, args[3]>=0, args[4]>0, args[2]+args[3]<=args[4] else { exit(64) }
let outputFilm=Film(args[0],args[1])
let scene=Scene(outputFilm)
for index in args[2]..<(args[2]+args[3]) {
    scene.render(Double(index)*6/Double(args[4]))
    outputFilm.write()
}
