#!/usr/bin/env python3
"""Build the chunked Nameless Admin distribution.

The original files are one large lexical scope.  This builder keeps their
execution order, turns declarations at that scope's top level into shared
environment fields, and cuts only at complete top-level statements.  Each
chunk can therefore be compiled independently without losing the names that
the next chunk needs.
"""

from __future__ import annotations

import re
import shutil
import argparse
import hashlib
import zlib
from dataclasses import dataclass
from pathlib import Path
try:
    from .source_notices import stamped
except ImportError:
    from source_notices import stamped


ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "NA-split"
COMMON = OUT / "common"
IDENTIFIER_RE = re.compile(r"[A-Za-z_][A-Za-z0-9_]*")


@dataclass(frozen=True)
class Token:
    value: str
    line: int
    column: int


def _long_bracket_end(text: str, start: int) -> int | None:
    match = re.match(r"\[(=*)\[", text[start:])
    if not match:
        return None
    close = "]" + match.group(1) + "]"
    end = text.find(close, start + len(match.group(0)))
    return len(text) if end < 0 else end + len(close)


def tokenize(lines: list[str]) -> list[Token]:
    """Tokenize enough Lua/Luau syntax to find lexical block boundaries."""

    tokens: list[Token] = []
    source = "\n".join(lines) + "\n"
    i = 0
    line = 1
    column = 1
    length = len(source)

    def advance(fragment: str) -> None:
        nonlocal line, column
        newlines = fragment.count("\n")
        if newlines:
            line += newlines
            column = len(fragment.rsplit("\n", 1)[1]) + 1
        else:
            column += len(fragment)

    while i < length:
        char = source[i]
        if char.isspace():
            advance(char)
            i += 1
            continue

        if source.startswith("--", i):
            long_end = _long_bracket_end(source, i + 2)
            if long_end is not None:
                fragment = source[i:long_end]
                advance(fragment)
                i = long_end
                continue
            end = source.find("\n", i)
            end = length if end < 0 else end
            fragment = source[i:end]
            advance(fragment)
            i = end
            continue

        if char in "'\"`":
            quote = char
            start_line, start_column = line, column
            j = i + 1
            escaped = False
            while j < length:
                current = source[j]
                if escaped:
                    escaped = False
                elif current == "\\":
                    escaped = True
                elif current == quote:
                    j += 1
                    break
                j += 1
            fragment = source[i:j]
            tokens.append(Token("<string>", start_line, start_column))
            advance(fragment)
            i = j
            continue

        long_end = _long_bracket_end(source, i) if char == "[" else None
        if long_end is not None:
            fragment = source[i:long_end]
            tokens.append(Token("<string>", line, column))
            advance(fragment)
            i = long_end
            continue

        identifier = IDENTIFIER_RE.match(source, i)
        if identifier:
            value = identifier.group(0)
            tokens.append(Token(value, line, column))
            advance(value)
            i += len(value)
            continue

        # Multi-character operators matter only for delimiter scanning, but
        # consuming them as one token keeps columns useful in diagnostics.
        operator = next(
            (candidate for candidate in ("...", "::", "+=", "-=", "*=", "/=", "..", "==", "~=", "<=", ">=", "->")
             if source.startswith(candidate, i)),
            None,
        )
        fragment = operator or char
        tokens.append(Token(fragment, line, column))
        advance(fragment)
        i += len(fragment)

    return tokens


def line_depths(lines: list[str]) -> tuple[dict[int, int], set[int]]:
    """Return block depth at each line and lines safe for a chunk boundary."""

    tokens = tokenize(lines)
    by_line: dict[int, list[str]] = {}
    for token in tokens:
        by_line.setdefault(token.line, []).append(token.value)

    depths: dict[int, int] = {}
    safe: set[int] = set()
    depth = 0
    paren = bracket = brace = 0
    pending_loop_do = 0
    last_token = None

    for line_number in range(1, len(lines) + 1):
        depths[line_number] = depth
        for value in by_line.get(line_number, []):
            if value in {"(", "[", "{"}:
                if value == "(":
                    paren += 1
                elif value == "[":
                    bracket += 1
                else:
                    brace += 1
            elif value in {")",
                "]",
                "}",
            }:
                if value == ")":
                    paren = max(0, paren - 1)
                elif value == "]":
                    bracket = max(0, bracket - 1)
                else:
                    brace = max(0, brace - 1)
            elif value == "function":
                depth += 1
            elif value in {"if", "for", "while"}:
                depth += 1
                if value in {"for", "while"}:
                    pending_loop_do += 1
            elif value == "do":
                if pending_loop_do:
                    pending_loop_do -= 1
                else:
                    depth += 1
            elif value == "repeat":
                depth += 1
            elif value == "end":
                depth = max(0, depth - 1)
            elif value == "until":
                depth = max(0, depth - 1)
            last_token = value

        if depth == 0 and paren == 0 and bracket == 0 and brace == 0:
            safe.add(line_number)

    if depth != 0:
        raise ValueError(f"unbalanced Lua blocks after line {len(lines)} (depth {depth})")
    return depths, safe


def transform_shared_declarations(lines: list[str], depths: dict[int, int]) -> list[str]:
    """Make root-scope declarations visible to independently loaded chunks."""

    result = list(lines)
    unsupported: list[tuple[int, str]] = []
    declaration = re.compile(r"^(?P<indent>\s*)(?P<keyword>local|const)\s+(?P<rest>.*)$")

    for index, original in enumerate(lines, start=1):
        if depths.get(index) != 0:
            continue
        match = declaration.match(original)
        if not match:
            continue

        rest = match.group("rest")
        indent = match.group("indent")
        if rest.startswith("function "):
            result[index - 1] = indent + rest
            continue

        # A declaration with an initializer can become an ordinary assignment.
        # The source uses simple identifier lists at this scope.
        if "=" in rest:
            result[index - 1] = indent + rest
            continue

        names = rest.rstrip().rstrip(";")
        if re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*(?:\s*,\s*[A-Za-z_][A-Za-z0-9_]*)*", names):
            count = len([name for name in names.split(",") if name.strip()])
            result[index - 1] = indent + names + " = " + ", ".join(["nil"] * count)
        else:
            unsupported.append((index, original))

    if unsupported:
        details = "\n".join(f"  line {line}: {text}" for line, text in unsupported[:12])
        raise ValueError("unsupported root declaration(s):\n" + details)
    return result


def find_body(lines: list[str]) -> list[str]:
    start = next((i for i, line in enumerate(lines) if line.strip() == "}, function()"), None)
    if start is None:
        raise ValueError("could not find the NACaller body start")

    end = None
    for i in range(start + 1, len(lines)):
        if lines[i].strip() != "end))":
            continue
        next_code = next((line.strip() for line in lines[i + 1:] if line.strip()), "")
        if next_code.startswith("if not __NARootResult"):
            end = i
            break
    if end is None:
        raise ValueError("could not find the NACaller body end")
    return lines[start + 1:end]


def split_body(body: list[str], target_lines: int = 6000) -> list[list[str]]:
    for index, line in enumerate(body):
        if line.strip() != "const function naAlreadyLoaded()":
            continue
        end = next(
            (candidate for candidate in range(index + 1, len(body)) if body[candidate].strip() == "return false"),
            None,
        )
        if end is not None:
            body[end:end] = [
                '\tif _na_boot.hostEnv and (_na_boot.hostEnv.ltseverydayyou_NA or _na_boot.hostEnv.NA_LOADED) then',
                '\t\treturn true',
                '\tend',
            ]
        break
    depths, safe = line_depths(body)
    body = transform_shared_declarations(body, depths)
    # Recalculate line metadata is unnecessary: transformation preserves lines.
    chunks: list[list[str]] = []
    start = 0
    while start < len(body):
        desired = min(len(body), start + target_lines)
        candidates = [line for line in safe if start < line <= desired]
        if not candidates:
            candidates = [line for line in safe if line > desired]
        if not candidates:
            raise ValueError(f"no safe split point after body line {desired}")
        end = max(candidates) if max(candidates) <= desired else min(candidates)
        chunks.append(body[start:end])
        start = end
    return chunks


def _git_blob_sha(data: bytes) -> str:
    header = f"blob {len(data)}\0".encode("ascii")
    return hashlib.sha1(header + data).hexdigest()


def render_manifest(parts: list[tuple[str, bytes]], loader_version: str, deferred: bytes | None = None) -> bytes:
    digest = hashlib.sha256(b"adler32-v1\0")
    fingerprints: dict[str, str] = {}
    entries = parts + ([("deferred.lua", deferred)] if deferred is not None else [])
    for name, data in entries:
        digest.update(f"{name}\0".encode("utf-8"))
        digest.update(data)
        fingerprints[name] = _git_blob_sha(data)
    manifest = [
        "local meta = {",
        f'\tversion = "{digest.hexdigest()[:16]}";',
        f"\tcount = {len(parts)};",
        '\tdirectory = "common";',
        f'\tloader_version = "{loader_version}";',
        "\tparts = {",
    ]
    for name, fingerprint in fingerprints.items():
        manifest.append(f'\t\t["{name}"] = "{fingerprint}";')
    manifest.extend(["\t};", "\tintegrity = {"])
    for name, data in entries:
        manifest.append(f'\t\t["{name}"] = {{{len(data)}, {zlib.adler32(data)}}};')
    manifest.extend(["\t};", "}", "", "return meta", ""])
    return stamped("\r\n".join(manifest).encode("utf-8"))


def write_manifest(parts: list[tuple[str, bytes]], loader_version: str) -> None:
    from build_deferred_na import build
    deferred = build()["data"]
    (COMMON / "manifest.lua").write_bytes(render_manifest(parts, loader_version, deferred))


def loader_digest() -> str:
    digest = hashlib.sha256()
    for name in ("Source.lua", "NA testing.lua"):
        digest.update(name.encode("utf-8"))
        digest.update(b"\0")
        digest.update((ROOT / name).read_bytes())
    return "loader-" + digest.hexdigest()[:16]


