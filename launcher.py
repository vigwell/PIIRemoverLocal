"""Hybrid launcher for PII Remover - GUI with CLI fallback."""

import sys
import os

def main():
    """Launch GUI if available, otherwise fall back to CLI."""
    try:
        # Try to import tkinter
        import tkinter as tk
        from ui_app import PIIRemoverGUI

        # Launch GUI
        root = tk.Tk()
        app = PIIRemoverGUI(root)
        root.mainloop()

    except ImportError as e:
        if 'tkinter' in str(e):
            print("=" * 60)
            print("PII Remover - CLI Mode")
            print("=" * 60)
            print("\nNote: GUI requires tkinter module")
            print("Install with: python -m pip install tk")
            print("\nUsing CLI mode instead...\n")

            # Fall back to CLI
            from main import main as cli_main
            cli_main()
        else:
            raise
    except Exception as e:
        print(f"Error: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main()
