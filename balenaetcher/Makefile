
#
# BalenaEtcher
#

SOFT:=BalenaEtcher
USERAGENT:=Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:122.0) Gecko/20100101 Firefox/122.0
VERSION:=$(shell curl -s -L --connect-timeout 10 'https://github.com/balena-io/etcher/releases/latest' --user-agent "$(USERAGENT)" | sed 's/</\n/g;' | grep '^meta property.*og:title' | cut -f 4 -d ' ' | sed -e 's/^v//;')
REVISION:=1
# https://github.com/balena-io/etcher/releases/download/v2.1.10/balenaEtcher-win32-x64-2.1.10.zip
# https://github.com/balena-io/etcher/releases/download/v2.1.12/Etcher-win32-x64-2.1.12.zip
URL:=https://github.com/balena-io/etcher/releases/download/v$(VERSION)/Etcher-win32-x64-$(VERSION).zip

EXE:=Etcher-win32-x64-$(VERSION).zip
REG_SEARCH:=balenaEtcher

IT_TEAM:=IT Support
LOGDIR:=%WINDIR%\\Logs


.PHONY: all check-version check-unrealized check-exe clean control next version wget checksum

all: check-version check-exe $(SOFT)_$(VERSION)-$(REVISION)_x64.zip ocs

sinclude ../_common/conf.mk

# OCS configuration
OCS_SEARCH:=balenaEtcher
OCS_DURATION:=$(OCS_DURATION_LONG)
OCS_MESSAGE:=$(OCS_MESSAGE_LONG)

check-version:
	@echo $(VERSION) | grep -Eq '^[[:digit:]][\.[:digit:]]+[[:digit:]]$$' || (echo 'VERSION is undefined' > /dev/stderr ; exit 11)

check-unrealized: check-version
	@if grep -q '[[:space:]]$(EXE)$$' checksum.txt; then echo 'Ok'; else echo 'Warning: Updates not performed for $(SOFT) version $(VERSION)'; fi

clean:
	rm -rf $(SOFT)_$(VERSION)-$(REVISION)_x64.zip tmp resources

version:
	@echo "VERSION: $(VERSION)"
	@echo "URL: $(URL)"
	@echo "EXE: $(EXE)"

checksum: check-version
	@mkdir -p tmp
	@(cd tmp ; \
		grep -q "^$$(shasum -a 256 $(EXE))$$" ../checksum.txt && exit ; \
		shasum -a 256 "$(EXE)" | sed -e 's#tmp/##;' >> ../checksum.txt ; \
		tail -3 ../checksum.txt ; \
		)

wget: tmp/$(EXE)

tmp/$(EXE):
	@mkdir -p tmp
	@(cd tmp ; \
		rm -f *.exe *.msi 2>/dev/null ; \
		curl -# -L --connect-timeout 10 -o "$(EXE)" "$(URL)" ; \
		file $(EXE) | grep -q "Zip archive data" || echo "Error: bad format for binary $(EXE)" ; \
		grep -q "^$$(shasum -a 256 $(EXE))$$" ../checksum.txt || echo "Error: bad checksum for binary $(EXE)" ; \
		)

tmp/BalenaEtcher/Etcher.exe: tmp/$(EXE)
	@rm -rf tmp/BalenaEtcher 2>/dev/null
	@mkdir -p tmp/BalenaEtcher
	@file "tmp/$(EXE)" | grep -q 'Zip archive data' || { echo "Error: bad format for binary $(EXE)" 1>&2 ; exit 12; }
	@unzip -q "tmp/$(EXE)" -d tmp/BalenaEtcher || echo "Warning: strange thing in $(EXE)"
	@touch "tmp/BalenaEtcher/Etcher.exe"

check-exe: tmp/BalenaEtcher/Etcher.exe
	@(cd tmp; \
		file $(EXE) | grep -q "Zip archive data" || { echo "Error: bad format for binary $(EXE)" 1>&2 ; exit 12; }; \
		file 'BalenaEtcher/Etcher.exe' | grep -q "PE32+ executable" || { echo "Error: bad format for binary BalenaEtcher/Etcher.exe" 1>&2 ; exit 12; }; \
		which peres >/dev/null && { peres -v 'BalenaEtcher/Etcher.exe' 2> /dev/null | grep -q "^Product Version:[[:space:]]*$(VERSION)" || { echo "Error: bad version for binary BalenaEtcher/Etcher.exe" 1>&2 ; exit 12; } ; } ;\
		)

tmp/install.bat: install.bat Makefile tmp/$(EXE)
	@mkdir -p tmp
	@sed -e 's/__VERSION__/$(VERSION)/; s#__LOGDIR__#$(LOGDIR)#;' $< > $@

tmp/winsoft-config.ini: winsoft-config.ini Makefile tmp/$(EXE)
	@mkdir -p tmp
	@sed -e 's/__VERSION__/$(VERSION)/; s/__REG_SEARCH__/$(REG_SEARCH)/;' $< > $@

%.zip: Makefile tmp/install.bat pre-install.ps1 post-install.ps1 tmp/winsoft-config.ini tmp/$(EXE) uninstall.bat tmp/BalenaEtcher/Etcher.exe
	@rm -f $@
	@zip -Xr $@ uninstall.bat pre-install.ps1 post-install.ps1
	@(cd tmp; zip --quiet -r ../$@ install.bat winsoft-config.ini BalenaEtcher)
	@chmod ugo+rw $@
	@echo -n '  Zip / Number of files: '; unzip -t $@ | grep 'OK' | wc -l
