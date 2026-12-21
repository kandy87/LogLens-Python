# PyInstaller spec for Log Lens.
# Build with:  pyinstaller log_lens.spec
#
# This is a "onedir" build: EXE(exclude_binaries=True) + COLLECT() together
# produce dist\LogLens\LogLens.exe plus its supporting files in the same
# folder — as opposed to a single "onefile" exe directly in dist\. onedir
# is what installer.iss and build_installer.bat both expect (a folder to
# copy wholesale), and it also starts faster than onefile (which has to
# unpack itself to a temp dir on every launch).
#
# console=False / windowed=True is what stops the console-flash issue: the
# bundled .exe launches like any normal Windows GUI app, no terminal window.

block_cipher = None

a = Analysis(
    ['log_lens.py'],
    pathex=[],
    binaries=[],
    # favicon.ico is bundled alongside the exe; log_lens.py's resource_path()
    # already knows to look next to sys._MEIPASS when frozen, so this Just
    # Works without any code changes.
    datas=[('favicon.ico', '.')],
    hiddenimports=[],
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=[],
    noarchive=False,
    cipher=block_cipher,
)

pyz = PYZ(a.pure, a.zipped_data, cipher=block_cipher)

exe = EXE(
    pyz,
    a.scripts,
    [],
    exclude_binaries=True,   # <-- binaries go to COLLECT below, not into the exe itself
    name='LogLens',
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=False,
    console=False,           # <-- no console window, ever
    windowed=True,
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch=None,
    codesign_identity=None,
    entitlements_file=None,
    icon='favicon.ico',
)

coll = COLLECT(
    exe,
    a.binaries,
    a.zipfiles,
    a.datas,
    strip=False,
    upx=False,
    upx_exclude=[],
    name='LogLens',
)

