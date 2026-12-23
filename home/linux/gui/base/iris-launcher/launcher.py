"""I.R.I.S — Niri 单行应用启动器。"""

from pathlib import Path

import gi

gi.require_version("Gdk", "3.0")
gi.require_version("GioUnix", "2.0")
gi.require_version("Gtk", "3.0")
gi.require_version("GtkLayerShell", "0.1")
from gi.repository import Gdk, Gio, GioUnix, GLib, Gtk, GtkLayerShell as Layer, Pango


# 与 Waybar 共用 Nerd Font 的单色图标。未知程序按桌面分类显示。
ICONS = {
    "firefox": "", "kitty": "", "steam": "", "moonlight": "",
    "mpv": "", "gimp": "", "chromium": "", "code": "󰨞",
    "WebBrowser": "", "TerminalEmulator": "", "FileManager": "",
    "Game": "", "Video": "", "Audio": "", "Graphics": "",
    "Development": "", "Office": "", "Network": "", "Settings": "",
}


class Entry:
    def __init__(self, app):
        self.app = app
        self.name = app.get_name()
        executable = Path(app.get_executable() or "").name.casefold()
        categories = (app.get_categories() or "").split(";")
        self.icon = ICONS.get(executable) or next(
            (icon for key, icon in ICONS.items() if key in categories), ""
        )
        fields = [
            self.name, app.get_string("Name"), executable, app.get_id(),
            app.get_generic_name(), *(app.get_keywords() or []),
        ]
        self.fields = [field.casefold() for field in fields if field]

    def rank(self, words):
        # 名称精确匹配优先，再依次考虑前缀、子串和别名。
        name = self.fields[0]
        if not words or name == " ".join(words):
            return 0
        if all(any(word in field for field in self.fields) for word in words):
            if name.startswith(words[0]):
                return 1
            return 2 if all(word in name for word in words) else 3
        return None


def applications():
    return sorted(
        (Entry(app) for app in Gio.AppInfo.get_all()
         if isinstance(app, GioUnix.DesktopAppInfo) and app.should_show()
         # Sunshine 在 iris-uv 由系统服务管理，不从菜单另起实例。
         and not app.get_id().startswith("dev.lizardbyte.app.Sunshine.")),
        key=lambda item: item.name.casefold(),
    )


def button(text, callback):
    widget = Gtk.Button(label=text, can_focus=False)
    widget.connect("clicked", lambda _: callback())
    return widget


