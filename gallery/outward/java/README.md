# The Brass Iris

A biplane in a turning brass reflector gives way to the red wax seal behind it. The twin propellers bank away and the letter falls over a canal city. Fourteen sewn silk panels catch the air and check its fall.

* 12–29 • A glint crosses the glass as the engines enter.
* 30–43 • Twelve steel leaves close. Amber lamps turn green.
* 47–57 • The seal appears. The rams throw the letter clear.
* 61–75 • The tray retracts and tangled silk lifts into the slipstream.
* 81–86 • The lines snap taut. The letter swings under the canopy.
* 96–116 • The crown turns toward us above the bay.

Run `./build` with the JDK, tested on OpenJDK 25. Set `JAVA_HOME` if needed. `./track` emits the reflector placement. `./render WIDTH HEIGHT FIRST COUNT` writes straight RGBA.

Java generates the meshes, cloth motion, light maps, water and atmosphere from equations. Four depth samples per pixel resolve the moving opening. The camera and cloth are choreographed. The moving picture in the glass comes from the producer during compositing.
