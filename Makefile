
PROJECT   = udevmem
VERSION   = 0.0.0
BUILDDIR  = build
HDRSDIR	  = src
SRCSDIR	  = src
# HDRSDIRS  := $(shell find $(HDRSDIR) -type f -name "*.h" -exec dirname {} \; | sort -u)
# HDRSDIRS := $(shell find $(HDRSDIR) -type f -name "*.h" -not -path "$(BUILDDIR)/*" -exec dirname {} + | sort -u)
SRCS      := $(shell find $(SRCSDIR) -type f -name '*.c')
OBJS      := $(patsubst $(SRCSDIR)/%.c, $(BUILDDIR)/%.o, $(SRCS))
DEPS      := $(patsubst $(SRCSDIR)/%.c, $(BUILDDIR)/%.d, $(SRCS))
TARGET    = $(PROJECT)

PREFIX    ?= /usr
DESTDIR   ?=

BINDIR    = $(PREFIX)/bin
SBINDIR   = $(PREFIX)/sbin
LIBDIR    = $(PREFIX)/lib
INCLUDEDIR= $(PREFIX)/include
DATADIR   = $(PREFIX)/share/$(PROJECT)

CC        ?= gcc
override CFLAGS    += -O2 -Wall -Wextra
# CFLAGS    += $(addprefix -I ,$(HDRSDIRS))
override CPPFLAGS  += -MMD -MP -I $(HDRSDIR)
LDFLAGS   ?=
LDLIBS	  ?=

-include $(DEPS)

.PHONY: all clean install uninstall

all: $(TARGET)

$(TARGET): $(OBJS)
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $^ $(LDLIBS)

$(BUILDDIR)/%.o: $(SRCSDIR)/%.c | $(BUILDDIR)
	$(CC) $(CPPFLAGS) $(CFLAGS) -c -o $@ $<

$(BUILDDIR):
	@mkdir -p $@

install: all
	install -D -m 0755 $(TARGET) $(DESTDIR)$(BINDIR)/$(TARGET)

	# install -D -m 0644 lib$(PROJECT).so $(DESTDIR)$(LIBDIR)/lib$(PROJECT).so
	
	# install -D -m 0644 include/*.h $(DESTDIR)$(INCLUDEDIR)/$(PROJECT)/
	
	# install -D -m 0644 config.ini $(DESTDIR)$(DATADIR)/config.ini

uninstall:
	rm -f $(DESTDIR)$(BINDIR)/$(TARGET)
	# rm -f $(DESTDIR)$(DATADIR)/config.ini
	# rmdir -p $(DESTDIR)$(DATADIR) 2>/dev/null || true

clean:
	@rm -rf $(BUILDDIR) $(TARGET)