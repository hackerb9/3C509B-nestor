# This Makefile can be used by GNU make, MS nmake, or Watcom WMAKE.
# (Watcom requires 'WMAKE -u' to handle backslash and SUFFIXES)

all: 3c509.com			 | haswasm

OBJECTS=head.o 3c509.o tail.o
# Note: WMAKE disagrees with GNU Make on what $< and $^ mean.

.SUFFIXES: .asm
.asm.o:
	wasm -q $*

3c509.com: $(OBJECTS)
	wlink   option quiet  format dos com  \
			option map  \
		name $@  file {$(OBJECTS)}

# Note: WMAKE doesn't allow ".symbolic" to be PHONY or a target.
clean:
	rm -f *.o
	rm -f *.err
	rm -f *.map
	rm -f 3c509.com
	rm -f tasm/*.OBJ tasm/*.LST tasm/*.MAP
	rm -f tasm/3C509.COM


# An order-only prerequisite to make sure we have wasm installed
.PHONY: haswasm
haswasm: 			# Just make sure we can run wasm
	@if ! type wasm >/dev/null; then \
		echo "ERROR: Wacom assembler (wasm) not found." >&2; \
		echo "Please install OpenWacom and"  \
		     "add the ow2/bin directory to your PATH" >&2; \
		exit 1; \
	fi



## Alternative compilation via DOSBOX and tasm/TASM.EXE.
## This will _not_ be byte identical with Wacom's WASM.
## (See also: tasm/MAKEFILE).
.PHONY: tasm
tasm: tasm/3C509.COM
tasm/3C509.COM: *.asm
	cd tasm; \
	dosbox -c "MOUNT C: ." -c "C:" -c "MAKE" -c "IF EXIST 3C509.COM EXIT"