def render_command_register(source: str) -> bytes:
    if not source.startswith("cmd.register = function("):
        raise ValueError("expected the cmd.register implementation")
    lines = source.splitlines()
    tokens = tokenize(lines)
    locals_ = (
        "def name aliases info callback needsArgs keys seen autoSuffix primary "
        "renamed i alias final changed key meta data target"
    ).split()
    glyphs = str.maketrans("01", "lI")
    names = {name: "l" + f"{i:05b}".translate(glyphs) for i, name in enumerate(locals_, 1)}
    record_keys = {"patched", "sfwRestricted", "argumentHint", "category"}
    plain_string = re.compile(r'"([^"\\]*)"')

    def encode(value: str) -> str:
        return '"' + "".join(f"\\x{byte:02X}" for byte in value.encode("utf-8")) + '"'

    for i in range(len(tokens) - 1, 3, -1):
        token, prev = tokens[i], tokens[i - 1]
        line = lines[token.line - 1]
        start = token.column - 1
        end = start + len(token.value)
        replacement = names.get(token.value)
        if prev.value in (".", ":"):
            if prev.value == ":" or prev.line != token.line or not IDENTIFIER_RE.fullmatch(token.value):
                continue
            start = prev.column - 1
            replacement = "[" + encode(token.value) + "]"
        elif prev.value in ("{", ",", ";") and token.value in record_keys and tokens[i + 1].value == "=":
            replacement = "[" + encode(token.value) + "]"
        elif token.value == "<string>":
            match = plain_string.match(line, start)
            if match and match[1]:
                end = match.end()
                replacement = encode(match[1])
        if replacement is not None:
            lines[token.line - 1] = line[:start] + replacement + line[end:]
    return ("\r\n".join(lines) + "\r\n").encode("utf-8")


def sync_command_register(check: bool) -> bool:
    path = COMMON / "part-005.lua"
    source = (ROOT / "tools" / "command_register.luau").read_text(encoding="utf-8")
    begin = b"-- BEGIN GENERATED COMMAND REGISTER\r\n"
    end = b"-- END GENERATED COMMAND REGISTER\r\n"
    before, marker, rest = path.read_bytes().partition(begin)
    current, closing, after = rest.partition(end)
    if not marker or not closing:
        raise ValueError("missing generated cmd.register markers")
    expected = render_command_register(source)
    if check:
        return current == expected
    if current != expected:
        path.write_bytes(before + begin + expected + end + after)
    return True


def refresh_metadata(check: bool = False) -> bool:
    if not sync_command_register(check):
        return False
    paths = sorted(COMMON.glob("part-*.lua"))
    if not paths or [path.name for path in paths] != [f"part-{i:03d}.lua" for i in range(1, len(paths) + 1)]:
        raise ValueError("split chunks must be nonempty and numbered consecutively")
    from build_deferred_na import build
    deferred = build(check=check)["data"]
    expected = render_manifest([(path.name, path.read_bytes()) for path in paths], loader_digest(), deferred)
    manifest = COMMON / "manifest.lua"
    if check:
        if not manifest.is_file() or manifest.read_bytes() != expected:
            return False
    else:
        manifest.write_bytes(expected)
    return True


def write_chunks(chunks: list[list[str]], loader_version: str) -> None:
    if COMMON.exists():
        shutil.rmtree(COMMON)
    COMMON.mkdir(parents=True)
    parts: list[tuple[str, bytes]] = []
    for index, chunk in enumerate(chunks, start=1):
        name = f"part-{index:03d}.lua"
        data = stamped(("\r\n".join(chunk).rstrip() + "\r\n").encode("utf-8"))
        (COMMON / name).write_bytes(data)
        parts.append((name, data))
    write_manifest(parts, loader_version)

