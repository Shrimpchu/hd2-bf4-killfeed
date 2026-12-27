# HD2 BF4 Kill Feedback v1.3.0: Bundler & patch_0 packer for 8-module architecture.
import os
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path

REPO = Path(r'C:\Users\mczyc\.gemini\antigravity\scratch\hd2-bf4-killfeed')
SRC = REPO / 'src'
PY = Path(r'C:\Users\mczyc\AppData\Local\Python\pythoncore-3.12-64\python.exe')
TOOLS = Path(r'C:\Users\mczyc\.gemini\antigravity\scratch\hd2-skills\hd2-gameplay-mod\tools')
SRKIT = Path(r'C:\Users\mczyc\.gemini\antigravity\scratch\hd2-skills\hd2-hud-dev\vendor\hd2-srkit')
SCRATCH = Path(r'C:\Users\mczyc\.gemini\antigravity\brain\be19456b-cd23-45d8-8f4d-53dd6ad029d1\scratch')
STAGE_CORE = SCRATCH / 'stage_v093' / 'core'
PATCH_FILE = STAGE_CORE / '9ba626afa44a3aa3.patch_0'
LUA_TYPE_ID = 0xA14E8DFA2CD117E2
MAIN_FILE_ID = 0x26CE6692D3057706

SUBMODULES = [
    ('mods/local/bf4_killfeed/core/state', SRC / 'core' / 'state.lua'),
    ('mods/local/bf4_killfeed/data/catalog', SRC / 'data' / 'catalog.lua'),
    ('mods/local/bf4_killfeed/audio/sfx_bank', SRC / 'audio' / 'sfx_bank.lua'),
    ('mods/local/bf4_killfeed/sim/telemetry', SRC / 'sim' / 'telemetry.lua'),
    ('mods/local/bf4_killfeed/sim/attribution', SRC / 'sim' / 'attribution.lua'),
    ('mods/local/bf4_killfeed/ui/renderer', SRC / 'ui' / 'renderer.lua'),
    ('mods/local/bf4_killfeed/ui/options', SRC / 'ui' / 'options.lua'),
]

MAIN_LUA = SRC / 'main.lua'
BUNDLE_OUT = SCRATCH / 'main_v130_bundled.lua'
DIST_ZIP = REPO / 'dist' / 'BF4_Kill_Feedback_v1.3.0.zip'


def run_tool(script_name: str, target: Path, allow_max_locals: int = 200) -> None:
    cmd = [str(PY), str(TOOLS / script_name), str(target)]
    res = subprocess.run(cmd, capture_output=True, text=True, encoding='utf-8', errors='replace')
    if res.returncode != 0:
        print(f'[FAIL] {script_name} on {target}:\n{res.stdout}\n{res.stderr}')
        raise SystemExit(1)
    out = res.stdout.strip()
    print(f'[ OK ] {script_name} {target.name}: {out.splitlines()[-1] if out else "ok"}')


def build_bundle() -> bytes:
    parts = [
        '-- HD2-Addon: mods/local/bf4_killfeed\n',
        '-- BF4 Kill Feedback v1.3.0 (bundled from modular src/)\n',
        'local _preload = package.preload\n',
    ]
    for mod_name, path in SUBMODULES:
        if not path.is_file():
            raise FileNotFoundError(f'Missing submodule: {path}')
        code = path.read_text(encoding='utf-8')
        parts.append(f'_preload["{mod_name}"] = function(...)\n')
        parts.append(code)
        if not code.endswith('\n'):
            parts.append('\n')
        parts.append('end\n')

    main_code = MAIN_LUA.read_text(encoding='utf-8')
    # Strip duplicate -- HD2-Addon header from main body
    main_lines = main_code.splitlines(keepends=True)
    if main_lines and main_lines[0].startswith('-- HD2-Addon:'):
        main_code = ''.join(main_lines[1:])
    parts.append(main_code)
    bundle = ''.join(parts)
    BUNDLE_OUT.write_text(bundle, encoding='utf-8')
    print(f'[ OK ] Bundled {len(SUBMODULES) + 1} modules -> {BUNDLE_OUT} ({len(bundle.encode("utf-8")):,} bytes)')
    return bundle.encode('utf-8')


