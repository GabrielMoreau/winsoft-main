
#
# Wireshark
#

SOFT:=Wireshark
REVISION:=1
URL1:=$(shell curl -s -L --connect-timeout 10 'https://www.wireshark.org/download.html' | sed -e 's/"/\n/g' | grep '^https://.*win64/Wireshark.*x64.exe' | head -1)
VERSION1:=$(shell basename "$(URL1)" | cut -f 2 -d '-')
EXE1:=Wireshark-$(VERSION1)-x64.exe

URL2:=http://www.win10pcap.org/download/$(shell curl -s -L --connect-timeout 10 'http://www.win10pcap.org/download/' | sed -e 's/["<>]/\n/g;' | grep -E '^Win10Pcap-v.*msi' | head -1)
VERSION2:=$(shell basename "$(URL2)" | sed -e 's/\.msi//; s/-v/-/;' | cut -f 2 -d '-')
EXE2:=Win10Pcap-v$(VERSION2).msi

VERSION:=$(VERSION1).$(shell echo "$(VERSION2)" | sed -e 's/\.//g;')

IT_TEAM:=IT Support
LOGDIR:=%WINDIR%\\Logs


.PHONY: all check-version check-unrealized check-exe clean control next version wget checksum

all: check-version check-exe $(SOFT)_$(VERSION)-$(REVISION)_x64.zip ocs

sinclude ../_common/conf.mk

# OCS configuration
OCS_SEARCH:=$(SOFT)

check-version:
	@echo $(VERSION1) | grep -Eq '^[[:digit:]][\.[:digit:]]+[[:digit:]]$$' || (echo 'VERSION1 is undefined' > /dev/stderr ; exit 1)
	@echo $(VERSION2) | grep -Eq '^[[:digit:]][\.[:digit:]]*$$' || (echo 'VERSION2 is undefined' > /dev/stderr ; exit 1)

check-unrealized: check-version
	@if grep -q '[[:space:]]$(EXE1)$$' checksum.txt && grep -q '[[:space:]]$(EXE2)$$' checksum.txt; then echo 'Ok'; else echo 'Warning: Updates not performed for $(SOFT) version $(VERSION)'; fi

clean:
	rm -rf $(SOFT)_$(VERSION)-$(REVISION)_x64.zip tmp resources

version:
	@echo "VERSION: $(VERSION)"
	@echo "VERSION1: $(VERSION1)"
	@echo "URL1: $(URL1)"
	@echo "EXE1: $(EXE1)"
	@echo "VERSION2: $(VERSION2)"
	@echo "URL2: $(URL2)"
	@echo "EXE2: $(EXE2)"

checksum: check-version
	@mkdir -p tmp
	@(cd tmp ; \
		grep -q "^$$(shasum -a 256 $(EXE1))$$" ../checksum.txt || { shasum -a 256 "$(EXE1)" | sed -e 's#tmp/##;' >> ../checksum.txt ; } ; \
		grep -q "^$$(shasum -a 256 $(EXE2))$$" ../checksum.txt || { shasum -a 256 "$(EXE2)" | sed -e 's#tmp/##;' >> ../checksum.txt ; } ; \
		)
	@if [ $$(( $$(date '+%s') - $$(stat -c '%Y' checksum.txt) )) -lt 60 ]; then tail -6 checksum.txt; fi

wget: tmp/$(EXE1)

tmp/$(EXE1):
	@mkdir -p tmp
	@(cd tmp ; \
		rm -f Wireshark*.exe ; \
		curl -# -L --connect-timeout 10 -o "$(EXE1)" "$(URL1)" ; \
		grep -q "^$$(shasum -a 256 $(EXE1))$$" ../checksum.txt || echo "Error: bad checksum for binary $(EXE1)" ; \
		)

tmp/$(EXE2):
	@mkdir -p tmp
	@(cd tmp ; \
		rm -f Win10Pcap*.msi ; \
		curl -# -L --connect-timeout 10 -o "$(EXE2)" "$(URL2)" ; \
		grep -q "^$$(shasum -a 256 $(EXE2))$$" ../checksum.txt || echo "Error: bad checksum for binary $(EXE2)" ; \
		)

check-exe: tmp/$(EXE1) tmp/$(EXE2)
	@(cd tmp ; \
		file $(EXE1) | grep -q "Nullsoft Installer self-extracting archive" || { echo "Error: bad format for binary $(EXE1)" 1>&2 ; exit 12; } ; \
		which peres >/dev/null && { peres -v $(EXE1) 2> /dev/null | grep -q "^Product Version:[[:space:]]*$(VERSION1)" || { echo "Error: bad version for binary $(EXE)" 1>&2 ; exit 12; } ; } ;\
		)
	@(cd tmp ; \
		file $(EXE2) | grep -q "MSI Installer.*Subject: Win10Pcap" || { echo "Error: bad format for binary $(EXE2)" 1>&2 ; exit 12; } ; \
		#which peres >/dev/null && { peres -v $(EXE1) 2> /dev/null | grep -q "^Product Version:[[:space:]]*$(VERSION1)" || { echo "Error: bad version for binary $(EXE)" 1>&2 ; exit 12; } ; } ;\
		)

tmp/install.bat: install.bat Makefile tmp/$(EXE1) tmp/$(EXE2)
	@mkdir -p tmp
	@sed -e 's/__VERSION1__/$(VERSION1)/; s/__VERSION2__/$(VERSION2)/; s#__LOGDIR__#$(LOGDIR)#;' $< > $@

tmp/winsoft-config.ini: winsoft-config.ini Makefile tmp/$(EXE)
	@mkdir -p tmp
	@sed -e 's/__VERSION__/$(VERSION1)/;' $< > $@

%.zip: Makefile tmp/install.bat post-install.ps1 tmp/winsoft-config.ini tmp/$(EXE1) tmp/$(EXE2)
	@rm -f $@
	@zip -Xr ./$@ post-install.ps1
	@(cd tmp; zip -Xr ../$@ install.bat winsoft-config.ini $(EXE1) $(EXE2))
	@chmod ugo+rw $@

# 7z l nmap-7.12-setup.exe  | grep winpcap | awk '{print $5}'
# 7z -y e nmap-7.12-setup.exe winpcap-nmap-4.13.exe  > /dev/null
