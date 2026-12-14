"""YouTube to MP3 - paste a link, click Download, the MP3 goes to Downloads."""
import os
import queue
import subprocess
import sys
import threading
import tkinter as tk

from pathlib import Path

# Send all text output to a log file next to the app. When started from a
# launcher there is no terminal to write to (on Windows none at all, on Mac
# the launcher's window closes), and writing there would crash the download.
_log = open(Path(__file__).with_name("youtube_mp3.log"), "w", encoding="utf-8", buffering=1)
sys.stdout = sys.stderr = _log

# Make the helper programs installed next to Python (ffmpeg, deno) findable.
_bin = Path(sys.executable).parent
os.environ["PATH"] = str(_bin) + os.pathsep + os.environ.get("PATH", "")

import customtkinter as ctk
import imageio_ffmpeg
import yt_dlp

HERE = Path(__file__).resolve().parent
WINDOWS = os.name == "nt"


def find_downloads():
    """The Downloads folder, even if it was moved on Windows (for example to another drive)."""
    if WINDOWS:
        try:
            import winreg
            key = winreg.OpenKey(winreg.HKEY_CURRENT_USER,
                r"Software\Microsoft\Windows\CurrentVersion\Explorer\Shell Folders")
            path = Path(winreg.QueryValueEx(key, "{374DE290-123F-4565-9164-39C4925E467B}")[0])
            if path.is_dir():
                return path
        except OSError:
            pass
    return Path.home() / "Downloads"


DOWNLOADS = find_downloads()

# ---- Look -------------------------------------------------------------------
# Colours are (light mode, dark mode) pairs; the app follows the computer's setting.
FONT = "Segoe UI" if WINDOWS else ".AppleSystemUIFont"
RED = "#E5322D"
RED_HOVER = "#C4251F"
BG = ("#F2F2F5", "#18181B")
CARD = ("#FFFFFF", "#26262B")
FIELD = ("#F4F4F6", "#1E1E22")
BORDER = ("#E1E1E6", "#3A3A40")
TEXT = ("#1D1D1F", "#F5F5F7")
MUTED = ("#6E6E73", "#A1A1AA")
GREEN = ("#1E8E3E", "#4ADE80")
ERROR = ("#D93025", "#F87171")
TRACK = ("#E8E8ED", "#3A3A40")


def download(url, post):
    """Runs in a background thread. Reports back with post(kind, value)."""
    def progress(d):
        if d["status"] == "downloading":
            total = d.get("total_bytes") or d.get("total_bytes_estimate")
            if total:
                frac = min(d.get("downloaded_bytes", 0) / total, 1.0)
                post("progress", frac)
                post("status", (f"Downloading...  {int(frac * 100)}%", "normal"))
            else:
                post("progress", None)
                post("status", ("Downloading...", "normal"))
        elif d["status"] == "finished":
            post("progress", None)
            post("status", ("Converting to MP3...", "normal"))

    opts = {
        "format": "bestaudio/best",
        "outtmpl": str(DOWNLOADS / "%(title)s.%(ext)s"),
        "noplaylist": True,
        "ffmpeg_location": imageio_ffmpeg.get_ffmpeg_exe(),
        "postprocessors": [
            {"key": "FFmpegExtractAudio", "preferredcodec": "mp3", "preferredquality": "192"}
        ],
        "progress_hooks": [progress],
        "quiet": True,
        "noprogress": True,
        "no_warnings": True,
    }
    with yt_dlp.YoutubeDL(opts) as ydl:
        info = ydl.extract_info(url, download=True)
    path = None
    for d in info.get("requested_downloads") or []:
        path = d.get("filepath") or path
    return info.get("title", "Your song"), path


def show_in_folder(path):
    try:
        if WINDOWS:
            subprocess.Popen(["explorer", "/select,", str(path)])
        else:
            subprocess.Popen(["open", "-R", str(path)])
    except OSError as e:
        print("ERROR: could not open folder:", e)


