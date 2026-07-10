"""Hybrid launcher for PII Remover - GUI with CLI fallback."""

import sys
import os
import time
import threading

# Print startup status
print("\n" + "=" * 70)
print("  PII Remover - Starting Up")
print("=" * 70)
print("\n[1/7] Loading core modules...", flush=True)

def create_splash_screen():
    """Create a splash screen with loading animation."""
    try:
        import tkinter as tk
        from tkinter import font

        splash = tk.Tk()
        splash.attributes('-topmost', True)
        splash.attributes('-alpha', 0.95)

        # Center window
        splash.update_idletasks()
        width = 500
        height = 250
        x = (splash.winfo_screenwidth() // 2) - (width // 2)
        y = (splash.winfo_screenheight() // 2) - (height // 2)
        splash.geometry(f'{width}x{height}+{x}+{y}')

        splash.resizable(False, False)
        splash.title("PII Remover")

        # Remove window decorations for splash
        splash.overrideredirect(False)

        # Frame
        frame = tk.Frame(splash, bg='#f0f0f0')
        frame.pack(fill=tk.BOTH, expand=True, padx=20, pady=20)

        # Title
        title_font = font.Font(family="Arial", size=16, weight="bold")
        title = tk.Label(frame, text="PII Remover", font=title_font, bg='#f0f0f0', fg='#333')
        title.pack(pady=(10, 5))

        # Subtitle
        sub_font = font.Font(family="Arial", size=10)
        subtitle = tk.Label(frame, text="Loading...", font=sub_font, bg='#f0f0f0', fg='#666')
        subtitle.pack(pady=(0, 20))

        # Status label
        status_font = font.Font(family="Arial", size=9)
        status = tk.Label(frame, text="Initializing modules", font=status_font, bg='#f0f0f0', fg='#555', justify=tk.LEFT)
        status.pack(pady=10, padx=20, fill=tk.BOTH, expand=True)

        # Progress bar
        progress_frame = tk.Frame(frame, bg='#ddd', height=10, relief=tk.SUNKEN, bd=1)
        progress_frame.pack(pady=10, fill=tk.X)

        progress_bar = tk.Frame(progress_frame, bg='#4CAF50', height=10)
        progress_bar.pack(side=tk.LEFT, fill=tk.Y)

        splash.update()
        return splash, status, progress_bar, progress_frame
    except Exception as e:
        print(f"[ERROR] Could not create splash: {e}")
        return None, None, None, None

def update_status(splash, status, progress_bar, progress_frame, message, progress):
    """Update splash screen status."""
    try:
        if status:
            status.config(text=message)
        if progress_bar and progress_frame:
            width = progress_frame.winfo_width()
            if width > 1:
                progress_bar.config(width=max(1, int(width * progress / 100)))
        if splash:
            splash.update()
    except Exception:
        pass

def main():
    """Launch GUI if available, otherwise fall back to CLI."""
    splash = None
    status_label = None
    progress_bar = None
    progress_frame = None

    try:
        # Create splash screen
        print("[2/7] Creating splash screen...", flush=True)
        splash, status_label, progress_bar, progress_frame = create_splash_screen()

        # Load modules
        print("[3/7] Importing tkinter...", flush=True)
        update_status(splash, status_label, progress_bar, progress_frame, "Loading tkinter...", 15)
        import tkinter as tk

        print("[4/7] Importing PIL (Image processing)...", flush=True)
        update_status(splash, status_label, progress_bar, progress_frame, "Loading image libraries...", 30)
        from PIL import Image

        print("[5/7] Importing pytesseract (OCR)...", flush=True)
        update_status(splash, status_label, progress_bar, progress_frame, "Loading OCR engine...", 45)
        import pytesseract

        print("[6/7] Importing PII detector...", flush=True)
        update_status(splash, status_label, progress_bar, progress_frame, "Loading PII detector...", 60)
        from ui_app import PIIRemoverGUI

        print("[7/7] Launching GUI...", flush=True)
        update_status(splash, status_label, progress_bar, progress_frame, "Launching GUI...", 100)

        # Wait for splash to finish
        time.sleep(0.5)

        # Close splash and launch main window
        if splash:
            splash.destroy()

        print("\n✓ Startup complete! GUI window opened.\n")

        # Launch GUI
        root = tk.Tk()
        app = PIIRemoverGUI(root)
        root.mainloop()

    except ImportError as e:
        if splash:
            try:
                splash.destroy()
            except Exception:
                pass

        if 'tkinter' in str(e):
            print("\n" + "=" * 70)
            print("  PII Remover - CLI Mode")
            print("=" * 70)
            print("\n[ERROR] GUI requires tkinter module")
            print("Install with: python -m pip install tk")
            print("\nUsing CLI mode instead...\n")

            # Fall back to CLI
            from main import main as cli_main
            cli_main()
        else:
            raise
    except Exception as e:
        if splash:
            try:
                splash.destroy()
            except Exception:
                pass

        print(f"\n[ERROR] {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)

if __name__ == "__main__":
    main()