BOOT_LOADER = r'''local __NA_SPLIT_SOURCE_TAG = "{source_tag}"
local __NA_SPLIT_CONFIG = {{
	testing = {testing};
	sourceTag = __NA_SPLIT_SOURCE_TAG;
}}

local __NARootResolver

{prefix}

local __NA_SPLIT_LOAD_TOKEN = {{}}
local __NA_GLOBAL_STATE_KEY = "__NamelessAdminRuntimeState"
local __NA_SPLIT_SESSION = tostring(game.PlaceId).."_"..tostring(game.JobId)
local __NA_SPLIT_FALLBACK_REG = {{}}
local function __NA_SPLIT_ROOT()
	local reg
	local get = rawget(__NARootHost, "getreg") or getreg
	if type(get) == "function" then
		pcall(function() reg = get() end)
	end
	local dbg = rawget(__NARootHost, "debug") or debug
	if type(reg) ~= "table" and type(dbg) == "table" and type(dbg.getregistry) == "function" then
		pcall(function() reg = dbg.getregistry() end)
	end
	if type(reg) ~= "table" then reg = __NA_SPLIT_FALLBACK_REG end
	local root = rawget(reg, "__nameless_admin_private")
	local state = type(root) == "table" and rawget(root, __NA_GLOBAL_STATE_KEY)
	if type(root) ~= "table" or (type(state) == "table" and state.session ~= nil and state.session ~= __NA_SPLIT_SESSION) then
		root = {{}}
		local ok = pcall(rawset, reg, "__nameless_admin_private", root)
		if not ok or rawget(reg, "__nameless_admin_private") ~= root then
			reg = __NA_SPLIT_FALLBACK_REG
			rawset(reg, "__nameless_admin_private", root)
		end
	end
	return root, reg
end
local __NA_GLOBAL_ENV, __NA_SPLIT_REG = __NA_SPLIT_ROOT()
local __NA_GLOBAL_PREVIOUS_STATE = type(__NA_GLOBAL_ENV) == "table" and rawget(__NA_GLOBAL_ENV, __NA_GLOBAL_STATE_KEY) or nil
local function __NA_SPLIT_ACTIVE(state)
	if type(state) ~= "table" then return false end
	if state.loaded == true and state.session == nil then return true end
	if state.session ~= __NA_SPLIT_SESSION then return false end
	if state.loaded == true then
		return true
	end
	if state.loading == true then
		if type(state.thread) == "thread" then
			local ok, status = pcall(coroutine.status, state.thread)
			if ok then return status ~= "dead" end
		end
		local updated = tonumber(state.updated or state.started)
		return not updated or os.clock() - updated < 180
	end
	return false
end

if __NA_SPLIT_ACTIVE(__NA_GLOBAL_PREVIOUS_STATE) then
	return
end

local function __NA_SPLIT_RESOLVER()
	local function valid(sr)
		return type(sr) == "table" and type(sr.cs) == "function" and type(sr.gs) == "function"
			and type(sr.cv) == "function" and type(sr.cm) == "function"
	end
	local function accept(sr, source)
		if not valid(sr) then return nil end
		__NARootResolver = sr
		__NA_SPLIT_CONFIG.serviceResolver = sr
		__NA_SPLIT_CONFIG.resolverSource = source
		rawset(__NA_GLOBAL_ENV, "serviceResolver", sr)
		return sr
	end
	if valid(__NARootResolver) then return __NARootResolver end
	local cached = rawget(__NA_GLOBAL_ENV, "serviceResolver")
	if valid(cached) then return accept(cached) end
	local url = "https://ltseverydayyou.github.io/ServiceResolver.luau"
	local loader = rawget(__NARootHost, "loadstring") or loadstring or load
	local setter = rawget(__NARootHost, "setfenv") or setfenv
	if type(loader) ~= "function" or type(setter) ~= "function" then
		error("ServiceResolver private loader unavailable", 0)
	end
	local lastErr
	local function compile(source)
		if type(source) ~= "string" or source == "" then return nil end
		local ok, chunk = pcall(loader, source, "@ServiceResolver.luau")
		if not ok or type(chunk) ~= "function" then lastErr = chunk; return nil end
		local base = type(getfenv) == "function" and getfenv(1) or __NARootHost
		local env = setmetatable({{ game = game }}, {{ __index = function(_, key)
			local value = __NARootHost[key]
			if value ~= nil then return value end
			return base[key]
		end }})
		env._G, env.shared = env, {{}}
		env.getgenv = function() return env end
		local bound, err = pcall(setter, chunk, env)
		if not bound then lastErr = err; return nil end
		local ran, sr = pcall(chunk)
		if ran and valid(sr) then return accept(sr, source) end
		lastErr = ran and "ServiceResolver returned an invalid API" or sr
		return nil
	end
	if type(readfile) == "function" then
		for _, root in {{ "NA-split-github/common/", "Nameless-Admin/NA-split-github/common/", "Nameless Admin/NA-split-github/common/" }} do
			for _, suffix in {{ "", ".backup" }} do
				local ok, data = pcall(readfile, root..".modules/serviceResolver.cache"..suffix)
				local prefix = url.."\n"
				if ok and type(data) == "string" and data:sub(1, #prefix) == prefix then
					local sr = compile(data:sub(#prefix + 1))
					if sr then return sr end
				end
			end
		end
	end
	local req = rawget(__NARootHost, "request") or rawget(__NARootHost, "http_request") or request or http_request
		or (type(syn) == "table" and syn.request)
	if type(req) == "function" then
		local ok, res = pcall(req, {{ Url = url; Method = "GET"; Timeout = 5; }})
		local status = type(res) == "table" and tonumber(res.StatusCode or res.statusCode or res.Status)
		local source = type(res) == "table" and (res.Body or res.body) or (type(res) == "string" and res)
		if ok and (not status or (status >= 200 and status < 400)) then
			local sr = compile(source)
			if sr then return sr end
		end
		if not ok then lastErr = res end
	end
	local ok, source = pcall(function() return game:HttpGet(url) end)
	if ok then
		local sr = compile(source)
		if sr then return sr end
	else lastErr = source end
	error("ServiceResolver unavailable: "..tostring(lastErr or "no valid cached or downloaded source"), 0)
end

local function __NA_SPLIT_WAIT_READY()
	local ok, sr = pcall(__NA_SPLIT_RESOLVER)
	if not ok then return false, tostring(sr) end
	local deadline = os.clock() + 90
	local function waitFor(check, stage)
		while true do
			local ok, ready = pcall(check)
			if ok and ready then return true end
			if os.clock() >= deadline then return false, stage.." readiness timed out" end
			if type(task) ~= "table" or type(task.wait) ~= "function" then
				return false, "task.wait unavailable while waiting for "..stage
			end
			task.wait(0.03)
		end
	end
	local players = sr.cs("Players", sr.cr)
	local world = sr.cs("Workspace", sr.cr)
	local ready, err = waitFor(function() return players.LocalPlayer end, "LocalPlayer")
	if not ready then return false, err end
	ready, err = waitFor(function() return players.LocalPlayer:FindFirstChildOfClass("PlayerGui") end, "PlayerGui")
	if not ready then return false, err end
	ready, err = waitFor(function() return world.CurrentCamera end, "CurrentCamera")
	if not ready then return false, err end
	return true
end

local __NA_SPLIT_READY, __NA_SPLIT_READY_ERR = __NA_SPLIT_WAIT_READY()
if not __NA_SPLIT_READY then
	__NARootReportError(__NA_SPLIT_READY_ERR, __NA_SPLIT_READY_ERR, "Nameless Admin Autoexecute Readiness", nil, {{ severity = "error" }})
	return
end

__NA_SPLIT_SESSION = tostring(game.PlaceId).."_"..tostring(game.JobId)
__NA_GLOBAL_ENV, __NA_SPLIT_REG = __NA_SPLIT_ROOT()
__NA_GLOBAL_PREVIOUS_STATE = type(__NA_GLOBAL_ENV) == "table" and rawget(__NA_GLOBAL_ENV, __NA_GLOBAL_STATE_KEY) or nil
if __NA_SPLIT_ACTIVE(__NA_GLOBAL_PREVIOUS_STATE) then
	return
end

local __NA_SPLIT_HOST_STATE = rawget(__NARootHost, __NA_GLOBAL_STATE_KEY)
if type(__NA_SPLIT_HOST_STATE) == "table" and __NA_SPLIT_HOST_STATE.session ~= nil and __NA_SPLIT_HOST_STATE.session ~= __NA_SPLIT_SESSION then
	rawset(__NARootHost, __NA_GLOBAL_STATE_KEY, nil)
	rawset(__NARootHost, "__NA_SPLIT_LOADING", nil)
	rawset(__NARootHost, "NA_LOADED", nil)
	rawset(__NARootHost, "ltseverydayyou_NA", nil)
end

local __NA_SPLIT_STALE = type(__NA_GLOBAL_PREVIOUS_STATE) == "table"
if __NA_SPLIT_STALE and type(warn) == "function" then
	pcall(warn, "[Nameless Admin] Recovering abandoned startup ("..tostring(__NA_GLOBAL_PREVIOUS_STATE.stage or "unknown")..").")
end
if __NA_SPLIT_STALE and type(__NARootHost) == "table" then
	rawset(__NARootHost, "__NA_SPLIT_LOADING", nil)
	if __NA_GLOBAL_PREVIOUS_STATE.loaded ~= true then
		rawset(__NARootHost, "NA_LOADED", nil)
		rawset(__NARootHost, "ltseverydayyou_NA", nil)
	end
end

local __NA_GLOBAL_STATE = {{
	loading = true;
	loaded = false;
	source = __NA_SPLIT_SOURCE_TAG;
	token = __NA_SPLIT_LOAD_TOKEN;
	session = __NA_SPLIT_SESSION;
	started = os.clock();
	thread = coroutine.running();
	stage = "bootstrap";
}}
__NA_GLOBAL_STATE.updated = __NA_GLOBAL_STATE.started
if type(__NA_GLOBAL_ENV) == "table" then
	rawset(__NA_GLOBAL_ENV, __NA_GLOBAL_STATE_KEY, __NA_GLOBAL_STATE)
	if rawget(__NA_GLOBAL_ENV, __NA_GLOBAL_STATE_KEY) ~= __NA_GLOBAL_STATE then
		return
	end
end

local function __NA_SPLIT_OWNS()
	return rawget(__NA_SPLIT_REG, "__nameless_admin_private") == __NA_GLOBAL_ENV
		and rawget(__NA_GLOBAL_ENV, __NA_GLOBAL_STATE_KEY) == __NA_GLOBAL_STATE
		and tostring(game.PlaceId).."_"..tostring(game.JobId) == __NA_SPLIT_SESSION
end

local function __NA_SPLIT_SET_STAGE(stage)
	__NA_GLOBAL_STATE.stage = stage
	__NA_GLOBAL_STATE.updated = os.clock()
end

if __NA_SPLIT_REG ~= __NA_SPLIT_FALLBACK_REG and type(__NARootHost) == "table" and not __NA_SPLIT_ACTIVE(__NA_GLOBAL_PREVIOUS_STATE) then
	if rawget(__NARootHost, "__NA_SPLIT_LOADING") ~= nil and __NA_GLOBAL_PREVIOUS_STATE == nil then
		rawset(__NARootHost, "__NA_SPLIT_LOADING", nil)
		rawset(__NARootHost, "NA_LOADED", nil)
		rawset(__NARootHost, "ltseverydayyou_NA", nil)
	end
end
local __NA_SPLIT_HOST_LOADING = type(__NARootHost) == "table" and rawget(__NARootHost, "__NA_SPLIT_LOADING") or nil
local __NA_SPLIT_HOST_LOADED = type(__NARootHost) == "table" and (rawget(__NARootHost, "ltseverydayyou_NA") or rawget(__NARootHost, "NA_LOADED"))
local __NA_SPLIT_PUBLIC_BRIDGE = rawget(__NARootHost, "NA_MCP")
if __NA_SPLIT_HOST_LOADING or __NA_SPLIT_HOST_LOADED or (type(__NA_SPLIT_PUBLIC_BRIDGE) == "table" and __NA_SPLIT_PUBLIC_BRIDGE.ready == true) then
	if type(__NA_GLOBAL_ENV) == "table" and rawget(__NA_GLOBAL_ENV, __NA_GLOBAL_STATE_KEY) == __NA_GLOBAL_STATE then
		rawset(__NA_GLOBAL_ENV, __NA_GLOBAL_STATE_KEY, nil)
	end
	return
end
if type(__NARootHost) == "table" then
	rawset(__NARootHost, "__NA_SPLIT_LOADING", __NA_SPLIT_LOAD_TOKEN)
	if rawget(__NARootHost, "__NA_SPLIT_LOADING") ~= __NA_SPLIT_LOAD_TOKEN then
		return
	end
end
local function __NA_SPLIT_CLEAR_LOADING()
	if type(__NARootHost) == "table" and rawget(__NARootHost, "__NA_SPLIT_LOADING") == __NA_SPLIT_LOAD_TOKEN then
		rawset(__NARootHost, "__NA_SPLIT_LOADING", nil)
	end
end

local function __NA_SPLIT_CLEAR_OLD_LOCK()
	if type(isfolder) ~= "function" or type(delfolder) ~= "function" then return end
	local key = __NA_SPLIT_SESSION:gsub("[^%w_%-]", "_")
	local path = "Nameless-Admin/.na-split-runtime/lock-"..key
	local ok, exists = pcall(isfolder, path)
	if ok and exists then
		local removed = pcall(delfolder, path)
		if removed and type(warn) == "function" then
			pcall(warn, "[Nameless Admin] Removed abandoned legacy startup lock: "..path)
		end
	end
end
__NA_SPLIT_CLEAR_OLD_LOCK()
if type(__NARootHost) == "table" then
	pcall(rawset, __NARootHost, "NACaller", __NARootNACaller)
end

local function __NA_SPLIT_RELEASE(success)
	if type(__NA_GLOBAL_ENV) == "table" and rawget(__NA_GLOBAL_ENV, __NA_GLOBAL_STATE_KEY) == __NA_GLOBAL_STATE then
		if success then
			__NA_GLOBAL_STATE.loading = false
			__NA_GLOBAL_STATE.loaded = true
			__NA_GLOBAL_STATE.thread = nil
			__NA_GLOBAL_STATE.token = nil
			__NA_SPLIT_SET_STAGE("ready")
		else
			rawset(__NA_GLOBAL_ENV, __NA_GLOBAL_STATE_KEY, nil)
		end
	end
	if not success and rawget(__NARootHost, __NA_GLOBAL_STATE_KEY) == __NA_GLOBAL_STATE then
		rawset(__NARootHost, __NA_GLOBAL_STATE_KEY, nil)
		rawset(__NARootHost, "NA_LOADED", nil)
		rawset(__NARootHost, "ltseverydayyou_NA", nil)
	end
	__NA_SPLIT_CLEAR_LOADING()
end

__NA_SPLIT_SET_STAGE("manifest")
local __NA_SPLIT_REMOTE_ROOT = rawget(__NARootHost, "__NA_SPLIT_BASE_URL")
if type(__NA_SPLIT_REMOTE_ROOT) ~= "string" or __NA_SPLIT_REMOTE_ROOT == "" then
	__NA_SPLIT_REMOTE_ROOT = "https://ltseverydayyou.github.io/Nameless-Admin/NA-split/common/"
end
if __NA_SPLIT_REMOTE_ROOT:sub(-1) ~= "/" then
	__NA_SPLIT_REMOTE_ROOT ..= "/"
end

local __NA_SPLIT_LIMITED = type(hookfunction) ~= "function" or type(getconnections) ~= "function"
local __NA_SPLIT_FAST = __NA_SPLIT_LIMITED
pcall(function()
	local input = type(cloneref) == "function" and cloneref(game:GetService("UserInputService")) or game:GetService("UserInputService")
	if input.TouchEnabled then
		local ok, plat = pcall(input.GetPlatform, input)
		__NA_SPLIT_FAST = __NA_SPLIT_FAST or (ok and (plat == Enum.Platform.Android or plat == Enum.Platform.IOS))
			or not (input.KeyboardEnabled or input.MouseEnabled)
	end
end)

local __NA_SPLIT_LOCAL_ROOTS = {{
	"NA-split-github/common/";
	"Nameless-Admin/NA-split-github/common/";
	"Nameless Admin/NA-split-github/common/";
}}

local __NA_SPLIT_REMOTE_QUERY = ""

local function __NA_SPLIT_READ_LOCAL(root, name)
	if type(readfile) ~= "function" then
		return nil
	end
	local ok, data = pcall(readfile, root..name)
	return ok and type(data) == "string" and data ~= "" and data or nil
end

local function __NA_SPLIT_READ_REMOTE(name, fresh, base)
	local url = (base or __NA_SPLIT_REMOTE_ROOT)..name..__NA_SPLIT_REMOTE_QUERY
	if fresh then
		url ..= (url:find("?", 1, true) and "&" or "?").."na_retry="..tostring(os.time()).."_"..tostring(math.floor(os.clock() * 1000000))
	end
	local requestFn = rawget(__NARootHost, "request")
		or rawget(__NARootHost, "http_request")
		or (type(syn) == "table" and syn.request)
	if type(requestFn) == "function" then
		local ok, response = pcall(requestFn, {{
			Method = "GET";
			Url = url;
			Headers = fresh and {{ ["Cache-Control"] = "no-cache"; }} or nil;
		}})
		local status = type(response) == "table" and tonumber(response.StatusCode or response.statusCode or response.Status) or nil
		local body = type(response) == "table" and (response.Body or response.body) or nil
		if ok and type(body) == "string" and body ~= "" and (not status or status < 400) then
			return body
		end
	end
	if type(game) ~= "userdata" and type(game) ~= "table" then
		return nil
	end
	local ok, data = pcall(function()
		return game:HttpGet(url)
	end)
	return ok and type(data) == "string" and data ~= "" and data or nil
end

local function __NA_SPLIT_LOAD_MANIFEST(source, name)
	if type(source) ~= "string" then
		return nil
	end
	local loader = rawget(__NARootHost, "loadstring") or loadstring or load
	if type(loader) ~= "function" then
		return nil
	end
	local okCompile, chunk = pcall(loader, source, "@"..name)
	if not okCompile or type(chunk) ~= "function" then
		return nil
	end
	local okRun, manifest = pcall(chunk)
	local count = type(manifest) == "table" and tonumber(manifest.count)
	if okRun and count and count >= 1 and count <= 256 and count % 1 == 0 then
		manifest.count = count
		return manifest
	end
	return nil
end

local function __NA_SPLIT_YIELD()
	if type(task) == "table" and type(task.wait) == "function" then
		task.wait()
	end
end

local function __NA_SPLIT_PART_FINGERPRINT(meta, partName)
	local parts = type(meta) == "table" and meta.parts or nil
	local value = type(parts) == "table" and parts[partName] or nil
	if type(value) == "string" and #value == 40 and value:match("^%x+$") then
		return value
	end
	return nil
end

local function __NA_SPLIT_SHA1(data)
	local band, bor, bxor, rol, swap = bit32.band, bit32.bor, bit32.bxor, bit32.lrotate, bit32.byteswap
	local read = buffer.readu32
	local len = #data
	local size = math.ceil((len + 9) / 64) * 64
	local buf = buffer.create(size)
	buffer.writestring(buf, 0, data)
	buffer.writeu8(buf, len, 128)
	buffer.writeu32(buf, size - 8, swap(math.floor(len / 536870912)))
	buffer.writeu32(buf, size - 4, swap((len * 8) % 4294967296))
	local w = table.create(80, 0)
	local h0, h1, h2, h3, h4 = 0x67452301, 0xEFCDAB89, 0x98BADCFE, 0x10325476, 0xC3D2E1F0
	local deadline = os.clock() + 0.008
	for off = 0, size - 1, 64 do
		for i = 1, 16 do w[i] = swap(read(buf, off + (i - 1) * 4)) end
		for i = 17, 80 do w[i] = rol(bxor(w[i-3], w[i-8], w[i-14], w[i-16]), 1) end
		local a, b, c, d, e = h0, h1, h2, h3, h4
		for i = 1, 20 do
			local t = band(rol(a, 5) + bxor(d, band(b, bxor(c, d))) + e + 0x5A827999 + w[i], 0xffffffff)
			a, b, c, d, e = t, a, rol(b, 30), c, d
		end
		for i = 21, 40 do
			local t = band(rol(a, 5) + bxor(b, c, d) + e + 0x6ED9EBA1 + w[i], 0xffffffff)
			a, b, c, d, e = t, a, rol(b, 30), c, d
		end
		for i = 41, 60 do
			local t = band(rol(a, 5) + bor(band(b, c), band(d, bor(b, c))) + e + 0x8F1BBCDC + w[i], 0xffffffff)
			a, b, c, d, e = t, a, rol(b, 30), c, d
		end
		for i = 61, 80 do
			local t = band(rol(a, 5) + bxor(b, c, d) + e + 0xCA62C1D6 + w[i], 0xffffffff)
			a, b, c, d, e = t, a, rol(b, 30), c, d
		end
		h0, h1, h2, h3, h4 = band(h0+a, 0xffffffff), band(h1+b, 0xffffffff), band(h2+c, 0xffffffff), band(h3+d, 0xffffffff), band(h4+e, 0xffffffff)
		if off % 4096 == 0 and os.clock() >= deadline then
			__NA_SPLIT_YIELD()
			deadline = os.clock() + 0.008
		end
	end
	return string.format("%08x%08x%08x%08x%08x", h0, h1, h2, h3, h4)
end

local __NA_SPLIT_FAST_HASH
do
	local name = type(__NARootExecutorInfo) == "function" and __NARootExecutorInfo() or ""
	if type(name) == "string" and name:lower():find("solara", 1, true) then
		local ok, valid = pcall(function()
			return __NA_SPLIT_SHA1("") == "da39a3ee5e6b4b0d3255bfef95601890afd80709"
				and __NA_SPLIT_SHA1("abc") == "a9993e364706816aba3e25717850c26c9cd0d89d"
				and __NA_SPLIT_SHA1(string.char(0, 1, 127, 128, 255, 13, 10, 90)) == "b524451e4442a2b1e84c59884e22562549c682e6"
		end)
		if ok and valid then __NA_SPLIT_FAST_HASH = __NA_SPLIT_SHA1 end
	end
end

local __NA_SPLIT_HASH
do
	local lib = rawget(__NARootHost, "crypt") or crypt
	local hash = type(lib) == "table" and lib.hash
	if type(hash) == "function" then
		local ok, sum = pcall(hash, string.char(0, 1, 127, 128, 255, 13, 10, 90), "sha1")
		if ok and type(sum) == "string" and sum:lower() == "b524451e4442a2b1e84c59884e22562549c682e6" then
			__NA_SPLIT_HASH = hash
		end
	end
end

local function __NA_SPLIT_PART_VALID(source, meta, name)
	if type(source) ~= "string" or source == "" then return false end
	local checks = type(meta) == "table" and meta.integrity or nil
	if checks == nil then return true end
	local check = type(checks) == "table" and checks[name] or nil
	if type(check) ~= "table" or #source ~= check[1] or type(check[2]) ~= "number" then return false end
	local fp = __NA_SPLIT_PART_FINGERPRINT(meta, name)
	if __NA_SPLIT_FAST_HASH and fp then
		local ok, sum = pcall(__NA_SPLIT_FAST_HASH, "blob "..#source.."\0"..source)
		if ok and type(sum) == "string" and #sum == 40 and sum:match("^%x+$") then
			return sum:lower() == fp:lower()
		end
		__NA_SPLIT_FAST_HASH = nil
	end
	if __NA_SPLIT_HASH and fp then
		local ok, sum = pcall(__NA_SPLIT_HASH, "blob "..#source.."\0"..source, "sha1")
		if ok and type(sum) == "string" and #sum == 40 and sum:match("^%x+$") then
			return sum:lower() == fp:lower()
		end
		__NA_SPLIT_HASH = nil
	end
	local a, b = 1, 0
	local nextYield = os.clock() + 0.004
	for start = 1, #source, 4096 do
		local stop = math.min(start + 4095, #source)
		local index = start
		while index + 7 <= stop do
			local x1, x2, x3, x4, x5, x6, x7, x8 = string.byte(source, index, index + 7)
			b += 8 * a + 8 * x1 + 7 * x2 + 6 * x3 + 5 * x4 + 4 * x5 + 3 * x6 + 2 * x7 + x8
			a += x1 + x2 + x3 + x4 + x5 + x6 + x7 + x8
			index += 8
		end
		for pos = index, stop do
			a += string.byte(source, pos)
			b += a
		end
		a %= 65521
		b %= 65521
		if stop < #source and os.clock() >= nextYield then
			__NA_SPLIT_YIELD()
			nextYield = os.clock() + 0.004
		end
	end
	return b * 65536 + a == check[2]
end

local function __NA_SPLIT_LOCAL_PART(root, meta, name)
	local fingerprint = __NA_SPLIT_PART_FINGERPRINT(meta, name)
	if fingerprint then
		local source = __NA_SPLIT_READ_LOCAL(root..".parts/", fingerprint..".lua")
		if __NA_SPLIT_PART_VALID(source, meta, name) then return source end
	end
	local source = __NA_SPLIT_READ_LOCAL(root, name)
	return __NA_SPLIT_PART_VALID(source, meta, name) and source or nil
end

local __NA_SPLIT_LOCAL_ROOT = nil
local __NA_SPLIT_LOCAL_META = nil
local __NA_SPLIT_FALLBACK_ROOT = nil
local __NA_SPLIT_FALLBACK_META = nil
for _, root in __NA_SPLIT_LOCAL_ROOTS do
	local manifest = __NA_SPLIT_LOAD_MANIFEST(__NA_SPLIT_READ_LOCAL(root, "manifest.lua"), root.."manifest.lua")
	if manifest then
		local complete = true
		if type(isfile) == "function" then
			for index = 1, manifest.count do
				local name = string.format("part-%03d.lua", index)
				local fingerprint = __NA_SPLIT_PART_FINGERPRINT(manifest, name)
				local ok, exists = false, false
				if fingerprint then ok, exists = pcall(isfile, root..".parts/"..fingerprint..".lua") end
				if not (ok and exists) then ok, exists = pcall(isfile, root..name) end
				if not (ok and exists) then complete = false; break end
			end
		end
		if complete then
			__NA_SPLIT_LOCAL_ROOT = root
			__NA_SPLIT_LOCAL_META = manifest
			break
		elseif not __NA_SPLIT_FALLBACK_ROOT then
			__NA_SPLIT_FALLBACK_ROOT = root
			__NA_SPLIT_FALLBACK_META = manifest
		end
	end
end
if not __NA_SPLIT_LOCAL_ROOT then
	__NA_SPLIT_LOCAL_ROOT = __NA_SPLIT_FALLBACK_ROOT
	__NA_SPLIT_LOCAL_META = __NA_SPLIT_FALLBACK_META
end

local __NA_SPLIT_REMOTE_MANIFEST_SOURCE = __NA_SPLIT_READ_REMOTE("manifest.lua?na_manifest="..tostring(os.time()))
local __NA_SPLIT_REMOTE_META = __NA_SPLIT_LOAD_MANIFEST(__NA_SPLIT_REMOTE_MANIFEST_SOURCE, "NA-split/common/manifest.lua")
if __NA_SPLIT_REMOTE_META and type(__NA_SPLIT_REMOTE_META.version) == "string" and __NA_SPLIT_REMOTE_META.version ~= "" then
	__NA_SPLIT_REMOTE_QUERY = "?na_build="..__NA_SPLIT_REMOTE_META.version
end
local __NA_SPLIT_REMOTE_CHANGED = __NA_SPLIT_REMOTE_META ~= nil
	and (__NA_SPLIT_LOCAL_META == nil or __NA_SPLIT_REMOTE_META.version ~= __NA_SPLIT_LOCAL_META.version)
local __NA_SPLIT_COUNT = math.max(0, math.floor(tonumber(
	(__NA_SPLIT_REMOTE_META and __NA_SPLIT_REMOTE_META.count)
		or (__NA_SPLIT_LOCAL_META and __NA_SPLIT_LOCAL_META.count)
		or {chunk_count}
) or 0))
local __NA_SPLIT_CACHE_ROOT = __NA_SPLIT_LOCAL_ROOT or __NA_SPLIT_LOCAL_ROOTS[1]
local __NA_SPLIT_PENDING_CACHE = {{}}
local __NA_SPLIT_CACHE_OK = type(writefile) == "function"
local __NA_SPLIT_CACHE_READY = false
local __NA_SPLIT_CACHE_MANIFEST = __NA_SPLIT_REMOTE_META ~= nil and (
	__NA_SPLIT_LOCAL_META == nil
	or __NA_SPLIT_REMOTE_CHANGED
	or type(__NA_SPLIT_LOCAL_META.parts) ~= "table"
	or __NA_SPLIT_LOCAL_META.loader_version ~= __NA_SPLIT_REMOTE_META.loader_version
)

local function __NA_SPLIT_USE_LOCAL(name)
	if not __NA_SPLIT_LOCAL_ROOT then return false end
	if not __NA_SPLIT_REMOTE_META then return true end
	local remote = __NA_SPLIT_PART_FINGERPRINT(__NA_SPLIT_REMOTE_META, name)
	local cached = __NA_SPLIT_PART_FINGERPRINT(__NA_SPLIT_LOCAL_META, name)
	return (remote and remote == cached) or (not __NA_SPLIT_REMOTE_CHANGED and not cached)
end

-- Only overlap transport. Validation, execution and cache writes stay ordered.
local __NA_SPLIT_AHEAD = {{}}
local __NA_SPLIT_NEXT = 2
local function __NA_SPLIT_PREFETCH(index)
	if not __NA_SPLIT_REMOTE_META or type(task) ~= "table"
		or type(task.defer) ~= "function" or type(task.wait) ~= "function" then return end
	while __NA_SPLIT_NEXT <= math.min(index + 2, __NA_SPLIT_COUNT) do
		local name = string.format("part-%03d.lua", __NA_SPLIT_NEXT)
		__NA_SPLIT_NEXT += 1
		if __NA_SPLIT_USE_LOCAL(name) then continue end
		local job = {{}}
		__NA_SPLIT_AHEAD[name] = job
		local queued = pcall(task.defer, function()
			if __NA_SPLIT_AHEAD[name] ~= job then return end
			job.started = true
			local ok, body = pcall(__NA_SPLIT_READ_REMOTE, name, false)
			job.body = ok and body or nil
			job.done = true
		end)
		if not queued then __NA_SPLIT_AHEAD[name] = nil end
	end
end

local function __NA_SPLIT_READ_PART(partName)
	if __NA_SPLIT_USE_LOCAL(partName) then
		local source = __NA_SPLIT_LOCAL_PART(__NA_SPLIT_LOCAL_ROOT, __NA_SPLIT_REMOTE_META or __NA_SPLIT_LOCAL_META, partName)
		if source then return source end
	end
	if __NA_SPLIT_REMOTE_META then
		local job = __NA_SPLIT_AHEAD[partName]
		for attempt = 1, 2 do
			local source
			if attempt == 1 and job then
				local ticks = 0
				while not job.done do
					if not __NA_SPLIT_OWNS() then error("Nameless Admin loading was cancelled", 0) end
					if ticks >= 2 and not job.started then break end
					__NA_SPLIT_YIELD()
					ticks += 1
				end
				__NA_SPLIT_AHEAD[partName] = nil
				if job.done then
					source = job.body
				else
					-- Some schedulers accept defer but never start its callback.
					__NA_SPLIT_NEXT = __NA_SPLIT_COUNT + 1
					source = __NA_SPLIT_READ_REMOTE(partName, false)
				end
			else
				source = __NA_SPLIT_READ_REMOTE(partName, attempt == 2)
			end
			if not __NA_SPLIT_OWNS() then error("Nameless Admin loading was cancelled", 0) end
			if __NA_SPLIT_PART_VALID(source, __NA_SPLIT_REMOTE_META, partName) then
				__NA_SPLIT_PENDING_CACHE[partName] = source
				return source
			end
		end
	end
	error("Nameless Admin chunk unavailable or invalid: "..partName, 0)
end

local function __NA_SPLIT_CACHE_PART(partName)
	local source = __NA_SPLIT_PENDING_CACHE[partName]
	__NA_SPLIT_PENDING_CACHE[partName] = nil
	if not source then return end
	__NA_SPLIT_CACHE_MANIFEST = true
	local fingerprint = __NA_SPLIT_PART_FINGERPRINT(__NA_SPLIT_REMOTE_META, partName)
	if not __NA_SPLIT_CACHE_OK or not fingerprint then
		__NA_SPLIT_CACHE_OK = false
		return
	end
	if not __NA_SPLIT_CACHE_READY then
		if type(makefolder) == "function" then
			local current = ""
			for segment in (__NA_SPLIT_CACHE_ROOT..".parts"):gmatch("[^/]+") do
				current = current == "" and segment or current.."/"..segment
				pcall(makefolder, current)
			end
		end
		__NA_SPLIT_CACHE_READY = true
	end
	if not pcall(writefile, __NA_SPLIT_CACHE_ROOT..".parts/"..fingerprint..".lua", source) then
		__NA_SPLIT_CACHE_OK = false
	end
end

local function __NA_SPLIT_CACHE_REMOTE()
	if not __NA_SPLIT_CACHE_OK or not __NA_SPLIT_CACHE_MANIFEST or not __NA_SPLIT_REMOTE_MANIFEST_SOURCE then return end
	if not pcall(writefile, __NA_SPLIT_CACHE_ROOT.."manifest.lua", __NA_SPLIT_REMOTE_MANIFEST_SOURCE) then return end
	if type(listfiles) ~= "function" or type(delfile) ~= "function" then return end
	local ok, files = pcall(listfiles, __NA_SPLIT_CACHE_ROOT..".parts")
	if not ok or type(files) ~= "table" then return end
	local keep = {{}}
	for _, value in __NA_SPLIT_REMOTE_META.parts or {{}} do keep[value] = true end
	for _, path in files do
		local name = tostring(path):gsub("\\", "/"):match("/([%x]+)%.lua$")
		if name and #name == 40 and not keep[name] then
			pcall(delfile, path)
			__NA_SPLIT_YIELD()
		end
	end
end

local function __NA_SPLIT_LOAD_PART(source, chunkName, environment)
	local loader = rawget(__NARootHost, "loadstring") or loadstring or load
	if type(loader) ~= "function" then
		error("Nameless Admin requires loadstring/load", 0)
	end
	local okCompile, chunk, compileError = pcall(loader, source, "@"..chunkName)
	if not okCompile or type(chunk) ~= "function" then
		error(tostring(compileError or chunk or "chunk compilation failed"), 0)
	end
	local setter = rawget(__NARootHost, "setfenv") or setfenv
	if type(setter) ~= "function" then
		error("Nameless Admin requires setfenv for split chunks", 0)
	end
	local okEnv, envError = pcall(setter, chunk, environment)
	if not okEnv then
		error(tostring(envError), 0)
	end
	return chunk
end

local function __NA_SPLIT_FORMAT_ERROR(value)
	local text = tostring(value)
	if type(debug) == "table" and type(debug.traceback) == "function" then
		local ok, trace = pcall(debug.traceback, text, 2)
		if ok and type(trace) == "string" and trace ~= "" then
			return trace
		end
	end
	return text
end

local function __NA_SPLIT_CACHE_LOADER(meta)
	if type(meta) ~= "table" or type(meta.loader_version) ~= "string" then return end
	if type(writefile) ~= "function" then
		return
	end

	local host = (type(getgenv) == "function" and getgenv()) or _G or {{}}
	local state = type(host) == "table" and rawget(host, "__NamelessAdminRuntimeState") or nil
	local sourceTag = __NA_SPLIT_SOURCE_TAG
	if sourceTag ~= "Source.lua" and sourceTag ~= "NA testing.lua" then
		return
	end

	local roots = {{
		"NA-split-github/";
		"Nameless-Admin/NA-split-github/";
		"Nameless Admin/NA-split-github/";
	}}
	local root = roots[1]
	if type(isfile) == "function" then
		for _, candidate in roots do
			local ok, exists = pcall(isfile, candidate.."common/manifest.lua")
			if ok and exists then
				root = candidate
				break
			end
		end
	end

	local cachePath = root..sourceTag
	local versionPath = root.."."..sourceTag:gsub("[^%w]+", "_")..".version"
	if type(readfile) == "function" then
		local okVersion, cachedVersion = pcall(readfile, versionPath)
		local okLoader, exists = false, false
		if type(isfile) == "function" then okLoader, exists = pcall(isfile, cachePath) end
		if okVersion and cachedVersion == meta.loader_version and okLoader and exists then
			return
		end
	end

	local remoteName = sourceTag:gsub(" ", "%%20")
	local loaderRoot = __NA_SPLIT_REMOTE_ROOT:gsub("NA%-split/[^/]+/$", "")
	if loaderRoot == __NA_SPLIT_REMOTE_ROOT then return end
	local url = loaderRoot..remoteName.."?na_loader="..meta.loader_version
	local requestFn = type(host) == "table" and (rawget(host, "request") or rawget(host, "http_request")) or nil
	local synTable = type(host) == "table" and rawget(host, "syn") or nil
	if type(requestFn) ~= "function" and type(synTable) == "table" then
		requestFn = synTable.request
	end

	local source
	if type(requestFn) == "function" then
		local ok, response = pcall(requestFn, {{ Method = "GET"; Url = url; }})
		local status = type(response) == "table" and tonumber(response.StatusCode or response.statusCode or response.Status) or nil
		local body = type(response) == "table" and (response.Body or response.body) or nil
		if ok and type(body) == "string" and body ~= "" and (not status or status < 400) then
			source = body
		end
	end

	if not source and (type(game) == "userdata" or type(game) == "table") then
		local ok, body = pcall(function()
			return game:HttpGet(url)
		end)
		if ok and type(body) == "string" and body ~= "" then
			source = body
		end
	end
	if not source then
		return
	end

	local loader = type(host) == "table" and rawget(host, "loadstring") or nil
	loader = loader or loadstring or load
	if type(loader) ~= "function" then
		return
	end
	local okCompile, chunk = pcall(loader, source, "@"..sourceTag)
	if not okCompile or type(chunk) ~= "function" then
		return
	end

	if type(makefolder) == "function" then
		local parent = root:gsub("/$", "")
		local current = ""
		for segment in parent:gmatch("[^/]+") do
			current = current == "" and segment or current.."/"..segment
			pcall(makefolder, current)
		end
	end
	if pcall(writefile, cachePath, source) then
		pcall(writefile, versionPath, meta.loader_version)
	end
end


local function __NA_SPLIT_CLEAR_LEGACY()
	if type(isfolder) ~= "function" or type(delfolder) ~= "function" then return 0 end
	local function clean(root, path, depth)
		if depth > 16 then return end
		local ok, exists = pcall(isfolder, path)
		if not ok or not exists then return end
		if type(listfiles) == "function" then
			local listed, items = pcall(listfiles, path)
			if listed and type(items) == "table" then
				for _, entry in items do
					local name = tostring(entry):gsub("\\", "/"):gsub("^%./", ""):gsub("/+$", "")
					if name:sub(1, #root + 1) == root.."/"
						and not name:find("/../", 1, true) and name:sub(-3) ~= "/.." then
						local valid, isDir = pcall(isfolder, name)
						if valid and isDir then
							clean(root, name, depth + 1)
						elseif type(delfile) == "function" then
							pcall(delfile, name)
						end
					end
				end
			end
		end
		pcall(delfolder, path)
	end
	local removed = 0
	for _, root in {{ "NA-split", "Nameless-Admin/NA-split", "Nameless Admin/NA-split" }} do
		local ok, exists = pcall(isfolder, root)
		if ok and exists then
			clean(root, root, 0)
			local checked, remains = pcall(isfolder, root)
			if checked and not remains then removed += 1 end
		end
	end
	return removed
end

local function __NA_SPLIT_MODULE_PATH(key)
	if type(key) ~= "string" or not key:match("^[%w_-]+$") then return nil end
	return __NA_SPLIT_CACHE_ROOT..".modules/"..key..".cache"
end

local function __NA_SPLIT_MODULE_SOURCE(data, url)
	if type(data) ~= "string" or type(url) ~= "string" or url == "" or url:find("[\r\n]") then return nil end
	local prefix = url.."\n"
	if data:sub(1, #prefix) ~= prefix then return nil end
	local source = data:sub(#prefix + 1)
	if source == "" then return nil end
	local loader = rawget(__NARootHost, "loadstring") or loadstring or load
	if type(loader) ~= "function" then return nil end
	local ok, chunk = pcall(loader, source, "@"..url)
	return ok and type(chunk) == "function" and source or nil
end

local function __NA_SPLIT_READ_MODULE(key, url)
	local path = __NA_SPLIT_MODULE_PATH(key)
	if not path or type(readfile) ~= "function" then return nil end
	local paths = {{path, path..".backup"}}
	for _, name in paths do
		local ok, data = pcall(readfile, name)
		local source = ok and __NA_SPLIT_MODULE_SOURCE(data, url)
		if source then return source end
	end
	return nil
end

local function __NA_SPLIT_SAVE_MODULE(key, url, source)
	local path = __NA_SPLIT_MODULE_PATH(key)
	if not path or type(readfile) ~= "function" or type(writefile) ~= "function" or type(source) ~= "string" then return false end
	if type(url) ~= "string" or url == "" or url:find("[\r\n]") then return false end
	local data = url.."\n"..source
	if not __NA_SPLIT_MODULE_SOURCE(data, url) then return false end
	local okOld, old = pcall(readfile, path)
	if okOld and old == data then return true end
	if type(makefolder) == "function" then
		local current = ""
		for segment in (__NA_SPLIT_CACHE_ROOT..".modules"):gmatch("[^/]+") do
			current = current == "" and segment or current.."/"..segment
			pcall(makefolder, current)
		end
	end
	if okOld and __NA_SPLIT_MODULE_SOURCE(old, url) then
		if not pcall(writefile, path..".backup", old) then return false end
		local okBackup, backup = pcall(readfile, path..".backup")
		if not okBackup or backup ~= old then return false end
	end
	if not pcall(writefile, path, data) then return false end
	local okRead, written = pcall(readfile, path)
	return okRead and written == data
end

local __NA_SPLIT_ENV
local __NA_LAZY_FILES = {{}}
local __NA_LAZY_ORDER = {{}}
local __NA_MODULE_REFRESH = {{}}

local __NA_SPLIT_DEFER

local function __NA_SPLIT_REMEMBER(name, source)
	if __NA_LAZY_FILES[name] then return end
	__NA_LAZY_FILES[name] = source
	__NA_LAZY_ORDER[#__NA_LAZY_ORDER + 1] = name
	while #__NA_LAZY_ORDER > 4 do
		__NA_LAZY_FILES[table.remove(__NA_LAZY_ORDER, 1)] = nil
	end
end

local function __NA_SPLIT_LAZY_SOURCE(name)
	if __NA_LAZY_FILES[name] then return __NA_LAZY_FILES[name] end
	local source = __NA_SPLIT_PENDING_CACHE[name]
	if not source then
		local meta = __NA_SPLIT_REMOTE_META or __NA_SPLIT_LOCAL_META
		if type(meta) ~= "table" then error("Missing common source manifest", 0) end
		source = __NA_SPLIT_READ_PART(name)
	end
	__NA_SPLIT_REMEMBER(name, source)
	return source
end

local function __NA_SPLIT_READ_DEFER()
	local meta = __NA_SPLIT_REMOTE_META or __NA_SPLIT_LOCAL_META
	if not __NA_SPLIT_LIMITED or not __NA_SPLIT_PART_FINGERPRINT(meta, "deferred.lua") then return end
	local ok, source = pcall(__NA_SPLIT_READ_PART, "deferred.lua")
	if not ok then return end
	local valid, chunk = pcall(__NA_SPLIT_LOAD_PART, source, "NA-split/common/deferred.lua", {{}})
	if not valid then return end
	local ran, data = pcall(chunk)
	if ran and type(data) == "table" then
		__NA_SPLIT_DEFER = data
		__NA_SPLIT_CACHE_PART("deferred.lua")
	end
end

local function __NA_SPLIT_PREPARE(source, name)
	local rows = __NA_SPLIT_DEFER and __NA_SPLIT_DEFER[name]
	if type(rows) ~= "table" or #rows == 0 then return source end
	local out, pos = {{}}, 1
	for _, row in rows do
		if type(row) ~= "table" then return source end
		local first, last, cut, line, prefix = table.unpack(row, 1, 5)
		if type(first) ~= "number" or type(last) ~= "number" or type(cut) ~= "number"
			or type(line) ~= "number" or type(prefix) ~= "string" or first < pos or last < first or last > #source
			or first % 1 ~= 0 or last % 1 ~= 0 or cut % 1 ~= 0 or line % 1 ~= 0
			or (cut ~= 0 and (cut < first or cut > last)) then return source end
		out[#out + 1] = source:sub(pos, first - 1)
		local label = "NA-split/common/"..name..":"..tostring(line)
		local args = string.format("%q, %d, %d, %d, %q", name, first, last, cut, label)
		local groups = row[6]
		if groups ~= nil then
			if type(groups) ~= "table" or #groups < 2 then return source end
			local entries, prev = {{}}, nil
			for _, group in groups do
				if type(group) ~= "table" then return source end
				local a, b, l = table.unpack(group, 1, 3)
				if type(a) ~= "number" or type(b) ~= "number" or type(l) ~= "number"
					or a % 1 ~= 0 or b % 1 ~= 0 or l % 1 ~= 0 or a <= first or b >= last or b < a
					or (prev and a ~= prev + 1) then return source end
				entries[#entries + 1] = string.format("{{%d, %d, %d}}", a, b, l)
				prev = b
			end
			args ..= ", {{"..table.concat(entries, ",").."}}"
		end
		out[#out + 1] = prefix.."__NA_SPLIT_LAZY("..args..")"
		pos = last + 1
	end
	out[#out + 1] = source:sub(pos)
	__NA_SPLIT_REMEMBER(name, source)
	return table.concat(out)
end

local function __NA_SPLIT_LAZY(name, first, last, cut, label, groups)
	if groups then
		return function()
			local source = __NA_SPLIT_LAZY_SOURCE(name)
			local env = __NA_SPLIT_ENV
			local boot = type(env) == "table" and rawget(env, "_na_boot")
			env = type(boot) == "table" and boot.runtimeEnv or env
			for _, group in groups do
				if not __NA_SPLIT_OWNS() then error("Nameless Admin loading was cancelled", 0) end
				local a, b, line = table.unpack(group, 1, 3)
				local chunk = __NA_SPLIT_LOAD_PART(source:sub(a, b), "NA-split/common/"..name..":"..line, env)
				chunk()
				__NA_SPLIT_YIELD()
			end
		end
	end
	local fn, busy
	return function(...)
		while busy and coroutine.status(busy) ~= "dead" do task.wait() end
		if not fn then
			busy = coroutine.running()
			local ok, result = pcall(function()
				local source = __NA_SPLIT_LAZY_SOURCE(name)
				local body = cut > 0 and "function"..source:sub(cut, last) or source:sub(first, last)
				local env = __NA_SPLIT_ENV
				local boot = type(env) == "table" and rawget(env, "_na_boot")
				env = type(boot) == "table" and boot.runtimeEnv or env
				local chunk = __NA_SPLIT_LOAD_PART("return "..body, label, env)
				local value = chunk()
				if type(value) ~= "function" then error("Invalid deferred function: "..label, 0) end
				return value
			end)
			busy = nil
			if not ok then error(result, 0) end
			fn = result
		end
		return fn(...)
	end
end

local __NA_MODULE_ACTIVE = false
local __NA_MODULE_READY = false

local function __NA_SPLIT_REFRESH_MODULES()
	__NA_MODULE_READY = true
	if __NA_MODULE_ACTIVE or not __NA_SPLIT_REMOTE_META or next(__NA_MODULE_REFRESH) == nil then return end
	local manage = __NA_SPLIT_ENV and __NA_SPLIT_ENV.NAmanage
	if type(manage) ~= "table" or type(manage.RunAfterSettingsBuild) ~= "function" then return end
	__NA_MODULE_ACTIVE = true
	manage.RunAfterSettingsBuild(0.2, function()
		while __NA_SPLIT_OWNS() do
			local key, record = next(__NA_MODULE_REFRESH)
			if key == nil then break end
			__NA_MODULE_REFRESH[key] = nil
			local ok, source = pcall(record.fetch)
			if ok and type(source) == "string" and __NA_SPLIT_OWNS() then
				pcall(__NA_SPLIT_SAVE_MODULE, key, record.url, source)
			end
			__NA_SPLIT_ENV.Wait()
		end
		table.clear(__NA_MODULE_REFRESH)
		__NA_MODULE_ACTIVE = false
	end)
end

local function __NA_SPLIT_QUEUE_REFRESH(key, url, fetch)
	if type(fetch) == "function" then
		__NA_MODULE_REFRESH[key] = {{url = url, fetch = fetch}}
		if __NA_MODULE_READY then __NA_SPLIT_REFRESH_MODULES() end
	end
end

local function __NA_SPLIT_RUN()
	__NA_SPLIT_READ_DEFER()
	__NA_SPLIT_CONFIG.state = __NA_GLOBAL_STATE
	__NA_SPLIT_CONFIG.privateRoot = __NA_GLOBAL_ENV
	__NA_SPLIT_CONFIG.privateRegistry = __NA_SPLIT_REG
	__NA_SPLIT_CONFIG.cacheRoot = __NA_SPLIT_CACHE_ROOT
	__NA_SPLIT_CONFIG.offline = __NA_SPLIT_REMOTE_META == nil
	__NA_SPLIT_CONFIG.fastStart = true
	__NA_SPLIT_CONFIG.moduleRefresh = __NA_SPLIT_QUEUE_REFRESH
	__NA_SPLIT_CONFIG.moduleRead = __NA_SPLIT_READ_MODULE
	__NA_SPLIT_CONFIG.moduleWrite = __NA_SPLIT_SAVE_MODULE
	local environment = setmetatable({{
		__NA_SPLIT_CONFIG = __NA_SPLIT_CONFIG;
		__NA_SPLIT_LAZY = __NA_SPLIT_LAZY;
		NACaller = __NARootNACaller;
		__NARootHost = __NARootHost;
		__NARootPreviousNACaller = __NARootPreviousNACaller;
		__NARootErrorState = __NARootErrorState;
		__NARootExecutorInfo = __NARootExecutorInfo;
		__NARootDebugInfo = __NARootDebugInfo;
		__NARootNextErrorPath = __NARootNextErrorPath;
		__NARootReportError = __NARootReportError;
		__NARootNACaller = __NARootNACaller;
	}}, {{
		__index = function(target, key)
			local boot = rawget(target, "_na_boot")
			local runtime = type(boot) == "table" and boot.runtimeEnv
			if type(runtime) == "table" then
				local value = rawget(runtime, key)
				if value ~= nil then
					return value
				end
			end
			return __NARootHost[key]
		end;
		__newindex = function(target, key, value)
			local boot = rawget(target, "_na_boot")
			local runtime = type(boot) == "table" and boot.runtimeEnv
			if type(runtime) == "table" and key ~= "_na_boot" and key ~= "_na_env" and key ~= "_na_shared" then
				rawset(runtime, key, value)
			else
				rawset(target, key, value)
			end
		end;
	}})
	__NA_SPLIT_ENV = environment
	for index = 1, __NA_SPLIT_COUNT do
		if not __NA_SPLIT_OWNS() then
			error("Nameless Admin loading was cancelled", 0)
		end
		local partName = string.format("part-%03d.lua", index)
		__NA_GLOBAL_STATE.details.stage = partName
		__NA_GLOBAL_STATE.details.fingerprint = __NA_SPLIT_PART_FINGERPRINT(__NA_SPLIT_REMOTE_META or __NA_SPLIT_LOCAL_META, partName)
		__NA_SPLIT_SET_STAGE(partName)
		__NA_SPLIT_PREFETCH(index)
		local source = __NA_SPLIT_READ_PART(partName)
		if not __NA_SPLIT_OWNS() then error("Nameless Admin loading was cancelled", 0) end
		local chunk = __NA_SPLIT_LOAD_PART(__NA_SPLIT_PREPARE(source, partName), "NA-split/common/"..partName, environment)
		local okRun, runError = xpcall(chunk, __NA_SPLIT_FORMAT_ERROR)
		chunk = nil
		source = nil
		if not okRun then
			error(__NA_SPLIT_FORMAT_ERROR(runError), 0)
		end
		if index == 1 then
			if runError == "__NA_SPLIT_DUPLICATE" then
				__NA_SPLIT_CONFIG.duplicate = true
				__NA_SPLIT_ENV = nil
				return
			end
			local boot = rawget(environment, "_na_boot")
			if type(boot) ~= "table" or type(boot.runtimeEnv) ~= "table" then
				error("Nameless Admin split bootstrap did not initialize", 0)
			end
			local migrated = {{}}
			for key, value in environment do
				if key ~= "__NA_SPLIT_CONFIG" and key ~= "NACaller" and key ~= "_na_boot" and key ~= "_na_env" and key ~= "_na_shared" then
					migrated[key] = value
				end
			end
			for key, value in migrated do
				rawset(boot.runtimeEnv, key, value)
				rawset(environment, key, nil)
			end
			environment = boot.runtimeEnv
			__NA_SPLIT_ENV = environment
		end
		__NA_SPLIT_CACHE_PART(partName)
		__NA_SPLIT_YIELD()
	end
	if not __NA_SPLIT_OWNS() then
		error("Nameless Admin loading was cancelled", 0)
	end
	__NA_SPLIT_SET_STAGE("cache")
	__NA_GLOBAL_STATE.details.stage = "cache"
	__NA_SPLIT_CACHE_REMOTE()
	pcall(__NA_SPLIT_CACHE_LOADER, __NA_SPLIT_REMOTE_META or __NA_SPLIT_LOCAL_META)
	local saved = __NA_SPLIT_LOAD_MANIFEST(__NA_SPLIT_READ_LOCAL(__NA_SPLIT_CACHE_ROOT, "manifest.lua"), __NA_SPLIT_CACHE_ROOT.."manifest.lua")
	local expected = __NA_SPLIT_REMOTE_META or __NA_SPLIT_LOCAL_META
	if __NA_SPLIT_CACHE_OK and saved and expected and saved.version == expected.version then
		pcall(__NA_SPLIT_CLEAR_LEGACY)
	end
end

local function __NA_SPLIT_ABORT()
	if not __NA_SPLIT_OWNS() then return end
	local environment = __NA_SPLIT_ENV
	if type(environment) ~= "table" then return end
	local boot = rawget(environment, "_na_boot")
	if type(boot) == "table" and type(boot.splitConfig) == "table" and boot.splitConfig.state ~= __NA_GLOBAL_STATE then return end
	local runtime = type(boot) == "table" and boot.runtimeEnv or environment
	local manage = rawget(runtime, "NAmanage")
	local unload = type(manage) == "table" and rawget(manage, "Unload")
	if type(unload) == "function" then
		local ok, done = pcall(unload, {{ silent = true }})
		if ok and done ~= false then return end
	end
	if type(manage) == "table" and type(manage._runtimeState) == "table" then
		manage._runtimeState.unloading = true
		manage._runtimeState.runToken = nil
	end
	local seen = {{}}
	local current = coroutine.running()
	local function cancel(thread)
		if type(manage) == "table" and type(manage.CancelRuntimeTask) == "function" then
			pcall(manage.CancelRuntimeTask, thread)
		elseif type(task) == "table" then
			pcall(task.cancel, thread)
		end
	end
	local function clean(value)
		if type(value) ~= "table" or seen[value] then return end
		if type(boot) == "table" and (value == boot or value == boot.hostEnv
			or value == boot.privateRegistry or value == boot.privateRoot or value == runtime) then return end
		seen[value] = true
		if rawget(value, "Connected") ~= nil and type(rawget(value, "Disconnect")) == "function" then
			pcall(rawget(value, "Disconnect"), value)
		end
		for key, child in next, value do
			if typeof(child) == "RBXScriptConnection" then
				pcall(function() child:Disconnect() end)
			elseif type(child) == "thread" and child ~= current and coroutine.status(child) ~= "dead" and type(task) == "table" then
				cancel(child)
			elseif type(child) == "table" then
				clean(child)
			end
			if type(key) == "thread" and key ~= current and coroutine.status(key) ~= "dead" and type(task) == "table" then cancel(key) end
		end
	end
	for _, name in {{ "NAmanage", "NAStuff", "NAjobs", "NAgui", "NAUIMANAGER", "NAindex", "NAAssetsLoading" }} do clean(rawget(runtime, name)) end
	local stuff = rawget(runtime, "NAStuff")
	if type(stuff) == "table" and typeof(stuff.NASCREENGUI) == "Instance" then
		pcall(function() stuff.NASCREENGUI:Destroy() end)
	end
	local assets = rawget(runtime, "NAAssetsLoading")
	if type(assets) == "table" and typeof(assets.ui) == "Instance" then
		pcall(function() assets.ui:Destroy() end)
	end
	if type(boot) == "table" and type(boot.privateRoot) == "table" then
		local root = boot.privateRoot
		local owned = rawget(runtime, "_na_env")
		local ownsRoot = type(owned) == "table" and root.testing == owned
		local protector = rawget(runtime, "__NAUIProtector")
		if type(protector) ~= "table" and ownsRoot then protector = root.uiProtector end
		if type(protector) == "table" and (ownsRoot or root.uiProtector ~= protector) then
			if type(protector.destroy) == "function" then pcall(protector.destroy) end
			if root.uiProtector == protector then root.uiProtector = nil end
		end
		if ownsRoot then
			root.testing = nil
			root.naRuns = nil
		end
	end
end

__NA_GLOBAL_STATE.details = {{
	stage = "manifest";
	session = tostring(game.PlaceId).."_"..tostring(game.JobId);
	build = (__NA_SPLIT_REMOTE_META and __NA_SPLIT_REMOTE_META.version) or (__NA_SPLIT_LOCAL_META and __NA_SPLIT_LOCAL_META.version) or "unknown";
}}

local __NARootResult = table.pack(__NARootNACaller({{
	context = "Nameless Admin Main Runtime";
	details = __NA_GLOBAL_STATE.details;
	severity = "fatal";
	warn = true;
	log = true;
}}, __NA_SPLIT_RUN))
table.clear(__NA_SPLIT_AHEAD)

if not __NARootResult[1] then pcall(__NA_SPLIT_ABORT) end

if (not __NARootResult[1] or __NA_SPLIT_CONFIG.duplicate) and type(__NARootHost) == "table"
	and rawget(__NARootHost, "NACaller") == __NARootNACaller then
	pcall(function()
		if __NARootPreviousNACaller ~= nil then
			rawset(__NARootHost, "NACaller", __NARootPreviousNACaller)
		else
			rawset(__NARootHost, "NACaller", nil)
		end
	end)
end

if __NARootResult[1] then
	__NA_SPLIT_RELEASE(not __NA_SPLIT_CONFIG.duplicate)
	if not __NA_SPLIT_CONFIG.duplicate then __NA_SPLIT_REFRESH_MODULES() end
	return table.unpack(__NARootResult, 2, __NARootResult.n)
end

__NA_SPLIT_RELEASE(false)
'''


