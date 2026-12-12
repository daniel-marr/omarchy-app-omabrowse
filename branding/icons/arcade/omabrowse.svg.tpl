<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512" shape-rendering="crispEdges">
  <title>OmaBrowse</title>
  <desc>OmaBrowse's mark in pixels: a window frame with three panes along its top bar and a pointer inside it, all in the theme's accent, lighter at the top and darker at the bottom.</desc>
  <!-- A 16 by 16 grid of 28 unit pixels, in one path with a hairline stroke
       so no seam shows between neighbors. -->
  <defs>
    <!-- The brand mark's gradient: the main colour in the middle, lightened
         toward the top and darkened toward the bottom. -->
    <linearGradient id="light" x1="0" y1="0" x2="0" y2="1">
      <stop stop-color="#fff" stop-opacity=".6"/>
      <stop offset=".365" stop-color="#fff" stop-opacity=".3"/>
      <stop offset=".542" stop-color="#fff" stop-opacity="0"/>
    </linearGradient>
    <linearGradient id="dark" x1="0" y1="0" x2="0" y2="1">
      <stop offset=".542" stop-color="#000" stop-opacity="0"/>
      <stop offset=".774" stop-color="#000" stop-opacity=".25"/>
      <stop offset="1" stop-color="#000" stop-opacity=".5"/>
    </linearGradient>
  </defs>
  <path fill="{{ accent }}" stroke="{{ accent }}" d="M32 32h448v28h-448zM32 60h448v28h-448zM32 88h56v28h-56zM144 88h56v28h-56zM256 88h56v28h-56zM368 88h112v28h-112zM32 116h56v28h-56zM144 116h56v28h-56zM256 116h56v28h-56zM368 116h112v28h-112zM32 144h448v28h-448zM32 172h448v28h-448zM32 200h56v28h-56zM32 228h56v28h-56zM32 256h56v28h-56zM32 284h56v28h-56zM32 312h56v28h-56zM32 340h56v28h-56zM32 368h56v28h-56zM32 396h56v28h-56zM32 424h56v28h-56zM32 452h56v28h-56zM256 256h168v28h-168zM256 284h168v28h-168zM256 312h112v28h-112zM256 340h112v28h-112zM256 368h56v28h-56zM368 368h56v28h-56zM256 396h56v28h-56zM368 396h56v28h-56z"/>
  <path fill="url(#light)" d="M32 32h448v28h-448zM32 60h448v28h-448zM32 88h56v28h-56zM144 88h56v28h-56zM256 88h56v28h-56zM368 88h112v28h-112zM32 116h56v28h-56zM144 116h56v28h-56zM256 116h56v28h-56zM368 116h112v28h-112zM32 144h448v28h-448zM32 172h448v28h-448zM32 200h56v28h-56zM32 228h56v28h-56zM32 256h56v28h-56zM32 284h56v28h-56zM32 312h56v28h-56zM32 340h56v28h-56zM32 368h56v28h-56zM32 396h56v28h-56zM32 424h56v28h-56zM32 452h56v28h-56zM256 256h168v28h-168zM256 284h168v28h-168zM256 312h112v28h-112zM256 340h112v28h-112zM256 368h56v28h-56zM368 368h56v28h-56zM256 396h56v28h-56zM368 396h56v28h-56z"/>
  <path fill="url(#dark)" d="M32 32h448v28h-448zM32 60h448v28h-448zM32 88h56v28h-56zM144 88h56v28h-56zM256 88h56v28h-56zM368 88h112v28h-112zM32 116h56v28h-56zM144 116h56v28h-56zM256 116h56v28h-56zM368 116h112v28h-112zM32 144h448v28h-448zM32 172h448v28h-448zM32 200h56v28h-56zM32 228h56v28h-56zM32 256h56v28h-56zM32 284h56v28h-56zM32 312h56v28h-56zM32 340h56v28h-56zM32 368h56v28h-56zM32 396h56v28h-56zM32 424h56v28h-56zM32 452h56v28h-56zM256 256h168v28h-168zM256 284h168v28h-168zM256 312h112v28h-112zM256 340h112v28h-112zM256 368h56v28h-56zM368 368h56v28h-56zM256 396h56v28h-56zM368 396h56v28h-56z"/>
</svg>
