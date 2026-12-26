*Testcase sie-vector: the vector facility of a SIE guest
*
*   The state description says whether the guest has the facility
*   (EC1 X'02') and where its registers are (X'1F8'), unless the host
*   manages them (ECD X'20'). The host's own vector enablement control
*   is off, as z/VM leaves it.
*
mainsize    2
numcpu      1
sysclear
archlvl     z/Arch
loadcore    "$(testpath)/sie-vector.core" 0x0
*Program 7
runtest     2

*Compare
r 7000.8
*Want "Interception codes of cases 1 to 5" 00040408 04200000
r a000.10
*Want "V0: floating-point half from the CPU" 80808080 80808080 01010101 01010101
r a010.10
*Want "V16 from the designated storage" 11111111 11111111 11111111 11111111
r a020.10
*Want "V15 back in the storage" 55555555 55555555 55555555 55555555
r a030.10
*Want "V31 back in the storage" 66666666 66666666 66666666 66666666
r a040.10
*Want "V15 of the host: the guest's floating-point half" 55555555 55555555 8F8F8F8F 8F8F8F8F
r a050.10
*Want "V16 of the host" 90909090 90909090 90909090 90909090
r a060.10
*Want "V31 of the host" 9F9F9F9F 9F9F9F9F 9F9F9F9F 9F9F9F9F
r a100.10
*Want "V0 managed by the host" 80808080 80808080 80808080 80808080
r a110.10
*Want "V16 managed by the host" 90909090 90909090 90909090 90909090
r a200.10
*Want "Data exception X'FE': the host's case, then the guest's" 00000000 00000000 00060007 000000FE
r a218.8
*Want "What the host is told" 00060007 000000FE
r a210.6
*Want "Validity interception" 01101310 0000
*Done