def write_boots(source_lines: list[str], chunk_count: int) -> str:
    marker = next(i for i, line in enumerate(source_lines) if line.strip() == "local __NARootResult = table.pack(NACaller({")
    prefix = "\n".join(source_lines[:marker]).replace(
        '"NA Source: NA testing.lua"',
        '"NA Source: "..__NA_SPLIT_SOURCE_TAG',
    )
    prefix = prefix.replace('local __NARootResolver\n', '', 1)
    prefix = prefix.replace('local uis = game:GetService("UserInputService")', 'local uis = __NARootResolver and __NARootResolver.cs("UserInputService", __NARootResolver.cr)')
    host_line = 'local __NARootHost = (getgenv and getgenv()) or _G or {}'
    unwrap = (
        'local __naPrev = type(__NARootHost) == "table" and rawget(__NARootHost, "_na_boot") or nil\n'
        'if type(__naPrev) == "table" and rawget(__naPrev, "runtimeEnv") == __NARootHost and type(rawget(__naPrev, "hostEnv")) == "table" then\n'
        '\t__NARootHost = __naPrev.hostEnv\n'
        'end'
    )
    if host_line in prefix and 'local __naPrev = ' not in prefix:
        prefix = prefix.replace(host_line, host_line + '\n' + unwrap, 1)
    prefix = prefix.replace('if type(__NARootHost) == "table" then\n\tpcall(rawset, __NARootHost, "NACaller", __NARootNACaller)\nend', "").rstrip()
    for name, testing in (("Source.lua", "false"), ("NA testing.lua", "true")):
        boot = BOOT_LOADER.format(
            source_tag=name,
            testing=testing,
            prefix=prefix if name == "Source.lua" else prefix,
            chunk_count=chunk_count,
        )
        data = stamped(boot.replace("\n", "\r\n").encode("utf-8"))
        (ROOT / name).write_bytes(data)
    return loader_digest()


