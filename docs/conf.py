project = "dnsdist Lua stubs example"
copyright = "PowerDNS.COM BV and its contributors"
author = "PowerDNS.COM BV and its contributors"

extensions = [
    "sphinx_lua_ls",
    "sphinx.ext.intersphinx",
]

# Same as in dnsdist's conf.py: lets pages use `.. autofunction::`
# without the `lua:` prefix.
primary_domain = "lua"

lua_ls_backend = "luals"
lua_ls_version = "3.19.4"
lua_ls_project_root = "../lua"
lua_ls_default_options = {
    "members": "",
    "undoc-members": "",
    "hide-self": "",
}

# Links to objects from pages this example doesn't port.
intersphinx_mapping = {
    "dnsdist": ("https://www.dnsdist.org/", None),
}
