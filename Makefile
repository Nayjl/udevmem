
PROJECT     = plusplus
VERSION     = 0.0.0
BUILDDIR    = build
HDRSDIR	    = src
SRCSDIR	    = src
LANG_SELECT = c
DEBUG		?= y

BUILD_LIB   ?= n
LIB_NAME	:= mylib
LIBTARGET 	= lib$(LIB_NAME).so
SO_MAJOR  	?= 1
SO_VER    	= $(SO_MAJOR).0.0

# HDRSDIRS    := $(shell find $(HDRSDIR) -type f -name "*.h" -exec dirname {} \; | sort -u)
# HDRSDIRS    := $(shell find $(HDRSDIR) -type f -name "*.h" -not -path "$(BUILDDIR)/*" -exec dirname {} + | sort -u)
SRCS        := $(shell find $(SRCSDIR) -type f -name '*.$(LANG_SELECT)')
OBJS        := $(patsubst $(SRCSDIR)/%.$(LANG_SELECT), $(BUILDDIR)/%.o, $(SRCS))
DEPS        := $(patsubst $(SRCSDIR)/%.$(LANG_SELECT), $(BUILDDIR)/%.d, $(SRCS))
# SRCS      := $(shell find $(SRCDIR) -type f -name '*.c')
# OBJS      := $(SRCS:$(SRCDIR)/%.c=$(BUILDDIR)/%.o)
# DEPS      := $(OBJS:.o=.d)

# === Qt CONFIGURATION ===
# QT_MODULES ?= Qt5Core Qt5Widgets
# QT_CFLAGS  := $(shell pkg-config --cflags $(QT_MODULES) 2>/dev/null)
# QT_LIBS    := $(shell pkg-config --libs   $(QT_MODULES) 2>/dev/null)
# ifeq ($(QT_CFLAGS),)
#     $(error Qt dev packages not found. Install: sudo apt install qtbase5-dev pkg-config)
# endif
# ========================

CFLAGS    ?= -Wall -Wextra -std=c11
CXXFLAGS  ?= -Wall -Wextra -std=c++17
CC        ?= gcc
CXX 	  ?= g++
LDFLAGS   ?=
LDLIBS	  ?= # $(QT_LIBS)
CPPFLAGS  ?= -MMD -MP

CPPFLAGS  += -I$(HDRSDIR) # $(QT_CFLAGS)
# CPPFLAGS  += $(addprefix -I ,$(HDRSDIRS))

ifeq ($(DEBUG),y)
    CFLAGS    += -O0 -g
	CXXFLAGS  += -O0 -g
else
	CFLAGS    += -O2
	CXXFLAGS  += -O2
endif

ifeq ($(BUILD_LIB),y)
    CFLAGS    += -fPIC
	CXXFLAGS  += -fPIC
endif

ifeq ($(LANG_SELECT),c)
    COMPITYATOR_CCXX    := $(CC)
    BASE_FLAGS  		:= $(CFLAGS)
else
    COMPITYATOR_CCXX    := $(CXX)
    BASE_FLAGS  		:= $(CXXFLAGS)
endif

DESTDIR   	?=
PREFIX    	?= /usr
BINDIR    	= $(PREFIX)/bin
SBINDIR   	= $(PREFIX)/sbin
LIBDIR    	= $(PREFIX)/lib
INCLUDEDIR	= $(PREFIX)/include
DATADIR   	= $(PREFIX)/share/$(PROJECT)

TARGET      = $(PROJECT)

-include $(DEPS)

.PHONY: all clean install uninstall

ifeq ($(BUILD_LIB),y)
	all: lib
else
	all: $(TARGET)
endif

$(TARGET): $(OBJS)
	$(COMPITYATOR_CCXX) $(BASE_FLAGS) $(LDFLAGS) -o $@ $^ $(LDLIBS)
$(BUILDDIR)/%.o: $(SRCSDIR)/%.$(LANG_SELECT) | $(BUILDDIR)
	$(COMPITYATOR_CCXX) $(CPPFLAGS) $(BASE_FLAGS) -c -o $@ $<
$(BUILDDIR):
	@mkdir -p $@

install: all
	install -D -m 0755 $(TARGET) $(DESTDIR)$(BINDIR)/$(TARGET)
uninstall:
	rm -f $(DESTDIR)$(BINDIR)/$(TARGET)
	# rm -f $(DESTDIR)$(DATADIR)/config.ini
	# rmdir -p $(DESTDIR)$(DATADIR) 2>/dev/null || true

lib: $(LIBTARGET).$(SO_VER)
$(LIBTARGET).$(SO_VER): $(OBJS)
	$(COMPITYATOR_CCXX) $(BASE_FLAGS) $(LDFLAGS) -shared -Wl,-soname,$(LIBTARGET).$(SO_MAJOR) -o $@ $^ $(LDLIBS)
# $(LIBTARGET): $(LIBTARGET).$(SO_MAJOR)
# 	@ln -sf $< $@
# $(LIBTARGET).$(SO_MAJOR): $(LIBTARGET).$(SO_VER)
# 	@ln -sf $< $@

.PHONY: install_lib uninstall_lib

install_lib:
	install -D -m 0755 $(LIBTARGET).$(SO_VER) $(DESTDIR)$(PREFIX)/lib/$(LIBTARGET).$(SO_VER)
	cd $(DESTDIR)$(PREFIX)/lib && ln -sf $(LIBTARGET).$(SO_VER) $(LIBTARGET).$(SO_MAJOR)
	cd $(DESTDIR)$(PREFIX)/lib && ln -sf $(LIBTARGET).$(SO_MAJOR) $(LIBTARGET)
uninstall_lib:
	@rm -fv $(DESTDIR)$(PREFIX)/lib/$(LIBTARGET).$(SO_VER) \
		$(DESTDIR)$(PREFIX)/lib/$(LIBTARGET).$(SO_MAJOR) \
		$(DESTDIR)$(PREFIX)/lib/$(LIBTARGET)

clean:
	@rm -rf $(BUILDDIR)/* $(TARGET) $(LIBTARGET) $(LIBTARGET).$(SO_MAJOR) $(LIBTARGET).$(SO_VER)