def refresh_loaders(check: bool = False) -> bool:
    source = (ROOT / "Source.lua").read_text(encoding="utf-8")
    first = source.index("--!nonstrict")
    last = source.index("\nlocal __NA_SPLIT_LOAD_TOKEN", first)
    prefix = source[first:last].rstrip()
    count = len(list(COMMON.glob("part-*.lua")))
    matches = True
    for name, testing in (("Source.lua", "false"), ("NA testing.lua", "true")):
        text = BOOT_LOADER.format(source_tag=name, testing=testing, prefix=prefix, chunk_count=count)
        data = stamped(text.replace("\n", "\r\n").encode("utf-8"))
        path = ROOT / name
        if check:
            matches = path.read_bytes() == data and matches
        else:
            path.write_bytes(data)
    return matches


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--input",
        default="Source.lua",
        help="monolithic source file to split (default: Source.lua)",
    )
    parser.add_argument("--refresh-metadata", action="store_true", help="refresh fingerprints after editing split chunks")
    parser.add_argument("--check-metadata", action="store_true", help="verify the split manifest matches all chunks and loaders")
    args = parser.parse_args()
    if args.check_metadata:
        if refresh_loaders(check=True) and refresh_metadata(check=True):
            print("split manifest matches all chunks and loader versions")
            return
        raise SystemExit("split manifest is outdated; run python tools/build_split_na.py --refresh-metadata")
    if args.refresh_metadata:
        refresh_loaders()
        refresh_metadata()
        print(f"refreshed metadata for {len(list(COMMON.glob('part-*.lua')))} chunks")
        return
    input_path = Path(args.input)
    if not input_path.is_absolute():
        input_path = ROOT / input_path
    source = input_path.read_text(encoding="utf-8").splitlines()
    body = find_body(source)
    chunks = split_body(body)
    # Keep the two binaries identical apart from the two intentional build
    # values.  The launcher supplies these through _na_boot.splitConfig.
    rebuilt: list[list[str]] = []
    for chunk in chunks:
        piece = "\n".join(chunk)
        if not rebuilt:
            piece = piece.replace("_na_boot = {", "_na_boot = { splitConfig = __NA_SPLIT_CONFIG;", 1)
            piece = piece.replace('_na_boot.privateRegistry = _na_boot.getPrivateRegistry()', '_na_boot.privateRegistry = type(_na_boot.splitConfig) == "table" and _na_boot.splitConfig.privateRegistry or _na_boot.getPrivateRegistry()', 1)
            piece = piece.replace('_na_boot.privateRoot = _na_boot.ensureTable(_na_boot.privateRegistry, "__nameless_admin_private")', 'do\n\tconst cfg = _na_boot.splitConfig\n\tconst root = type(cfg) == "table" and cfg.privateRoot\n\t_na_boot.privateRoot = type(root) == "table" and root or _na_boot.ensureTable(_na_boot.privateRegistry, "__nameless_admin_private")\n\tconst state = type(cfg) == "table" and cfg.state\n\tconst prev = rawget(_na_boot.privateRoot, "__NamelessAdminRuntimeState")\n\tif type(state) == "table" and type(prev) == "table" and prev ~= state and prev.session == state.session and (prev.loading == true or prev.loaded == true) then\n\t\treturn "__NA_SPLIT_DUPLICATE"\n\tend\nend', 1)
            piece = piece.replace('_na_env = _na_boot.ensureTable(_na_boot.privateRoot, "testing")', 'if type(_na_boot.splitConfig) == "table" and type(_na_boot.splitConfig.state) == "table" then\n\t_na_env = {}\n\t_na_boot.privateRoot.testing = _na_env\nelse\n\t_na_env = _na_boot.ensureTable(_na_boot.privateRoot, "testing")\nend', 1)
            piece = piece.replace('if naAlreadyLoaded() then\n\t_na_boot.installExistingMCPBridge()\n\treturn\nend', 'if naAlreadyLoaded() then\n\t_na_boot.installExistingMCPBridge()\n\treturn "__NA_SPLIT_DUPLICATE"\nend', 1)
            piece = piece.replace(
                '_na_boot.runtimeEnv = _na_boot.ensureTable(_na_env, "runtime")',
                '_na_boot.runtimeEnv = _na_boot.ensureTable(_na_env, "runtime")\n'
                '_na_boot.runtimeEnv._na_boot = _na_boot\n'
                '_na_boot.runtimeEnv._na_env = _na_env\n'
                '_na_boot.runtimeEnv._na_shared = _na_shared',
                1,
            )
        piece = piece.replace("NATestingVer = false", "NATestingVer = _na_boot.splitConfig.testing")
        piece = piece.replace('__NAKeySource = "Source.lua"', "__NAKeySource = _na_boot.splitConfig.sourceTag")
        piece = piece.replace(
            '\t\tor text:find("timeout", 1, true) ~= nil',
            '\t\tor text:find("timeout", 1, true) ~= nil\n'
            '\t\tor text:find("connectfail", 1, true) ~= nil\n'
            '\t\tor text:find("connect fail", 1, true) ~= nil\n'
            '\t\tor text:find("connection failed", 1, true) ~= nil\n'
            '\t\tor text:find("connection reset", 1, true) ~= nil\n'
            '\t\tor text:find("network is unreachable", 1, true) ~= nil\n'
            '\t\tor text:find("temporary failure", 1, true) ~= nil',
            1,
        )
        rebuilt.append(piece.splitlines())
    loader_version = write_boots(source, len(rebuilt))
    write_chunks(rebuilt, loader_version)
    print(f"wrote {len(rebuilt)} chunks to {COMMON}")
    print(f"source body: {len(body):,} lines; largest chunk: {max(map(len, rebuilt)):,} lines")


if __name__ == "__main__":
    main()
