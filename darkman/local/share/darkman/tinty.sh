#!/usr/bin/env sh
## tinty is almost all I need to apply colorschemes
## https://github.com/tinted-theming/tinty

# noctalia needs to run before tinty as, noctalia is in charge of generating the
# themes. If it run after, the theme won't change
#
# I also want to trigger darkman from noctalia, if the theme is the same that is
# already set, this prevents entering in a infinite loop. However I assume
# darkman will run two times instead of 1. But that's fine
if [ "$(noctalia msg theme-mode-get)" != "${1}" ]; then
  if [ "${1}" = "dark" ]; then
      noctalia msg color-scheme-set wallpaper m3-monochrome
  else
      noctalia msg color-scheme-set wallpaper vibrant
  fi

  # doing the screen transition here makes the transition look smoother
  niri msg action do-screen-transition --delay-ms 250

  noctalia msg theme-mode-set "${1}"

  # set a random wallpaper from the dark or light folder
  dir="$HOME/Pictures/Wallpapers/$1"
  wp=$(find -L "$dir" -type f | shuf -n1)
  noctalia msg wallpaper-set "$wp"
fi

tinty apply "base16-noctalia"

# needed to tell active kitty windows to reload the theme. Does not seem to work
# as a hook in tinty config
pkill --signal SIGUSR1 kitty
