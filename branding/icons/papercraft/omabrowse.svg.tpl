<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
  <title>OmaBrowse</title>
  <desc>OmaBrowse's mark: a window frame with three panes along its top bar, lighter at the top, and a pale block inside it, with a hard shadow.</desc>
  <defs>
    <linearGradient id="main" x1="0" y1="0" x2="0" y2="1">
      <stop stop-color="{{ icon_main_end }}"/>
      <stop offset="1" stop-color="{{ icon_main }}"/>
    </linearGradient>
  </defs>
  <!-- One hard shadow, as Hype's slides. -->
  <path d="M43 47h426v53.25h-426zM43 100.25h53.25v53.25h-53.25zM149.5 100.25h53.25v53.25h-53.25zM256 100.25h53.25v53.25h-53.25zM362.5 100.25h106.5v53.25h-106.5zM43 153.5h426v53.25h-426zM43 206.75h53.25v53.25h-53.25zM43 260h53.25v53.25h-53.25zM43 313.25h53.25v53.25h-53.25zM43 366.5h53.25v53.25h-53.25zM43 419.75h53.25v53.25h-53.25zM256 260h159.75v53.25h-159.75zM256 313.25h106.5v53.25h-106.5zM256 366.5h53.25v53.25h-53.25zM362.5 366.5h53.25v53.25h-53.25z" fill="{{ icon_shadow }}" transform="translate(0 10)"/>
  <!-- The frame, in the main color, lighter at the top. -->
  <path d="M43 47h426v53.25h-426zM43 100.25h53.25v53.25h-53.25zM149.5 100.25h53.25v53.25h-53.25zM256 100.25h53.25v53.25h-53.25zM362.5 100.25h106.5v53.25h-106.5zM43 153.5h426v53.25h-426zM43 206.75h53.25v53.25h-53.25zM43 260h53.25v53.25h-53.25zM43 313.25h53.25v53.25h-53.25zM43 366.5h53.25v53.25h-53.25zM43 419.75h53.25v53.25h-53.25z" fill="url(#main)"/>
  <!-- The block, pale, as Google Messages' mark. -->
  <path d="M256 260h159.75v53.25h-159.75zM256 313.25h106.5v53.25h-106.5zM256 366.5h53.25v53.25h-53.25zM362.5 366.5h53.25v53.25h-53.25z" fill="{{ icon_paper }}"/>
</svg>
