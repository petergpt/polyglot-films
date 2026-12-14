  // The renderer calls this at n / 24. Construct the original pose exactly once.
  return function(seconds) {
    if (!frozen) frozen = freeze(86/24);
    const {theta, range, target, start} = frozen;
    const u = ease(.25, 5.5, seconds);
    // Leave the original view matrix alone through frame 6. At the far mark
    // the lens is just below the sea wall, with the lighthouse beside the bike.
    if (u > 0) {
      const azimuth = theta + u * 41 * PI / 180;
      const aim = target.clone().lerp(v(.08,1.66,.02), u);
      const radius = mix(range, 9.25, u);
      const height = mix(start.y, .415, u*(1.7-.7*u));
      cam.position.set(aim.x + sin(azimuth)*radius, height, aim.z + cos(azimuth)*radius);
      cam.lookAt(aim);
      U.focusZ.value = radius;
    }
    draw();
  };
