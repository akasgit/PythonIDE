# PythonIDE

A simple Python editor for Class 9 and 10 students. It runs well on old school-lab
computers (3rd-gen Core i3, 2–4 GB RAM) and works offline. It needs only Python,
nothing else to install.

It comes in two versions:

- **Desktop app** (this page): a Windows installer for lab computers. It works
  offline.
- **[PythonIDE Online](web/README.md)**: the same editor on a website, with teacher
  and student accounts so students can save their programs and teachers can see
  them. Python runs in each student's browser. It's made for cPanel shared hosting.

## What it does for students

- **Run (F5).** Runs the program. When the program asks for input, the input box
  turns yellow and says *"Type here and press Enter"*.
- **Easy error messages.** Errors are explained in simple English **and Nepali**,
  with a tip on how to fix them. The wrong line turns red. Some examples:
  - missing `:` after `if` / `for`
  - writing `=` instead of `==`
  - a quote or bracket that is not closed
  - `Print` instead of `print`
  - joining text and a number (`"Age " + 15`)
  - forgetting `int(input())`
- **Step mode (F6 / F7).** Runs the program one line at a time. The line that runs
  next is yellow. The **Variables** panel shows every variable's value and type,
  and the ones that just changed turn green. *Auto* plays the steps by itself, and
  the slider sets the speed.
- **Variables panel.** After a normal run it shows the final values, so students
  see what their program did.
- **Examples menu.** 80 ready-made programs:
  - **Basics (33):** input/output, simple interest, if/elif, loops, factorial,
    prime, Fibonacci, strings, lists, functions and turtle drawing.
  - **Class 10 (47):** functions (QBASIC SUB/FUNCTION in Python), number programs
    (Armstrong, palindrome, perfect, HCF/LCM, binary), series and patterns
    (including the NEPAL pattern), string handling, lists/tuples/dictionaries,
    bubble sort, file handling with student records, and try/except.
- **Cheat sheet (F1).** A one-page Python reference.
- **Themes for any room.** In **View → Theme** (or press **F9**), choose:
  - **Light:** the normal look.
  - **Dark:** easy on the eyes in a dim room.
  - **Projector:** high contrast with big, bold code and bigger help text, so it
    stays readable when the projector washes out colours.

  **A+ / A-** (or Ctrl + mouse wheel) change the text size in any theme.
- **Turtle graphics.** Turtle programs work with Run, and the drawing window stays
  open until it is closed.

## Installing in a school lab

### Easy way: the installer (recommended)

