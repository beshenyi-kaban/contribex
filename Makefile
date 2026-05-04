# CONTRIBEX build
COB     = cobc
COBFLAGS= -x -O2 -Wall -std=ibm-strict -I copybook
SRCDIR  = src
BINDIR  = bin

MODS = contrib-post vesting-calc loan-issue loan-amort rmd-calc \
       nav-price limit-check distrib-tax hardship forfeit \
       gl-post rebalance statement

BINS = $(addprefix $(BINDIR)/,$(MODS))

all: $(BINDIR) $(BINS)

$(BINDIR):
	mkdir -p $(BINDIR)

$(BINDIR)/%: $(SRCDIR)/%.cob
	$(COB) $(COBFLAGS) -o $@ $<

test: all
	./bin/contrib-post < data/SAMPLE.dat

clean:
	rm -rf $(BINDIR)

.PHONY: all clean test
