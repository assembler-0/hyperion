# Source of sie-vector.core. Assemble with
#   llvm-mc -triple=s390x -mcpu=z13 -filetype=obj sie-vector.s -o sie-vector.o
#   ld.lld -m elf64_s390 --image-base=0 -Ttext=0 --oformat binary sie-vector.o -o sie-vector.core
#
# A SIE guest and the vector facility. The host runs with its own vector
# enablement control (CR0 bit 46) off, as z/VM does. Each case leaves the
# interception code at 0x7000 + case and the rest for the script to compare.
    .machine z13
    .text
    .org 0x1a0
    .quad 0x0000000180000000, host          # restart new PSW
    .org 0x1d0
    .quad 0x0002000180000000, 0xdead        # program new PSW of the host
    .org 0x200
host:
    larl  %r10, sdesc
    larl  %r11, area
    lghi  %r9, 0x7000
    llill %r7, 0xa000                       # results
    llill %r6, 0x9800                       # what the guest stores
    llilh %r5, 1                            # the guest's prefix area
    # The host's vector registers: byte 0x80 + number.
    lctlg %c0, %c0, on
    larl  %r1, hostregs
    vlm   %v0, %v15, 0(%r1)
    vlm   %v16, %v31, 256(%r1)
    lctlg %c0, %c0, off

    # 1: enabled, registers in the designated storage.
    mvi   0x4d(%r10), 0x02
    bras  %r14, run
    stc   %r2, 1(%r9)
    mvc   0x0(16,%r7), 0x0(%r6)                # what the guest saw in V0
    mvc   0x10(16,%r7), 0x100(%r6)                # and in V16
    mvc   0x20(16,%r7), 0xf0(%r11)            # V15 and V31 after the guest
    mvc   0x30(16,%r7), 0x1f0(%r11)
    lctlg %c0, %c0, on
    vstm  %v15, %v16, 0x40(%r7)                # the host's V15 and V16
    vst   %v31, 0x60(%r7)
    larl  %r1, hostregs
    vlm   %v0, %v15, 0(%r1)
    vlm   %v16, %v31, 256(%r1)
    lctlg %c0, %c0, off

    # 2: enabled, registers managed by the host.
    mvi   0x1c8(%r10), 0x20
    bras  %r14, run
    stc   %r2, 2(%r9)
    mvc   0x100(16,%r7), 0x0(%r6)
    mvc   0x110(16,%r7), 0x100(%r6)
    mvi   0x1c8(%r10), 0

    # 3: not enabled in the state description.
    mvi   0x4d(%r10), 0
    bras  %r14, run
    stc   %r2, 3(%r9)
    mvc   0x200(4,%r7), 0x8c(%r5)                # guest's interruption code
    mvc   0x204(4,%r7), 0x90(%r5)                # and data-exception code
    xc    0x8c(8,%r5), 0x8c(%r5)
    mvc   0x218(8,%r7), 0xcc(%r10)          # what the host is told

    # 4: enabled there, but not in the guest's CR0.
    mvi   0x4d(%r10), 0x02
    mvi   0x105(%r10), 0x04
    bras  %r14, run
    stc   %r2, 4(%r9)
    mvc   0x208(4,%r7), 0x8c(%r5)
    mvc   0x20c(4,%r7), 0x90(%r5)
    mvi   0x105(%r10), 0x06

    # 5: designated storage that does not exist.
    mvhi  0x1f8(%r10), 0x7f
    bras  %r14, run
    stc   %r2, 5(%r9)
    mvc   0x210(6,%r7), 0x56(%r10)
    lpswe done

    # Run the guest from its start. Returns the interception code in R2.
run:
    mvc   0x90(16,%r10), guestpsw
    mvi   0x50(%r10), 0
    .insn s, 0xb2140000, 0(%r10)
    llgc  %r2, 0x50(%r10)
    br    %r14

    .balign 8
on: .quad 0x60000
off: .quad 0x40000
guestpsw: .quad 0x0000000180000000, guest
done: .quad 0x0002000180000000, 0

    .org 0x3000
guest:
    vstm  %v0, %v15, 0x0(%r6)
    vstm  %v16, %v31, 0x100(%r6)
    vrepib %v15, 0x55
    vrepib %v31, 0x66
    diag  %r0, %r0, 0x44                    # intercepted
guestpgm:
    diag  %r0, %r0, 0x44

    .org 0x8000                             # state description
sdesc:
    .org 0x8002
    .byte 0x08                              # ESAME guest
    .byte 0x08                              # V=R
    .long 0x10000                           # prefix
    .org 0x8088
    .quad 0x100000                          # main storage extent
    .org 0x8100
    .quad 0x60000                           # guest CR0: AFP and vector
    .org 0x81f8
    .quad 0x9000                            # vector register designation

    .org 0x9000                             # byte = register number + 1
area:
    .fill 16, 1, 1
    .fill 16, 1, 2
    .fill 16, 1, 3
    .fill 16, 1, 4
    .fill 16, 1, 5
    .fill 16, 1, 6
    .fill 16, 1, 7
    .fill 16, 1, 8
    .fill 16, 1, 9
    .fill 16, 1, 10
    .fill 16, 1, 11
    .fill 16, 1, 12
    .fill 16, 1, 13
    .fill 16, 1, 14
    .fill 16, 1, 15
    .fill 16, 1, 16
    .fill 16, 1, 17
    .fill 16, 1, 18
    .fill 16, 1, 19
    .fill 16, 1, 20
    .fill 16, 1, 21
    .fill 16, 1, 22
    .fill 16, 1, 23
    .fill 16, 1, 24
    .fill 16, 1, 25
    .fill 16, 1, 26
    .fill 16, 1, 27
    .fill 16, 1, 28
    .fill 16, 1, 29
    .fill 16, 1, 30
    .fill 16, 1, 31
    .fill 16, 1, 32
    .org 0x9400
hostregs:
    .fill 16, 1, 128
    .fill 16, 1, 129
    .fill 16, 1, 130
    .fill 16, 1, 131
    .fill 16, 1, 132
    .fill 16, 1, 133
    .fill 16, 1, 134
    .fill 16, 1, 135
    .fill 16, 1, 136
    .fill 16, 1, 137
    .fill 16, 1, 138
    .fill 16, 1, 139
    .fill 16, 1, 140
    .fill 16, 1, 141
    .fill 16, 1, 142
    .fill 16, 1, 143
    .fill 16, 1, 144
    .fill 16, 1, 145
    .fill 16, 1, 146
    .fill 16, 1, 147
    .fill 16, 1, 148
    .fill 16, 1, 149
    .fill 16, 1, 150
    .fill 16, 1, 151
    .fill 16, 1, 152
    .fill 16, 1, 153
    .fill 16, 1, 154
    .fill 16, 1, 155
    .fill 16, 1, 156
    .fill 16, 1, 157
    .fill 16, 1, 158
    .fill 16, 1, 159

    .org 0x101d0
    .quad 0x0000000180000000, guestpgm      # program new PSW of the guest
    .org 0x10200