class Launcher(Gtk.ApplicationWindow):
    def __init__(self, app):
        super().__init__(application=app, title="I.R.I.S · 应用")
        Layer.init_for_window(self)
        Layer.set_namespace(self, "iris-launcher")
        Layer.set_layer(self, Layer.Layer.OVERLAY)
        Layer.set_keyboard_mode(self, Layer.KeyboardMode.EXCLUSIVE)
        # 直接覆盖顶边的 Waybar，沿用它给桌面窗口预留的空间。
        Layer.set_exclusive_zone(self, -1)
        for edge in (Layer.Edge.TOP, Layer.Edge.LEFT, Layer.Edge.RIGHT):
            Layer.set_anchor(self, edge, True)

        screen = self.get_screen()
        self.set_visual(screen.get_rgba_visual())
        css = Gtk.CssProvider()
        css.load_from_path(str(Path(__file__).with_name("style.css")))
        Gtk.StyleContext.add_provider_for_screen(
            screen, css, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
        )
        bar = Gtk.Box(name="bar")
        self.add(bar)
        search = Gtk.Box(name="search")
        self.entry = Gtk.Entry(placeholder_text="搜索", width_chars=14)
        search.add(Gtk.Label(label=""))
        search.pack_start(self.entry, True, True, 0)
        for widget in (Gtk.Box(name="logo"), Gtk.Label(name="mode", label="[应用]"), search):
            bar.add(widget)
            arrow = Gtk.Box(name=widget.get_name() + "-arrow")
            arrow.get_style_context().add_class("arrow")
            bar.add(arrow)

        self.results = Gtk.Box(name="results")
        bar.pack_start(self.results, True, True, 0)
        self.pager = button("", lambda: self.move(1))
        self.pager.set_name("next")
        bar.add(self.pager)
        close = button("×", self.destroy)
        close.set_name("close")
        bar.add(close)

        self.apps = applications()
        self.pager.get_child().set_width_chars(2 * len(str(len(self.apps))) + 4)
        self.composing = False
        self.entry.connect("preedit-changed", self.preedit)
        self.entry.connect("changed", self.filter)
        self.entry.connect("activate", self.launch)
        self.connect("key-press-event", self.keypress)
        self.width = 0
        self.results.connect("size-allocate", self.resize)
        self.filter()
        self.show_all()
        self.entry.grab_focus()

    def filter(self, *_):
        words = self.entry.get_text().casefold().split()
        ranked = [(score, app) for app in self.apps if (score := app.rank(words)) is not None]
        self.matches = [app for _, app in sorted(ranked, key=lambda pair: pair[0])]
        self.index = self.start = 0
        self.render()

    def resize(self, _, rect):
        if self.width != rect.width:
            self.width = rect.width
            # 等 GTK 完成当前布局，否则第一帧新增按钮只有 1px。
            GLib.idle_add(self.render)

    def move(self, delta):
        if self.matches:
            self.index = (self.index + delta) % len(self.matches)
            self.render()

    def render(self, error=None):
        for child in self.results.get_children():
            child.destroy()
        count = len(self.matches)
        self.pager.get_child().set_text(f"{self.index + 1 if count else 0}/{count}  ")
        self.pager.set_sensitive(count > 1)
        if error or not count:
            self.results.add(Gtk.Label(label=error or "  无匹配"))
        elif self.width:
            self.start = min(self.start, self.index)
            remaining = self.width
            for i in range(self.start, count):
                item = self.matches[i]
                candidate = button(f"{item.icon}  {item.name}", lambda a=item: self.launch(item=a))
                label = candidate.get_child()
                label.set_ellipsize(Pango.EllipsizeMode.END)
                label.set_max_width_chars(24)
                candidate.set_tooltip_text(item.name)
                if i == self.index:
                    candidate.get_style_context().add_class("active")
                candidate.show_all()
                size = candidate.get_preferred_width().natural_width
                # 仅保留完整候选，向右翻页时让当前选项始终可见。
                if i > self.start and size > remaining and i > self.index:
                    break
                while size > remaining and self.start < self.index:
                    first = self.results.get_children()[0]
                    remaining += first.get_preferred_width().natural_width
                    first.destroy()
                    self.start += 1
                self.results.add(candidate)
                remaining -= size
        self.results.show_all()

    def launch(self, *_, item=None):
        if not self.matches:
            return
        selected = item or self.matches[self.index]
        context = self.get_display().get_app_launch_context()
        context.set_timestamp(Gtk.get_current_event_time())
        try:
            # 交给 GIO 处理桌面条目的参数、工作目录与 D-Bus 激活。
            selected.app.launch([], context)
        except GLib.Error:
            self.render("  启动失败，请检查应用是否可用")
            return
        self.destroy()

    def preedit(self, _, text):
        self.composing = bool(text)

    def keypress(self, _, event):
        # 中文组词时，翻页、选字和取消交给输入法。
        if self.composing:
            return False
        key = event.keyval
        if key == Gdk.KEY_Escape:
            self.destroy()
        elif key in (Gdk.KEY_Left, Gdk.KEY_Up, Gdk.KEY_ISO_Left_Tab):
            self.move(-1)
        elif key in (Gdk.KEY_Right, Gdk.KEY_Down, Gdk.KEY_Tab):
            self.move(1)
        else:
            return False
        return True


def toggle(app):
    window = app.get_active_window()
    if window:
        window.destroy()
    else:
        Launcher(app)


if __name__ == "__main__":
    launcher = Gtk.Application(application_id="org.iris.Launcher")
    launcher.connect("activate", toggle)
    launcher.run()
