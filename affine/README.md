# Hercules for Affine

This branch is the official Hercules, branch `develop` of
[SDL-Hercules-390/hyperion](https://github.com/SDL-Hercules-390/hyperion), without
any change. Our changes are the files in `affine/patches`, applied in order.

| Patch | What it does |
|---|---|
| `0001-cpus` | Allows more than 128 CPUs |
| `0002-instruction-execution-protection` | Facility 130, no-execute pages |
| `0003-extended-length-sccb` | Facility 140, needed to list many CPUs |
| `0004-mckinject` | Panel command to inject machine checks |
| `0005-ostailor-affine` | Shows the crash record of an Affine kernel |
| `0006-diag-318` | Accepts the CP name and version codes |
| `0007-ptff-b9b9` | PTFF with register operands. IBM defines no such instruction |
| `0008-sie-vectors` | A guest under SIE has vectors if its host says so |

To build and install:

    affine/patches.sh apply
    ./configure ac_cv_prog_cc_c23=no --enable-optimization=yes --enable-multi-cpu=768 --enable-regina-rexx
    make -j12
    sudo make -j1 install
    sudo setcap cap_net_admin+ep /usr/local/bin/hercifc

`make check` runs the tests of Hercules. It needs a program named `rexx`.

To get the newest official source, with our changes on top:

    affine/patches.sh update

Then build and install as above. `configure` need only run again if it changed.

To drop a change, run `affine/patches.sh remove`, delete its file and apply again.
To add one, edit the source and run `affine/patches.sh save NAME`.
If a patch no longer fits a new official version, the script says which, and the
source stays the official one until the patch is corrected.
