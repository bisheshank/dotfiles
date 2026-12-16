{ pkgs, lib, ... }:
let
  configPy = ''
    # Managed by Home Manager
    config.load_autoconfig(True)

    # Sidebar and tabs
    config.bind('xx', 'config-cycle tabs.show always never')
    config.bind('b', 'cmd-set-text -s :quickmark-load -t')
    c.tabs.position = 'left'
    c.tabs.show = 'always'
    c.completion.shrink = True
    c.completion.open_categories = ['searchengines', 'quickmarks', 'bookmarks', 'history', 'filesystem']

    # Content and zoom
    c.content.webgl = False
    c.zoom.default = '120%'

    # URLs and search
    c.url.default_page = 'https://calendar.google.com/calendar/u/0/r/week'
    c.url.start_pages = ['https://calendar.google.com/calendar/u/0/r/week']
    c.url.searchengines = {'DEFAULT': 'https://google.com/search?q={}'}

    # Per-site permissions
    c.content.javascript.clipboard = 'access'
    c.content.notifications.enabled = 'ask'
    with config.pattern('https://app.zoom.us') as p:
        p.content.desktop_capture = True
    with config.pattern('https://calendar.google.com') as p:
        p.content.notifications.enabled = False
    with config.pattern('https://calendar.google.com?cid=%25s') as p:
        p.content.register_protocol_handler = True
    with config.pattern('https://mail.google.com?extsrc=mailto&url=%25s') as p:
        p.content.register_protocol_handler = True
  '';
in
{
  # Config-only so macOS doesn't build QtWebEngine from source.
  # macOS reads ~/.qutebrowser/, Linux reads ~/.config/qutebrowser/.
  # Quickmarks stay local (unmanaged) so private bookmarks aren't committed.
  home.file = lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
    ".qutebrowser/config.py".text = configPy;
  };

  xdg.configFile = lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
    "qutebrowser/config.py".text = configPy;
  };
}
