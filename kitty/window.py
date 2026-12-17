from kittens.tui.handler import result_handler

directions = {
    "top": "u",
    "bottom": "e",
    "left": "n",
    "right": "i",
}


def main(args):
    pass


@result_handler(no_ui=True)
def handle_result(args, answer, target_window_id, boss):
    window = boss.active_window
    if window is None:
        return

    cmd = window.child.foreground_cmdline[0]
    act = args[1]  # e.g. -jump
    if act.startswith("-") and cmd.endswith("nvim"):
        second = directions[args[2]] if len(args) > 2 else ""
        window.write_to_child(f"\x1b[119;8u{act[1]}{second}")
        return

    if act in ("-close", "-quit") and cmd.endswith("yazi"):
        window.write_to_child("\x1b[99;5u")
        return

    def split(direction):
        layout = "hsplit" if direction in ("top", "bottom") else "vsplit"
        boss.launch("--cwd=current", f"--location={layout}")
        if direction in ("top", "left"):
            boss.active_tab.move_window(direction)

    # https://github.com/chancez/dotfiles/blob/master/kitty/.config/kitty/relative_resize.py
    def resize(direction):
        tab = boss.active_tab
        neighbors = tab.current_layout.neighbors_for_window(window, tab.windows)
        # Move the bottom or right edge unless it is against the window border.
        if direction in ("top", "bottom"):
            if neighbors.get("bottom"):
                tab.resize_window("taller" if direction == "bottom" else "shorter", 10)
            elif neighbors.get("top"):
                tab.resize_window("taller" if direction == "top" else "shorter", 10)
        elif direction in ("left", "right"):
            if neighbors.get("right"):
                tab.resize_window("wider" if direction == "right" else "narrower", 10)
            elif neighbors.get("left"):
                tab.resize_window("wider" if direction == "left" else "narrower", 10)

    act = act[1:]
    if act == "split":
        split(args[2])
    elif act == "close":
        boss.close_window()
    elif act == "quit":
        boss.quit()
    elif act == "jump":
        boss.active_tab.neighboring_window(args[2])
    elif act == "resize":
        resize(args[2])
    elif act == "move":
        boss.active_tab.move_window(args[2])
