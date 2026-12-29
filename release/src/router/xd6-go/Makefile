# Tailscale and dnscrypt-proxy for the XD6 fork.
#
# Both are Go programs and neither source is in the firmware tree. The Go
# toolchain and the two source archives are downloaded here and checked
# against the SHA256 sums below; Go checks the modules against go.sum.

GO_VER := 1.27.5
GO_SHA := 174b28eaedab04ef98bf14ee72d24122d14f66fcde618c76028b61d9f88fff91
TS_VER := 1.106.8
TS_SHA := 03f7b9839044999983fdf4fa7e81136c8e7c4c192506fba1dc46b6dfcc71e662
DC_VER := 2.1.22
DC_SHA := 3ac00a25fa45aeebd67bc9f748c33d650f66e2e1d4ab1b568c0e1e18dac7a75c

# Tailscale is built from nothing and these features are added back: what a
# router needs to join a tailnet, route its LAN and act as an exit node.
TS_FEATURES := osrouter,nattraversal,udptransport,iptables,advertiseroutes,advertiseexitnode,useroutes,useexitnode,bakedroots,dns,dnsresolvecache,portmapper,cachenetmap,health,ipnbus,syslog,peerapiserver,peerapiclient,listenrawdisco,gro,c2n,tailnetlock

W := $(CURDIR)/work
GO := $(W)/go/bin/go
# The build host runs the compiler; the router is a 32-bit ARMv7 with VFP.
GOENV := env -u LD_LIBRARY_PATH HOME=$(W) GOPATH=$(W)/gopath GOCACHE=$(W)/gocache GOTOOLCHAIN=local CGO_ENABLED=0
CROSS := GOOS=linux GOARCH=arm GOARM=7

# $(1) file, $(2) URL, $(3) SHA256
fetch = env -u LD_LIBRARY_PATH curl -fsSL --retry 3 -o $(1) $(2) && echo "$(3)  $(1)" | sha256sum -c -

all: tailscaled dnscrypt-proxy

$(GO):
	mkdir -p $(W)
	$(call fetch,$(W)/go.tgz,https://go.dev/dl/go$(GO_VER).linux-amd64.tar.gz,$(GO_SHA))
	tar -xzf $(W)/go.tgz -C $(W)
	$(RM) $(W)/go.tgz
	touch $@

tailscaled: $(GO)
	$(call fetch,$(W)/ts.tgz,https://github.com/tailscale/tailscale/archive/refs/tags/v$(TS_VER).tar.gz,$(TS_SHA))
	tar -xzf $(W)/ts.tgz -C $(W)
	$(RM) $(W)/ts.tgz
	cd $(W)/tailscale-$(TS_VER) && \
	tags=ts_include_cli,$$($(GOENV) $(GO) run ./cmd/featuretags --min --add=$(TS_FEATURES)) && \
	$(GOENV) $(CROSS) $(GO) build -trimpath -tags "$$tags" \
		-ldflags "-s -w -X tailscale.com/version.longStamp=$(TS_VER)-xd6 -X tailscale.com/version.shortStamp=$(TS_VER)" \
		-o $(CURDIR)/$@ ./cmd/tailscaled

dnscrypt-proxy: $(GO)
	$(call fetch,$(W)/dc.tgz,https://github.com/DNSCrypt/dnscrypt-proxy/archive/refs/tags/$(DC_VER).tar.gz,$(DC_SHA))
	tar -xzf $(W)/dc.tgz -C $(W)
	$(RM) $(W)/dc.tgz
	cd $(W)/dnscrypt-proxy-$(DC_VER)/dnscrypt-proxy && \
	$(GOENV) $(CROSS) $(GO) build -trimpath -ldflags "-s -w" -o $(CURDIR)/$@ .

install: all
	install -d $(INSTALLDIR)/usr/sbin
	install -m 0755 tailscaled dnscrypt-proxy $(INSTALLDIR)/usr/sbin
	# One binary holds the daemon and the command line tool.
	ln -sf tailscaled $(INSTALLDIR)/usr/sbin/tailscale

clean:
	# The Go module cache is read-only.
	[ ! -d $(W) ] || chmod -R u+w $(W)
	$(RM) -r $(W) tailscaled dnscrypt-proxy

.PHONY: all install clean
