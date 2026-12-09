CARGO ?= cargo
CARGO_TARGET_DIR ?= target
GUI ?= 1
DESTDIR ?=

release_dir := $(CARGO_TARGET_DIR)/release
bindir := $(DESTDIR)/usr/bin
systemd_dir := $(DESTDIR)/usr/lib/systemd/system
datadir := $(DESTDIR)/usr/share
service_file := $(systemd_dir)/snx-rs.service
desktop_file := $(datadir)/applications/snx-rs-gui.desktop
icon_dir := $(datadir)/icons/hicolor/symbolic/apps

binaries := snx-rs snxctl
build_args := -p snx-rs -p snxctl
install_assets := package/snx-rs.service

ifeq ($(GUI),1)
binaries += snx-rs-gui
build_args += -p snx-rs-gui --features snx-rs-gui/mobile-access
install_assets += package/snx-rs-gui.desktop
icons := $(wildcard package/icons/snx-rs-*.svg)
endif

.PHONY: all install uninstall

all:
	$(CARGO) build --locked --release --target-dir "$(CARGO_TARGET_DIR)" $(build_args)

install: $(install_assets) $(icons)
	@for binary in $(binaries); do \
		if [ ! -x "$(release_dir)/$$binary" ]; then \
			printf '%s\n' "Missing $(release_dir)/$$binary. Run make GUI=$(GUI) first." >&2; \
			exit 1; \
		fi; \
	done
	install -Dm755 -t "$(bindir)" $(foreach binary,$(binaries),"$(release_dir)/$(binary)")
	install -Dm644 package/snx-rs.service "$(service_file)"
ifeq ($(GUI),1)
	install -Dm644 package/snx-rs-gui.desktop "$(desktop_file)"
	install -Dm644 -t "$(icon_dir)" $(icons)
endif

uninstall:
	rm -f -- $(foreach binary,$(binaries),"$(bindir)/$(binary)") "$(service_file)"
ifeq ($(GUI),1)
	rm -f -- "$(desktop_file)" $(foreach icon,$(notdir $(icons)),"$(icon_dir)/$(icon)")
endif

