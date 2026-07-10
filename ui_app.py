"""PII Remover GUI - Professional Desktop Application"""

import tkinter as tk
from tkinter import ttk, filedialog, messagebox, scrolledtext
from pathlib import Path
import threading
import chardet  # For encoding detection
from pii.detector import PIIDetector, PIIType
from pii.remover import PIIRemover, MaskingStrategy


class PIIRemoverGUI:
    """Professional GUI for PII Remover application."""
    
    def __init__(self, root):
        """Initialize the GUI."""
        self.root = root
        self.root.title("PII Remover - Detect & Remove Sensitive Information")
        self.root.geometry("1000x700")
        self.root.resizable(True, True)
        
        # Initialize detection/removal engines
        self.detector = PIIDetector()
        self.remover = None
        self.current_file = None
        self.current_content = ""
        self.current_findings = {}
        
        # Configure style
        self.setup_style()
        
        # Create UI
        self.create_widgets()
        
    def setup_style(self):
        """Configure application style."""
        style = ttk.Style()
        style.theme_use('clam')
        
        # Configure colors
        bg_color = '#f0f0f0'
        self.root.configure(bg=bg_color)
        
    def create_widgets(self):
        """Create all UI widgets."""
        # Main container
        main_frame = ttk.Frame(self.root, padding="10")
        main_frame.grid(row=0, column=0, sticky=(tk.W, tk.E, tk.N, tk.S))
        
        # Configure grid weights
        self.root.columnconfigure(0, weight=1)
        self.root.rowconfigure(0, weight=1)
        main_frame.columnconfigure(1, weight=1)
        main_frame.rowconfigure(2, weight=1)
        
        # ===== FILE SELECTION SECTION =====
        file_frame = ttk.LabelFrame(main_frame, text="📁 File Selection", padding="10")
        file_frame.grid(row=0, column=0, columnspan=2, sticky=(tk.W, tk.E), pady=(0, 10))
        file_frame.columnconfigure(1, weight=1)
        
        ttk.Button(
            file_frame, text="📂 Open File", command=self.open_file
        ).grid(row=0, column=0, padx=5)
        
        self.file_label = ttk.Label(file_frame, text="No file selected", foreground="gray")
        self.file_label.grid(row=0, column=1, sticky=tk.W, padx=10)
        
        # ===== CONTROL PANEL =====
        control_frame = ttk.LabelFrame(main_frame, text="⚙️  Controls", padding="10")
        control_frame.grid(row=1, column=0, columnspan=2, sticky=(tk.W, tk.E), pady=(0, 10))
        control_frame.columnconfigure(2, weight=1)
        
        # Strategy selection
        ttk.Label(control_frame, text="Masking Strategy:").grid(row=0, column=0, padx=5)
        self.strategy_var = tk.StringVar(value="asterisk")
        strategy_combo = ttk.Combobox(
            control_frame, textvariable=self.strategy_var,
            values=["asterisk", "hash", "partial"], state="readonly", width=15
        )
        strategy_combo.grid(row=0, column=1, padx=5)
        
        # Buttons
        ttk.Button(
            control_frame, text="🔍 Detect PII", command=self.detect_pii
        ).grid(row=0, column=3, padx=5)
        
        ttk.Button(
            control_frame, text="✂️  Remove PII", command=self.remove_pii
        ).grid(row=0, column=4, padx=5)
        
        ttk.Button(
            control_frame, text="💾 Save", command=self.save_file
        ).grid(row=0, column=5, padx=5)
        
        ttk.Button(
            control_frame, text="🗑️  Clear", command=self.clear_all
        ).grid(row=0, column=6, padx=5)
        
        # ===== MAIN CONTENT AREA =====
        content_frame = ttk.PanedWindow(main_frame, orient=tk.HORIZONTAL)
        content_frame.grid(row=2, column=0, columnspan=2, sticky=(tk.W, tk.E, tk.N, tk.S), pady=(0, 10))
        main_frame.rowconfigure(2, weight=1)
        
        # Left panel: Content display
        left_frame = ttk.LabelFrame(content_frame, text="📄 Content", padding="5")
        self.content_text = scrolledtext.ScrolledText(
            left_frame, wrap=tk.WORD, font=("Consolas", 9), height=20, width=50
        )
        self.content_text.pack(side=tk.LEFT, fill=tk.BOTH, expand=True)
        content_frame.add(left_frame, weight=2)
        
        # Right panel: PII findings
        right_frame = ttk.LabelFrame(content_frame, text="🔴 PII Findings", padding="5")
        
        # Summary stats
        self.summary_text = tk.Text(right_frame, height=6, width=35, font=("Consolas", 9), bg="#f5f5f5")
        self.summary_text.pack(side=tk.TOP, fill=tk.X, padx=5, pady=5)
        
        # Detailed findings
        ttk.Label(right_frame, text="Detected PII:").pack(anchor=tk.W, padx=5, pady=(10, 5))
        self.findings_text = scrolledtext.ScrolledText(
            right_frame, wrap=tk.WORD, font=("Consolas", 8), height=30, width=35
        )
        self.findings_text.pack(side=tk.LEFT, fill=tk.BOTH, expand=True, padx=5)
        content_frame.add(right_frame, weight=1)
        
        # ===== STATUS BAR =====
        status_frame = ttk.Frame(main_frame)
        status_frame.grid(row=3, column=0, columnspan=2, sticky=(tk.W, tk.E))
        
        self.status_var = tk.StringVar(value="Ready")
        status_label = ttk.Label(status_frame, textvariable=self.status_var, relief=tk.SUNKEN)
        status_label.pack(side=tk.LEFT, fill=tk.X, expand=True)
        
    def open_file(self):
        """Open and load a file (text or image)."""
        filetypes = [
            ("All Supported", "*.txt;*.png;*.jpg;*.jpeg;*.bmp;*.tiff;*.gif"),
            ("Text files", "*.txt"),
            ("Image files", "*.png;*.jpg;*.jpeg;*.bmp;*.tiff;*.gif"),
            ("All files", "*.*")
        ]
        filename = filedialog.askopenfilename(
            title="Open File",
            filetypes=filetypes,
            initialdir=str(Path.home() / "Documents")
        )
        
        if filename:
            try:
                file_path = Path(filename)
                file_ext = file_path.suffix.lower()
                
                # Check if it's an image file
                image_exts = {'.png', '.jpg', '.jpeg', '.bmp', '.tiff', '.gif'}
                if file_ext in image_exts:
                    self._load_image_file(filename)
                else:
                    self._load_text_file(filename)
                    
            except Exception as e:
                messagebox.showerror("Error", f"Failed to open file: {str(e)}")
                self.status_var.set("Error loading file")
    
    def _load_text_file(self, filename):
        """Load a text file with encoding detection."""
        file_path = Path(filename)
        content = None
        encoding_used = 'utf-8'
        
        # Read raw bytes for encoding detection
        with open(filename, 'rb') as f:
            raw_data = f.read()
        
        # Try encoding detection
        try:
            detection = chardet.detect(raw_data)
            if detection and detection.get('encoding'):
                encoding_used = detection['encoding']
                content = raw_data.decode(encoding_used)
            else:
                # Fallback chain: utf-8 → latin-1 → cp1252
                for enc in ['utf-8', 'latin-1', 'cp1252', 'iso-8859-1']:
                    try:
                        content = raw_data.decode(enc)
                        encoding_used = enc
                        break
                    except (UnicodeDecodeError, LookupError):
                        continue
                
                if content is None:
                    raise UnicodeDecodeError('unknown', raw_data, 0, len(raw_data), 
                                            "Unable to decode file with any standard encoding")
        except Exception as e:
            raise ValueError(f"Encoding detection failed: {str(e)}")
        
        # Update GUI
        self.current_content = content
        self.current_file = filename
        self.file_label.config(text=f"📄 {file_path.name} ({encoding_used})")
        self.content_text.config(state=tk.NORMAL)
        self.content_text.delete(1.0, tk.END)
        self.content_text.insert(1.0, self.current_content)
        self.status_var.set(f"Loaded: {file_path.name} ({encoding_used})")
        self.findings_text.config(state=tk.NORMAL)
        self.findings_text.delete(1.0, tk.END)
        self.summary_text.config(state=tk.NORMAL)
        self.summary_text.delete(1.0, tk.END)
    
    def _load_image_file(self, filename):
        """Load an image file and extract text via OCR."""
        file_path = Path(filename)
        self.status_var.set(f"Loading image: {file_path.name}...")
        self.root.update()
        
        try:
            # Extract text from image using OCR
            extracted_text = self.detector.extract_text_from_image(filename)
            
            if not extracted_text or extracted_text.strip() == "":
                messagebox.showwarning("No Text Found", 
                    "No text could be extracted from this image.\n"
                    "The image may be empty or not contain readable text.")
                self.status_var.set("No text extracted from image")
                return
            
            self.current_content = extracted_text
            self.current_file = filename
            self.file_label.config(text=f"🖼️  {file_path.name} (OCR Extracted)")
            self.content_text.config(state=tk.NORMAL)
            self.content_text.delete(1.0, tk.END)
            self.content_text.insert(1.0, self.current_content)
            self.status_var.set(f"Image loaded & OCR complete: {file_path.name}")
            self.findings_text.config(state=tk.NORMAL)
            self.findings_text.delete(1.0, tk.END)
            self.summary_text.config(state=tk.NORMAL)
            self.summary_text.delete(1.0, tk.END)
            
        except Exception as e:
            messagebox.showerror("OCR Error", 
                f"Failed to extract text from image:\n{str(e)}\n\n"
                "Make sure Tesseract OCR is properly installed.")
            self.status_var.set("Image OCR failed")

    
    def detect_pii(self):
        """Detect PII in content."""
        if not self.current_content:
            messagebox.showwarning("Warning", "No content to analyze. Please open a file first.")
            return
        
        self.status_var.set("Detecting PII...")
        self.root.update()
        
        try:
            # Run detection
            self.current_findings = self.detector.detect(self.current_content)
            
            # Update summary
            summary = self.detector.get_pii_summary(self.current_content)
            self.summary_text.delete(1.0, tk.END)
            self.summary_text.insert(1.0, "📊 PII SUMMARY\n" + "="*30 + "\n\n")
            for pii_type, count in sorted(summary.items()):
                self.summary_text.insert(tk.END, f"• {pii_type.upper()}: {count}\n")
            self.summary_text.insert(tk.END, f"\n{'='*30}\nTotal: {sum(summary.values())} items")
            self.summary_text.config(state=tk.DISABLED)
            
            # Update findings
            self.findings_text.config(state=tk.NORMAL)
            self.findings_text.delete(1.0, tk.END)
            self.findings_text.insert(1.0, "🔴 DETECTED PII\n" + "="*35 + "\n\n")
            
            for pii_type, findings in self.current_findings.items():
                self.findings_text.insert(tk.END, f"\n{pii_type.value.upper()}:\n")
                for i, finding in enumerate(findings, 1):
                    text_preview = finding['text'][:25]
                    self.findings_text.insert(tk.END, f"  {i}. {text_preview}\n")
                    self.findings_text.insert(tk.END, f"     Pos: {finding['start']}-{finding['end']}\n")
            
            self.findings_text.config(state=tk.DISABLED)
            
            total = sum(len(v) for v in self.current_findings.values())
            self.status_var.set(f"✅ Detection complete: {total} PII items found")
            
        except Exception as e:
            messagebox.showerror("Error", f"Detection failed: {e}")
            self.status_var.set("Error during detection")
    
    def remove_pii(self):
        """Remove detected PII from content."""
        if not self.current_findings:
            messagebox.showwarning("Warning", "No PII detected yet. Run 'Detect PII' first.")
            return
        
        self.status_var.set("Removing PII...")
        self.root.update()
        
        try:
            strategy = MaskingStrategy(self.strategy_var.get())
            self.remover = PIIRemover(strategy=strategy)
            
            cleaned_content = self.remover.remove(self.current_content, self.current_findings)
            self.current_content = cleaned_content
            
            # Update display
            self.content_text.delete(1.0, tk.END)
            self.content_text.insert(1.0, cleaned_content)
            
            total = sum(len(v) for v in self.current_findings.values())
            self.status_var.set(f"✅ Removed {total} PII items using {self.strategy_var.get()} strategy")
            
        except Exception as e:
            messagebox.showerror("Error", f"Removal failed: {e}")
            self.status_var.set("Error during removal")
    
    def save_file(self):
        """Save cleaned content to file."""
        if not self.current_content:
            messagebox.showwarning("Warning", "No content to save.")
            return
        
        filename = filedialog.asksaveasfilename(
            title="Save File",
            defaultextension=".txt",
            filetypes=[("Text files", "*.txt"), ("All files", "*.*")],
            initialfile="output.txt"
        )
        
        if filename:
            try:
                with open(filename, 'w', encoding='utf-8') as f:
                    f.write(self.current_content)
                messagebox.showinfo("Success", f"File saved: {Path(filename).name}")
                self.status_var.set(f"Saved: {Path(filename).name}")
            except Exception as e:
                messagebox.showerror("Error", f"Failed to save file: {e}")
                self.status_var.set("Error saving file")
    
    def clear_all(self):
        """Clear all content and findings."""
        if messagebox.askyesno("Confirm", "Clear all content and start over?"):
            self.current_content = ""
            self.current_file = None
            self.current_findings = {}
            self.content_text.delete(1.0, tk.END)
            self.findings_text.config(state=tk.NORMAL)
            self.findings_text.delete(1.0, tk.END)
            self.findings_text.config(state=tk.DISABLED)
            self.summary_text.config(state=tk.NORMAL)
            self.summary_text.delete(1.0, tk.END)
            self.summary_text.config(state=tk.DISABLED)
            self.file_label.config(text="No file selected")
            self.status_var.set("Ready")


def main():
    """Main entry point for GUI application."""
    root = tk.Tk()
    app = PIIRemoverGUI(root)
    root.mainloop()


if __name__ == "__main__":
    main()
