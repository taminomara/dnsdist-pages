# dnsdist Lua pages example

Two pages of the dnsdist reference, [eBPF](https://www.dnsdist.org/reference/ebpf.html)
and [Key Value Store](https://www.dnsdist.org/reference/kvs.html), moved entirely
into Lua definition files: the API and the page prose. Each RST page is a title
and a single `autoobject`.

This is a variant of [dnsdist-stubs](https://github.com/taminomara/dnsdist-stubs),
which keeps page prose in RST and has one `autofunction` or `autoclass` per
object. The stubs and their conventions are
the same; see its README for how dnsdist's RST maps to stub syntax.

Ported from pdns commit `7514919` (2026-12-10).

## Layout

```
lua/            Definition files: the API and the page prose.
  ebpf.lua
  kvs.lua
  not_ported.lua  Empty declarations of types from other pages.
docs/           Sphinx project: one title and one `autoobject` per page.
example/        A user script that type-checks against `lua/`.
```

## Build

With [uv](https://docs.astral.sh/uv/) installed:

```console
$ make html    # builds into _build/html; warnings are errors
$ make serve   # serves on http://127.0.0.1:8000, rebuilds when docs/ or lua/ change
```

Without uv, install the dependencies from `pyproject.toml` and pass
`SPHINXBUILD=sphinx-build SPHINXAUTOBUILD=sphinx-autobuild` to `make`.

The first build downloads LuaLS 3.19.4, pinned with `lua_ls_version` in
`docs/conf.py`, into `~/.cache/sphinx-lua-ls`.

## How a page looks

The page prose is the description of a module declared at the top of the Lua
file:

```lua
--- @meta

--- These are all the functions, objects and methods related to the :doc:`dnsdist:advanced/ebpf`.
---
--- !doctype module
--- @class ebpf
local ebpf = {}

--- Return a new eBPF socket filter ...
function newBPFFilter(options) end
```

The RST page names that module. `:globals:` adds every function and class
declared in the same file, in source order:

```rst
eBPF functions and objects
==========================

.. autoobject:: ebpf
   :globals:
```

Class members are included because `docs/conf.py` sets `members` and
`undoc-members` in `lua_ls_default_options`. Without those defaults, the
page needs `:members:`, `:undoc-members:` and `:recursive:` as well.

## Known rough edges

- Every function and class signature starts with a `global` keyword.
- The index lists `ebpf` and `kvs` as modules, and editors see them as types:
  LuaLS only exports globals and types, so the module has to be a `@class`.
- The page title stays in RST. A heading inside the module description closes
  the page's section before the members, which then end up outside it.
- Members always follow the whole description, so headings and prose can't go
  between them. 16 of dnsdist's 26 reference pages have no subsections and fit
  this layout. The rest, such as `config.rst`, would need one Lua file and
  module per subsection, because `:globals:` picks objects by file.