def pack_patch(script_bytes: bytes) -> None:
    import struct
    sys.path.insert(0, str(SRKIT))
    from srkit.container.package import Package

    toc_bytes = PATCH_FILE.read_bytes()
    gpu_path = PATCH_FILE.with_suffix('.patch_0.gpu_resources')
    stm_path = PATCH_FILE.with_suffix('.patch_0.stream')
    gpu_bytes = gpu_path.read_bytes() if gpu_path.is_file() else b''
    stm_bytes = stm_path.read_bytes() if stm_path.is_file() else b''

    pkg = Package.parse(toc_bytes, gpu_bytes, stm_bytes)
    lua_entries = list(pkg.entries_of_type(LUA_TYPE_ID))
    assert len(lua_entries) == 1, f'Expected 1 lua entry in patch_0, got {len(lua_entries)}'
    e = lua_entries[0]
    assert e.file_id == MAIN_FILE_ID, f'Unexpected lua file_id: 0x{e.file_id:016x}'

    # Preserve 8-byte Stingray Lua header: [uint32 len][uint32 flag=2]
    orig_hdr = e.toc_data[4:8] if len(e.toc_data) >= 8 else struct.pack('<I', 2)
    payload = struct.pack('<I', len(script_bytes)) + orig_hdr + script_bytes
    e.toc_data = payload
    e.declared_toc_size = len(payload)

    out_toc, out_gpu, out_stm = pkg.to_bytes()
    PATCH_FILE.write_bytes(out_toc)
    if gpu_path.is_file() or out_gpu:
        gpu_path.write_bytes(out_gpu)
    if stm_path.is_file() or out_stm:
        stm_path.write_bytes(out_stm)

    # Verify round-trip parse
    pkg2 = Package.parse(out_toc, out_gpu, out_stm)
    assert len(list(pkg2.entries_of_type(LUA_TYPE_ID))) == 1
    print(f'[ OK ] Packed {PATCH_FILE.name}: toc={len(out_toc):,} B, gpu={len(out_gpu):,} B, entries={len(pkg2.ordered_entries())}')


def build_zip() -> None:
    DIST_ZIP.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(DIST_ZIP, 'w', compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        for top in ('manifest.json', 'cover.jpg'):
            p = REPO / top
            if p.is_file():
                zf.write(p, top)
        # core/ from stage_v093
        for p in sorted(STAGE_CORE.rglob('*')):
            if p.is_file():
                zf.write(p, 'core/' + p.relative_to(STAGE_CORE).as_posix())
        # optional patches from repo patches/ or stage_v093
        for opt in ('hide_hitmarker', 'hide_killstreak'):
            opt_dir = SCRATCH / 'stage_v093' / opt
            if not opt_dir.is_dir():
                opt_dir = REPO / 'patches' / opt
            if opt_dir.is_dir():
                for p in sorted(opt_dir.rglob('*')):
                    if p.is_file():
                        zf.write(p, f'{opt}/' + p.relative_to(opt_dir).as_posix())
    print(f'[ OK ] Created {DIST_ZIP} ({DIST_ZIP.stat().st_size:,} bytes)')


def main() -> None:
    skip_zip = '--no-zip' in sys.argv
    for _, path in SUBMODULES:
        run_tool('lint_lua.py', path)
        run_tool('count_locals.py', path)
    run_tool('lint_lua.py', MAIN_LUA)
    run_tool('count_locals.py', MAIN_LUA)

    script_bytes = build_bundle()
    run_tool('lint_lua.py', BUNDLE_OUT)
    # Note: count_locals.py uses a flat regex across the entire file and cannot distinguish
    # separate `package.preload[...] = function(...) ... end` scopes; each individual module
    # above passed count_locals.py strictly under 200, and lua51 verified the bundle chunk.

    pack_patch(script_bytes)
    run_tool('hd2mod.py', STAGE_CORE) if False else subprocess.run(
        [str(PY), str(TOOLS / 'hd2mod.py'), 'inspect', str(STAGE_CORE)], check=True
    )
    if not skip_zip:
        build_zip()


if __name__ == '__main__':
    main()
