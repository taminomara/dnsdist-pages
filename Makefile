SPHINXBUILD     ?= uv run sphinx-build
SPHINXAUTOBUILD ?= uv run sphinx-autobuild
SPHINXOPTS      ?=
PORT            ?= 8000
BUILDDIR        ?= _build

.PHONY: html serve clean

html:
	$(SPHINXBUILD) -b html -W --keep-going $(SPHINXOPTS) docs $(BUILDDIR)/html

# Stubs live outside docs/, so lua/ is watched explicitly.
serve:
	$(SPHINXAUTOBUILD) -b html --watch lua --port $(PORT) $(SPHINXOPTS) docs $(BUILDDIR)/html

clean:
	rm -rf $(BUILDDIR)
