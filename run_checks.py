"""Check companion syntax and the files shipped to CurseForge."""
import ctypes
import ctypes.util
from pathlib import Path
import re

root = Path(__file__).resolve().parent
lib = ctypes.CDLL(ctypes.util.find_library('lua5.4'))
lib.luaL_newstate.restype = ctypes.c_void_p
lib.luaL_loadfilex.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_char_p]
lib.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p]
lib.lua_tolstring.restype = ctypes.c_char_p
lib.lua_close.argtypes = [ctypes.c_void_p]
files = sorted(root.glob('*.lua')) + sorted((root / 'tests').glob('*.lua'))
for path in files:
    state = lib.luaL_newstate()
    try:
        if lib.luaL_loadfilex(state, str(path).encode(), None):
            raise SystemExit(lib.lua_tolstring(state, -1, None).decode())
    finally:
        lib.lua_close(state)

toc = (root / 'PartyQuestieForever.toc').read_text()
assert len(re.findall(r'^## Version: \S+$', toc, re.M)) == 1
assert '## Dependencies: SimplyPartyQuests, Questie' in toc
required = [line.strip() for line in toc.splitlines() if line.strip() and not line.startswith('#')]
required += ['Assets/Icon.tga', 'LICENSE', 'CHANGELOG.txt']
for name in required:
    assert (root / name).is_file(), 'Missing package file: ' + name
meta = (root / '.pkgmeta').read_text()
assert 'package-as: PartyQuestieForever' in meta
assert 'manual-changelog: CHANGELOG.txt' in meta
assert '    - party-quests-forever' in meta and '    - questie' in meta
assert not (root / 'Core.lua').exists(), 'Companion must not bundle the PQF engine'
print(f'PASS: {len(files)} Lua files compiled; companion dependencies and package files verified')
