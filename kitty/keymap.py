from kittens.tui.handler import result_handler
from kitty.keys import keyboard_mode_name


def main(args):
    pass


@result_handler(no_ui=True)
def handle_result(args, answer, target_window_id, boss):
    window = boss.active_window
    if window is None:
        return

    cmd = window.child.foreground_cmdline[0]
    if args[1] == "C-i":
        if cmd.endswith("zsh") or keyboard_mode_name(window.screen) == "kitty":
            window.write_to_child("\x1b[105;5u")
        else:
            window.write_to_child("\x09")

    elif args[1] == "S-s" and cmd.endswith("nvim"):
        window.write_to_child("\x1b[115;8u")