def update_in_background():
    """Quietly update the downloader after the window closes, so it keeps
    working when YouTube changes things. The new version is used next time."""
    python = Path(sys.executable)
    if WINDOWS:
        python = python.with_name("python.exe")  # pythonw cannot run pip reliably
    cmd = [str(python), "-m", "pip", "install", "-q", "--disable-pip-version-check",
           "-U", "-r", str(HERE / "requirements.txt")]
    try:
        if WINDOWS:
            subprocess.Popen(cmd, creationflags=0x08000000,  # no console window
                             stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        else:
            subprocess.Popen(cmd, start_new_session=True,
                             stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except OSError as e:
        print("ERROR: could not start update:", e)


def main():
    if WINDOWS:
        # Show our own icon in the taskbar instead of Python's.
        try:
            import ctypes
            ctypes.windll.shell32.SetCurrentProcessExplicitAppUserModelID("YouTubeToMP3")
        except Exception:
            pass

    ctk.set_appearance_mode("system")
    root = ctk.CTk(fg_color=BG)
    root.title("YouTube to MP3")
    root.geometry("600x440")
    root.resizable(False, False)
    try:
        if WINDOWS:
            root.after(250, lambda: root.iconbitmap(str(HERE / "icon.ico")))
        else:
            root.iconphoto(True, tk.PhotoImage(file=str(HERE / "icon.png")))
    except tk.TclError:
        pass

    def font(size, weight="normal"):
        return ctk.CTkFont(family=FONT, size=size, weight=weight)

    card = ctk.CTkFrame(root, fg_color=CARD, corner_radius=18, border_width=1, border_color=BORDER)
    card.pack(padx=24, pady=24, fill="both", expand=True)
    inner = ctk.CTkFrame(card, fg_color="transparent")
    inner.pack(padx=30, pady=26, fill="both", expand=True)

    ctk.CTkLabel(inner, text="YouTube to MP3", font=font(26, "bold"), text_color=TEXT,
                 anchor="w").pack(fill="x")
    ctk.CTkLabel(inner, text="Paste a YouTube link, then press Download.", font=font(15),
                 text_color=MUTED, anchor="w").pack(fill="x", pady=(2, 20))

    row = ctk.CTkFrame(inner, fg_color="transparent")
    row.pack(fill="x")
    entry = ctk.CTkEntry(row, height=46, corner_radius=12, font=font(15), fg_color=FIELD,
                         border_width=1, border_color=BORDER, text_color=TEXT,
                         placeholder_text="https://www.youtube.com/watch?v=...",
                         placeholder_text_color=MUTED)
    entry.pack(side="left", fill="x", expand=True)

    def paste():
        try:
            text = root.clipboard_get().strip()
        except tk.TclError:
            return
        entry.delete(0, "end")
        entry.insert(0, text)

    ctk.CTkButton(row, text="Paste", width=90, height=46, corner_radius=12, font=font(15, "bold"),
                  fg_color=FIELD, hover_color=BORDER, text_color=TEXT, border_width=1,
                  border_color=BORDER, command=paste).pack(side="left", padx=(10, 0))

    button = ctk.CTkButton(inner, text="Download MP3", height=50, corner_radius=12,
                           font=font(17, "bold"), fg_color=RED, hover_color=RED_HOVER,
                           text_color="#FFFFFF", text_color_disabled="#FFFFFF")
    button.pack(fill="x", pady=(14, 18))

    # Progress area: bar + status line + "Show in folder" link.
    bar = ctk.CTkProgressBar(inner, height=10, corner_radius=5, fg_color=TRACK,
                             progress_color=RED, mode="determinate")
    bar.set(0)
    bottom = ctk.CTkFrame(inner, fg_color="transparent", height=100)
    bottom.pack(fill="x")
    bottom.pack_propagate(False)
    status = ctk.CTkLabel(bottom, text="", font=font(14), text_color=MUTED, anchor="w",
                          justify="left", wraplength=480)
    status.pack(fill="x", anchor="w", pady=(8, 6))
    folder_btn = ctk.CTkButton(bottom, text="Show in folder", width=120, height=32,
                               corner_radius=10, font=font(13, "bold"), fg_color=FIELD,
                               hover_color=BORDER, text_color=TEXT, border_width=1,
                               border_color=BORDER)
    TONES = {"normal": MUTED, "error": ERROR, "success": GREEN}

    # The download runs in a background thread, which must not touch the
    # window directly (on Mac that silently fails). It posts messages here
    # instead, and the window checks for them 20 times a second.
    messages = queue.Queue()
    post = lambda kind, value=None: messages.put((kind, value))
    state = {"indeterminate": False, "last_file": None}

    def set_bar(value):
        if value is None:  # unknown length: animate back and forth
            if not state["indeterminate"]:
                bar.configure(mode="indeterminate")
                bar.start()
                state["indeterminate"] = True
        else:
            if state["indeterminate"]:
                bar.stop()
                bar.configure(mode="determinate")
                state["indeterminate"] = False
            bar.set(value)

    def check_messages():
        while not messages.empty():
            kind, value = messages.get()
            if kind == "status":
                text, tone = value
                status.configure(text=text, text_color=TONES[tone])
            elif kind == "progress":
                set_bar(value)
            elif kind == "done":
                title, path = value
                set_bar(1.0)
                bar.configure(progress_color=GREEN)
                if len(title) > 70:
                    title = title[:67].rstrip() + "..."
                status.configure(text=f"Saved to Downloads:  {title}", text_color=GREEN)
                if path:
                    state["last_file"] = path
                    folder_btn.pack(anchor="w")
            elif kind == "failed":
                set_bar(0)
                bar.pack_forget()
                status.configure(text="Something went wrong.\nCheck the link and try again.",
                                 text_color=ERROR)
            elif kind == "finished":
                button.configure(state="normal", text="Download MP3")
                entry.delete(0, "end")
                root.focus_set()
                try:
                    entry._activate_placeholder()  # show the grey hint again
                except Exception:
                    pass
        root.after(50, check_messages)

    def start(_event=None):
        if str(button.cget("state")) == "disabled":
            return
        url = entry.get().strip()
        if not url:
            paste()  # nothing typed: try what was copied
            url = entry.get().strip()
        if not url:
            status.configure(text="Copy a YouTube link first, then press Paste.",
                             text_color=ERROR)
            return
        button.configure(state="disabled", text="Downloading...")
        folder_btn.pack_forget()
        bar.configure(progress_color=RED)
        bar.pack(fill="x", before=bottom)
        set_bar(None)
        status.configure(text="Getting the song...", text_color=MUTED)

        def work():
            try:
                post("done", download(url, post))
            except BaseException as e:
                print("ERROR:", e)
                post("failed")
            finally:
                post("finished")  # always give the button back

        threading.Thread(target=work, daemon=True).start()

    button.configure(command=start)
    folder_btn.configure(command=lambda: state["last_file"] and show_in_folder(state["last_file"]))
    entry.bind("<Return>", start)
    check_messages()

    def on_close():
        update_in_background()
        root.destroy()

    root.protocol("WM_DELETE_WINDOW", on_close)
    root.mainloop()


if __name__ == "__main__":
    main()
