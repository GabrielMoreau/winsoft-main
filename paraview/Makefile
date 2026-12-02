
#
# ParaView
#

SOFT:=ParaView
SHORTVERSION:=$(shell curl -s -L --connect-timeout 10 'https://www.paraview.org/files/listing.txt' | grep "/v.*/ParaView.*\.msi[[:space:]]" | grep -E -v -- '-(RC[[:digit:]]*|MPI)-' | cut -f 2 -d '/' | grep '^v' | sed -e 's/^v//;' | uniq | sort -V | tail -1)
VERSION:=$(shell curl -s -L --connect-timeout 10 'https://www.paraview.org/files/listing.txt' | grep "/v.*/ParaView.*\.msi[[:space:]]" | awk '{print $$1}' | grep -E -v -- '-(RC[[:digit:]]*|MPI)-' | xargs -r -n 1 basename | cut -f 2 -d '-' | sort -V  | tail -1)
REVISION:=1
EXE:=$(shell curl -s -L --connect-timeout 10 'https://www.paraview.org/files/listing.txt' | grep "/v$(SHORTVERSION)/ParaView-$(VERSION)-Windows.*\.msi[[:space:]]" | awk '{print $$1}' | grep -E -v -- '-(RC[[:digit:]]*|MPI)-' | sort | head -1 | sed -e 's#[[:space:]]#/#g;' | cut -f 3 -d '/')
URL:=https://www.paraview.org/paraview-downloads/download.php?submit=Download&version=v$(SHORTVERSION)&type=binary&os=Windows&downloadFile=$(EXE)

# https://www.paraview.org/paraview-downloads/download.php?submit=Download&version=v5.11&type=binary&os=Windows&downloadFile=ParaView-5.11.0-Windows-Python3.9-msvc2017-AMD64.msi
REG_SEARCH:=$(SOFT)

IT_TEAM:=IT Support
LOGDIR:=%WINDIR%\\Logs


.PHONY: all check-version check-unrealized check-exe clean control next version wget checksum

all: check-version check-exe $(SOFT)_$(VERSION)-$(REVISION)_x64.zip ocs

sinclude ../_common/conf.mk

# OCS configuration
OCS_SEARCH:=$(SOFT)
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
	@echo "SHORTVERSION: $(SHORTVERSION)"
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
		file $(EXE) | grep -q "Composite Document File V2 Document, Little Endian.*Subject: ParaView, Author: Kitware, Inc" || echo "Error: bad format for binary $(EXE)" ; \
		grep -q "^$$(shasum -a 256 $(EXE))$$" ../checksum.txt || echo "Error: bad checksum for binary $(EXE)" ; \
		)

check-exe: tmp/$(EXE)
	@(cd tmp ; \
		file $(EXE) | grep -q "Composite Document File V2 Document, Little Endian.*Subject: ParaView, Author: Kitware, Inc" || { echo "Error: bad format for binary $(EXE)" 1>&2 ; exit 12; } ; \
		)

tmp/install.bat: install.bat Makefile tmp/$(EXE)
	@mkdir -p tmp
	@sed -e 's/__VERSION__/$(VERSION)/; s#__LOGDIR__#$(LOGDIR)#; s/__QEXEADMIN__/$(QEXEADMIN)/; s/__EXE__/$(EXE)/;' $< > $@

tmp/winsoft-config.ini: winsoft-config.ini Makefile tmp/$(EXE)
	@mkdir -p tmp
	@sed -e 's/__VERSION__/$(VERSION)/; s/__REG_SEARCH__/$(REG_SEARCH)/;' $< > $@

%.zip: Makefile tmp/install.bat pre-install.ps1 post-install.ps1 tmp/winsoft-config.ini tmp/$(EXE)
	@rm -f $@
	@zip -Xr ./$@ pre-install.ps1 post-install.ps1
	@(cd tmp; zip -Xr ../$@ install.bat winsoft-config.ini $(EXE))
	@chmod ugo+rw $@
