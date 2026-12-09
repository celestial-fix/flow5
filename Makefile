# flow5 - top-level convenience Makefile
#
# Compiler and linker settings stay in the qmake project files. This
# Makefile only drives the modules in dependency order:
#
#     XFoil-lib -> flow5-lib -> flow5-io-lib -> flow5-app
#
# The application is therefore always compiled and linked after the
# internal libraries have finished building.
#
# Usage:
#   make                    # release build
#   make -j4                # parallel build; the app still waits for the libs
#   make libs               # build the libraries only
#   make app                # build the libraries, then the application
#   make CONFIG=debug       # debug build
#   make clean
#   make distclean
#
# Override the tools if they are not on PATH:
#   make QMAKE=/path/to/qmake SUBMAKE=nmake
#
# On Windows/MSVC, qmake emits nmake makefiles. SUBMAKE is detected
# automatically from the qmake spec, but can always be overridden.

QMAKE   ?= qmake
CONFIG  ?= release

ifeq ($(OS),Windows_NT)
    QMAKE_XSPEC := $(shell $(QMAKE) -query QMAKE_XSPEC)
    ifneq (,$(findstring msvc,$(QMAKE_XSPEC)))
        SUBMAKE ?= nmake
    else
        SUBMAKE ?= $(MAKE)
    endif
else
    SUBMAKE ?= $(MAKE)
endif

QMAKE_FLAGS ?= CONFIG+=$(CONFIG)

MODULES := XFoil-lib flow5-lib flow5-io-lib
APP     := flow5-app

.PHONY: all app libs clean distclean $(MODULES) $(APP)

all: app

libs: $(MODULES)

app: flow5-app

XFoil-lib:
	@echo "==> Building XFoil-lib"
	cd XFoil-lib && $(QMAKE) XFoil-lib.pro $(QMAKE_FLAGS)
	+cd XFoil-lib && $(SUBMAKE)

flow5-lib: XFoil-lib
	@echo "==> Building flow5-lib"
	cd flow5-lib && $(QMAKE) flow5-lib.pro $(QMAKE_FLAGS)
	+cd flow5-lib && $(SUBMAKE)

flow5-io-lib: flow5-lib
	@echo "==> Building flow5-io-lib"
	cd flow5-io-lib && $(QMAKE) flow5-io-lib.pro $(QMAKE_FLAGS)
	+cd flow5-io-lib && $(SUBMAKE)

flow5-app: flow5-io-lib
	@echo "==> Building flow5-app (application binary)"
	cd flow5-app && $(QMAKE) flow5-app.pro $(QMAKE_FLAGS)
	+cd flow5-app && $(SUBMAKE)

clean:
	-@cd XFoil-lib && $(SUBMAKE) clean
	-@cd flow5-lib && $(SUBMAKE) clean
	-@cd flow5-io-lib && $(SUBMAKE) clean
	-@cd flow5-app && $(SUBMAKE) clean

distclean: clean
	-@$(RM) XFoil-lib/Makefile* XFoil-lib/.qmake.stash
	-@$(RM) flow5-lib/Makefile* flow5-lib/.qmake.stash
	-@$(RM) flow5-io-lib/Makefile* flow5-io-lib/.qmake.stash
	-@$(RM) flow5-app/Makefile* flow5-app/.qmake.stash