1. Download **`PythonIDE-Setup-<version>.exe`** from the
   [Releases page](https://github.com/akasgit/PythonIDE/releases).
2. Copy it to each lab computer (a pen drive is fine; no internet is needed) and
   double-click it.
3. Click **Next → Install**. That is all.

The installer:
- checks whether the computer already has **Python 3.8 or newer** with Tkinter, and
  uses it if so;
- otherwise installs a Python that is included in the installer:
  - **Windows 10 / 11:** Python 3.12.10
  - **Windows 7 / 8:** Python 3.8.10, the last version that runs there

  Both are 32-bit, so they work on 32-bit and 64-bit Windows;
- installs PythonIDE and adds it to the Start menu and the desktop.

It needs an administrator account and **Windows 7 SP1 or newer**.

#### Windows 7 without Service Pack 1

If the installer says *"PythonIDE needs Windows 7 Service Pack 1"*, the computer has
the original Windows 7 from 2009. Python 3.8 cannot be installed there, so install
these free Microsoft updates first. Download them once and copy them to each
computer with a pen drive.

1. Check the computer: right-click **Computer** → **Properties**.
   - If *Service Pack 1* is not shown under the Windows edition, the computer needs SP1.
   - *System type* shows whether Windows is 32-bit (**X86**) or 64-bit (**X64**).
2. Open the [Microsoft Update Catalog](https://www.catalog.update.microsoft.com):
   - search for **KB976932** (Service Pack 1) and download the X86 or X64 file:
     about 540 MB (X86) or 900 MB (X64);
   - search for **KB3020369** and **KB3125574** and download the Windows 7 files of the
     same type. Python needs these too (see the next section).
3. Install SP1 first. It takes 30–60 minutes and restarts the computer, so keep a
   few GB of disk space free. Then install KB3020369, then KB3125574, and restart.
4. Run `PythonIDE-Setup` again.

#### Windows 7 with SP1: "Python could not be installed"

On Windows 7, Python needs update KB2533623. Microsoft no longer offers that update
(or its replacement KB3063858) for Windows 7. It is included in the **Windows 7
convenience rollup KB3125574**, which is still on the Microsoft Update Catalog. Setup
checks for these updates first. If they seem to be missing, setup explains what to
download and asks whether to continue. If Python's install still fails:

1. From the [Microsoft Update Catalog](https://www.catalog.update.microsoft.com),
   download the Windows 7 files of:
   - **KB3020369**, a small servicing update that must be installed first;
   - **KB3125574**, the convenience rollup: about 300 MB for X86, 500 MB for X64.

   Take X86 for 32-bit Windows, X64 for 64-bit.
2. Install KB3020369, then KB3125574, and restart.
3. Run `PythonIDE-Setup` again. It installs Python and fixes the PythonIDE shortcuts.

Until then the PythonIDE shortcut opens `Start PythonIDE.bat`, which says what is
missing. Python's own log of the failed install is in
`C:\ProgramData\PythonIDE\python-install.log`. Send that file if you need help.

The uninstaller (Control Panel → Programs) removes PythonIDE. Python stays
installed, because other programs may use it.

### Manual way

1. Install Python from <https://www.python.org/downloads/>:
   - **Windows 7:** use **Python 3.8.10**, the last version that supports Windows 7
     ([32-bit](https://www.python.org/ftp/python/3.8.10/python-3.8.10.exe) /
     [64-bit](https://www.python.org/ftp/python/3.8.10/python-3.8.10-amd64.exe)).
   - **Windows 10/11:** any Python 3.8 or newer.
   - During installation, tick **"Add Python to PATH"**. Keep the default options:
     they include *tcl/tk*, which PythonIDE needs.
2. Download this repository (*Code → Download ZIP*), unzip it, and double-click
   **`Start PythonIDE.bat`**.

**Ubuntu / Linux labs:** run `sudo apt install python3-tk` once, then run `./start.sh`.

## Where programs are saved

Programs are saved in **Documents\PythonIDE Programs** by default. Settings (text
size, error-help language) are stored in a `.pythonide` folder in the user's home
folder.

## For teachers: adding your own examples

Put `.py` files in the **`examples`** folder of PythonIDE. With the installer, that
is `C:\Program Files (x86)\PythonIDE\examples` (Start menu → PythonIDE → *Teacher
examples folder*); with the manual install, make a folder named `examples` next to
`start.pyw`. They appear
under **Examples → My examples (from teacher)**. In file names, `_` is shown as a
space: `class9_area_of_triangle.py` appears as *class9 area of triangle*.

The error-help language can be set to English, Nepali or both from the **View** menu.

## Keyboard shortcuts

| Key | Action |
| --- | --- |
| F5 | Run |
| Shift+F5 | Stop |
| F6 | Start step mode |
| F7 | Next step |
| F8 | Run to the end (in step mode) |
| F1 | Cheat sheet |
| Ctrl+S / Ctrl+O / Ctrl+N | Save / Open / New |
| Ctrl+/ | Comment or uncomment lines |
| Tab / Shift+Tab | Indent / un-indent (also works on selected lines) |
| Ctrl + / Ctrl − | Bigger / smaller text |
| F9 | Next colour theme (Light / Dark / Projector) |

## For developers

- Only the Python standard library (Tkinter) is used. The code is kept compatible
  with **Python 3.8**.
- `pythonide/runner.py` runs programs in a separate Python process, so a crash or an
  endless loop never freezes the editor.
- `pythonide/stepper.py` runs step mode using `sys.settrace`.
- `pythonide/errors.py` contains the friendly error explanations. To improve a
  message or the Nepali text, edit it there.
- `pythonide/examples.py` and `pythonide/examples_class10.py` hold the built-in
  examples.
- `pythonide/themes.py` holds the colour themes.

- `installer/PythonIDE.iss` is the Inno Setup script for the Windows installer.
  GitHub Actions (`.github/workflows/build-installer.yml`) tests the app on Windows
  with Python 3.8, builds the installer, installs it on a clean machine and checks
  that PythonIDE starts. Publishing a release on GitHub (with a tag such as
  `v1.0.0`) builds the installer and attaches it to the release automatically.

Run the tests:

```bash
python -m unittest discover -s tests
```
