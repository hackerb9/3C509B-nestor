(TL;DR? Download [3C509.COM](3c509.com?raw=true) driver and [3ccfg.exe](3c5x9x/3ccfg.exe?raw=true) configuration).

# 3C509B-nestor
8086 Driver for 3COM Etherlink III 3C509**B** cards 

Here is a driver and a configuration program for the 3C509B family of network interface cards (NICs) which work in IBM PC and XT hardware.

## Quick start

Download:

* [3c509.com Driver](3c509.com?raw=true)
* [3ccfg.exe Configuration](3c5x9x/3ccfg.exe?raw=true)

Use:
```DOS
3ccfg.exe configure /int:3 /optimize:dos /modem:none /pnp:disabled /xcvr:auto
3c509.exe 0x60
```

## History

<img align="right" width="25%" src="README.md.d/3Com_3C509BC_Ethernet_NIC.jpg">

The widespread and easily available 3COM 3C509B network interface card
was released in 1994 and advertised as requiring a 16-bit ISA bus. For
decades it was believed to be incompatible with the 8-bit ISA bus
found on older computers such as the IBM PC and XT. However, it turned
out that the limitation was from the driver software which uses
assembly opcodes found in the 80286 processor.

[Nestor](http://www.vcfed.org/forum/member.php?12204-nestor) a.k.a.
[Distwave](http://ibmps1.wordpress.com/) of
[VCFed.org](http://www.vcfed.org/) took the time in 2012 to replace
all the 286 specific assembly instructions with [generic 8086
code](http://www.vcfed.org/forum/showthread.php?30537-Feeling-lucky-is-the-3c509B-compatible-with-8088-using-NE1000-drivers&p=224266#post224266).
Nestor used the packet driver source code from
[crynwr.com](http://web.archive.org/web/*/http://www.crynwr.com/drivers/),
which was released under the GNU GPL license.

However, while Nestor's driver worked, it required that some cards
have their IRQ and other parameters preconfigured on a 286 machine.
The 3Com configuration program, 3C5X9CFG.EXE, would die claiming no
card was in the machine.

In 2019, [Predator99][] fixed the problem using DOS DEBUG so
configuration works on 8088 and 8086 machine. The resulting
executable, now called [3ccfg.exe](3c5x9x/3ccfg.exe?raw=true)), was
still a large file due to the MEWEL text menu interface and had to be
compressed with PKLITE to fit on a 360K floppy disk. The large size of
the config program meant computers with ≤256K of RAM or single-sided
(180K) floppy drives could not use it. In 2026, [gpdm][] used an LLM
to create a completely new, command-line only configuration program
weighing in at only 25K. Unfortunately, it does not seem to work quite
yet.

[Predator99]: https://forum.vcfed.org/index.php?threads/feeling-lucky-is-the-3c509b-compatible-with-8088-using-ne1000-drivers.31091/post-897228


### Purpose of this repository

This repository is mainly meant as a secondary location to hold the
source code for Nestor's modified driver. (For specific changes Nestor
made, look at the history for the file [3c509.asm](3c509.asm)).

The repository also collates parts like the configuration tool and
documentation. Hopefully, having this in version control will also
allow future changes people may make (such as the hack to get it
working on the V20 CPU at full speed) to be incorporated in a clean way.

## Installation

### Configuration

Configuring a 3C509B card only needs to be done once. Download the
configuration tool [3CCFG.EXE][]. If you run it without arguments, it
will give you an easy to use menu based system. Or, you can configure
everything from the command line, like so:

[3CCFG.EXE]: 3c5x9x/3ccfg.exe?raw=true
[3ccfg.exe]: 3c5x9x/3ccfg.exe?raw=true

```
3ccfg.exe configure /int:3 /optimize:dos /modem:none /pnp:disabled /xcvr:auto
```

(3ccfg.exe does not work in 256 KB of RAM or less. See below for a
possible workaround for memory scarce environments.)

### Driver
Download Nestor's [3c509.com](3c509.com?raw=true). You'll need to run
it once every time you boot your computer to get Ethernet working. For
example, you could put the following in your `AUTOEXEC.BAT`:

```
3c509.com 0x60
```

### TCP/IP

To get on the Internet, you'll also need software that handles TCP/IP.
I recommend [mTCP][]. To use mTCP, you need to create a configuration
file ("MTCP.CFG") and then set an environment variable to point to
that file.

[mTCP]: https://www.brutman.com/mTCP/ "Michael Brutman's excellent TCP/IP stack and tools"

```DOS
COPY SAMPLE.CFG MTCP.CFG
SET MTCPCFG=A:\MTCP.CFG
```

Once that is done, you can use `DHCP` to get an IP address and
`TELNET` to connect to a remote machine.

```DOS
DHCP
TELNET NETHACK.ALT.ORG
```

## Basic Usage
Run the COM file with the software interrupt number: **3C509.COM**
_<packet_int_no>_

If you use 0x60, you won't have to edit the mTCP sample file:
```dos
A:\> 3C509.COM 0x60
```
(Note: the README for the driver suggests 0x7e.)

## Advanced Usage of 3C509.COM

According to the source code comments, _<packet_int_no>_'s range is
0x60 to 0x66, 0x68 to 0x6f, and 0x7b to 0x7e. Why the gaps? 0x67 is
the EMS interrupt, 0x70 through 0x77 are used by the second 8259, and
0x7a is used by NetWare's IPX.

If you run the COM file with no parameters, you'll see this message:
```dos
A:\> 3C509.COM
usage: 3c509 [options] <packet_int_no> [id_port]
-i -- Force driver to report itself as IEEE 802.3 instead of Ethernet II.
-d -- Delayed initialization.  Used for diskless booting
-n -- NetWare conversion.  Converts 802.3 packets into 8137 packets
-w -- Windows hack, obsoleted by winpkt
-p -- Promiscuous mode disable
-m -- Micronetics MSM compatibility
-u -- Uninstall
```

## What cards does this work with?

| Card ID                      | Connector Type        | Cable                                    | Works? |
| ---------------------------- | --------------------- | ---------------------------------------- | :----: |
| 3C509B<br/>(3C509B-Coax)     | BNC<br/>AUI           | 10base2<br/>Thick coax                   | Yes    |
| 3C509B-C<br/>(3C509B-COMBO)  | RJ-45<br/>BNC<br/>AUI | 10baseT<br/>10base2<br/>Thick coax       | Yes    |
| 3C509B-TP                    | RJ-45<br/>BNC         | 10baseT<br/>10base2                      | With configuration |
| 3C509B-TPO                   | RJ-45                 | 10baseT                                  | With configuration |

## Advanced Software configuration

The 3C509B-**TP** and **TPO** require software configuration before
they can be used in a PC or XT as they default to IRQ 10 (which didn't
exist until the 286). If no NIC is detected by the 3c509.com driver,
follow these steps:

1. Run [3CCFG.EXE][] (which is a modified-for-8086 version of
   3C5X9CFG.EXE, found in [EtherDisk](3c5x9x/3C5X9X.ZIP?raw=true)).
   1. Disable PNP
   1. Set the IRQ to 3 (or another free IRQ, such as 7, see table below)
   1. Optimize for DOS
   1. No modem installed (unless you use a serial port)
   1. If you have an XT-IDE at 0x300, change your network card's I/O
      Base Address to 0x360, or whatever you have free. (See table
      below of common I/O Port Addresses.)
   1. If you wish, you may specify the port transciever (RJ45, BNC, AUI), but the default (AUTO) should work.
1. Save settings to EEPROM.
1. Running `3c509.com 0x60` should now work.


<details><summary>**Common I/O Port Addresses**: Click here to expand</summary><ul>
The following table is extracted from an early Microsoft Knowledge
Base article ([Q111019][]) with a few additions, such as the XT-IDE.

Note that the 3C509B uses 16 addresses, usually from 0x300 to 0x30F.
While the table suggests that a base address of 0x360 might conflict
with the printer port at 0x378, it will not. The 3C509B will only span
from 0x360 to 0x36F.


[Q111019]: https://jeffpar.github.io/kbarchive/kb/111/Q111019/ "Q111019: List of Hardware Devices and Common I/O Base Address Conflicts | KnowledgeBase Archive"
                                                    
| Device                           | Range Used | Potential I/O Base<br/>Address Conflict |
|----------------------------------|------------|-----------------------------------------|
| Game Controller                  | 200-20F    | 200                                     |
| Expansion unit                   | 210-217    | 200                                     |
| LPT2:  (ISA), LPT3:  (old PS/2)  | 278-27F    | 260                                     |
| LCD display on Wyse 2108 PC      |            | 280                                     |
| COM4                             | 2E8-2EF    | 2E0                                     |
| COM2                             | 2F8-2FF    | 2F0                                     |
| XT-IDE Compact Flash drive       |            | 300                                     |
| Most network adapter cards       | 300-31F    | 300                                     |
| XT Hard drives (MFM, RLL)        |            | 320                                     |
| Some video cards [which?]        |            | 320                                     |
| MIDI interface                   | 330-331    | 330                                     |
| Adaptec AHA 154xB/C SCSI         | 330-337    | 330                                     |
| AdLib Sound CARD (?not 388?)     |            | 338                                     |
| SCSI adapter                     | 340-34F    | 340                                     |
| LPT1:  (ISA), LPT2:  (old PS/2)  | 378-37F    | 360                                     |
| Second Floppy Controller         | 370-377    | 360                                     |
| Secondary Bi-Sync interface      | 380-38C    | 380                                     |
| Primary Bi-Sync interface        | 3A0-3A9    | 3A0                                     |
| Monochrome Display/Printer Card  | 3B0-3BF    | 3A0                                     |
| LPT3: (ISA),  LPT1: (old PS/2)   | 3BC-3BF    | 3A0                                     |
| EGA Adapter                      | 3C0-3CF    | 3C0                                     |
| CGA Display                      | 3D0-3DF    | 3C0                                     |
| COM3                             | 3E8-3EF    | 3E0                                     |
| Floppy Controller                | 3F0-3F7    | 3E0                                     |
| COM1-Asynchronous Communications | 3F8-3FF    | 3E0                                     |

</details>

[EtherDisk]: 3c5x9x/3C5X9X.ZIP?raw=true


<details><summary>**Little Memory**: Click here if you have ≤ 256KB RAM</summary><ul>

### The normal configuration program will not work

If you have 256 KB of RAM or less, please note that, while the network
driver itself will work, the configuration program, 3ccfg.exe will
fail even when run as a command line program. This is due to 3ccfg.exe
being linked with a large text menu library called MEWEL. You may need
to use a different machine for the configuration step. 
 
[Gianpaolo Del Matto][gpdm] has written (with LLM assistance) a
stripped down, command-line only tool available at [TPC-3CCFGCLI][].
However, as of December 2026 it is still in the experimental phase and
has not been widely tested.

[gpdm]: https://github.com/gpdm "Gianpaolo Del Matto on GitHub"
[TPC-3CCFGCLI]: https://github.com/gpdm/TPC-3CCFGCLI "3C509B configuration in ≤256K RAM"

### mTCP programs may not work

Michael Brotman's [mTCP][] is an excellent and relatively lightweight
TCP/IP stack for early DOS computers which is intended to work with
computers with 128KB to 384KB of RAM, depending on the application.
Here are the results when [VoidStar78][voidstar78] tested out mTCP on
a machine with 256KB of RAM:

[voidstar78]: https://github.com/hackerb9/3C509B-nestor/issues/2#issuecomment-903984232

| Program | Works with 256KB? | SET these Variables to lower RAM usage                                    | Notes                                                                      |
|---------|-------------------|---------------------------------------------------------------------------|----------------------------------------------------------------------------|
| DHCP    | Yes               |                                                                           |                                                                            |
| FTP     | No                | FTP_TCP_BUFFER 1024, FTP_FILE_BUFFER 1024, FTP_MLIST_BUFFER 1024          | "could not setup packet buffers", parameters go in MTCP.CFG              |
| FTPSRV  | No                | FTPSRV_TCPBUFFER_SIZE 4096, FTPSRV_FILEBUFFER_SIZE 4096, FTPSRV_CLIENTS 1 | parameters go in MTCP.CFG                                                  |
| TELNET  | No (?)            |                                                                           | 192K is "not enough memory"                                                      |
| SNTP    | Yes               |                                                                           |                                                                            |
| PING    | Yes               |                                                                           |                                                                            |
| HTGET   | Yes               |                                                                           |                                                                            |
| NC      | Yes               | READBUF=0, WRITEBUF=0                                                     |                                                                            |
| ICRJR   | Almost            | IRCJR_BACKSCROLL=0, IRCJR_BACKSCROLL_CHAT=0, IRCJR_BACKSCROLL_SERVER=0    | Can join server. Insufficient RAM to create chat window to join a channel. |

</ul></details>

## IRQs
| IRQ | PC/XT Use               | Used by default? | Notes                                    |
|-----|-------------------------|------------------|------------------------------------------|
| 0   | System Timer            | yes              | Not wired to ISA bus                     |
| 1   | Keyboard                | yes              | Not wired to ISA bus                     |
| 2   | Available               |                  | Not allowed by 3C5X9CFG                  |
| 3   | COM2 / COM4             |                  |                                          |
| 4   | COM1 / COM3             | yes              |                                          |
| 5   | Hard Disk<br/>Soundcard |                  |                                          |
| 6   | Floppy                  | yes              |                                          |
| 7   | Parallel                | yes              | Some people remove LPT1 to free this IRQ |

## Factory Defaults

At least for the 3C509B-TP these are the factory default settings:

| Setting                        | Default                | Command line parameter | Possible Values                                                                 |
|--------------------------------|------------------------|------------------------|---------------------------------------------------------------------------------|
| I/O base address               | 300H                   | /IOBASE:               | 200..3E0, in increments of 10.  (Note: XT-IDE also defaults to 300H)            |
| Interrupt request level        | 10                     | /INT:                  | 3, 5, 7, 9, 10, 11, 12, 15                                                      |
| Transceiver type               | auto select            | /XCVR:                 | AUTO, TP, COAX, AUI                                                             |
| Network driver optimization    | Windows or OS/2 client | /OPTIMIZE:             | DOS, Windows, OS/2, server                                                      |
| Maximum interrupt disable time | 500 microseconds       | /MODEM:                | 25-1600, in increments of 25ms, or use<br/>None, 1200, 2400, 9600, 19200, 38400 |
| Plug and Play Capability       | enabled                | /PNP:                  | ENABLED, DISABLED                                                               |
| Full duplex                    | disabled               | /FULLDUPLEX:           | ENABLED, DISABLED                                                               |
| Boot PROM Size                 | disabled               | /BSIZE:                | 8,16,32,disabled                                                                |
| Boot PROM Address              | D0000h                 | /BADDRESS:             | C2000-DE000                                                                     |
| Link beat (pre-10base-T only)  | disabled               | /LINKBEAT:             | disabled, enabled                                                               |
| Configuration & Diagnostic Port<br/>(Do not change unless another device is on address 110)             | 110      | /CONFIGPORT: | 100-1E0, in increments of 10   |
| Insert wait state each bus cycle<br/>(Allows NIC to work in computers with marginal ISA I/O bus timing) | disabled | /SYNCREADY:  | disabled, enabled              |


## Suggested setting

If not using a serial port, I suggest the following command:

```
3CCFG.EXE CONFIGURE /int:3 /optimize:dos /modem:none /pnp:disabled /xcvr:auto
```

A serial card may drop bytes if the 3C509B doesn't give up the bus
frequently enough to allow other IRQs to be handled. If your serial
card has a 16**5**50 UART, you can also use `/modem:none` as it will
buffer bytes in the FIFO. If you use a serial card with the older 8250
(or 16**4**50 UART), use `/modem:9600`, or whatever baud rate you use
your serial port at. The lower the baud, the better your Ethernet
performance will be.


## Probably irrelevant BIOS bug

This likely won't affect you, but I'm documenting it just in case.

### 3CCFG /PNPRST; 3CCFG CONFIGURE /PNP:DISABLED

If you are still unable to run the configuration program due to "No Adapter Found", it may be because of a strange BIOS quirk which puts the NIC into an infinite loop trying to negotiate PNP. If the 3C509.EXE driver can't find your card either, that might be a tip that this is the problem.

According to archive.org's cache of 3com.com's [FAQ](http://web.archive.org/web/20060314235414/http://support.3com.com/infodeli/inotes/techtran/2406_5ea.htm), when the "No Etherlink III Adapter Found" error is seen, one should run the following and reboot:
```
3C5X9CFG /PNPRST
3C5X9CFG CONFIGURE /PNP:DISABLED
```

Of course, since we are using the 8086 version, you would replace 3C5X9CFG with `3CCFG`.

### Commentary on BIOS bug

Here is the commentary on the BIOS bug from [EtherDisk V4.3b](3c5x9x/3C5X9X.ZIP?raw=true):

> Installing an EtherLink III ISA adapter (3C509B) in certain computers
 may result in neither the diagnostic and configuration program nor the
 driver being able find the adapter. The problem is your computer's BIOS is
 issuing a series of I/O instructions that causes the 3C509B to think it's
 going to be activated as a Plug 'N Play (PnP) device.  Unfortunately, the
 adapter waits for the PnP series to complete and ignores the "classic" or
 "legacy" method for discovering an EtherLink III ISA adapter.  The fix for
 this problem is very simple; follow the steps below:
> 1. Boot a minimal DOS setup, making sure that no EtherLink III drivers are loaded.
> 2. Put this EtherDisk in the diskette drive and type A: at the DOS prompt.
> 3.  Enter PNPDSABL [_which is just a BAT file that executes the two
      [3C5X9CFG](3c5x9x/3C5X9CFG.EXE?raw=true) commands above_]
      at the DOS prompt.  The configuration and diagnostic
      program will execute twice.  The first time it executes, the configuration
      and diagnostic program "kicks" the EtherLink III out of its PnP wait.
      During the second execution, it disables Plug 'n Play. The final message
      displayed will be:
        "The 3C5X9 adapter, adapter number 1, was successfully configured"
> 4. Finally, remove the EtherDisk from the diskette drive, and turn the
      computer power off, then on.


