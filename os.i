ioport  .de $01
iomask  .de #$34
mxtasks .de #$10

tasknum .de $05 ;$c102
mpt     .de $06 ;$c103
mp      .de $07 ;$c104
tsp     .de $08 ;$c105
nexttsk .de $09 ;$c10a
tqntm   .de $0b

lo      .de $03
hih     .de $04

pri     .de $10 ;$c110
sp      .de $20 ;$c120
spp     .de $30 ;$c130

readyf  .de #%10000000
prif    .de #%00111111
qntm    .de #02

ts      .de $c01d
kernel  .de $c200   ;replacement for jump table
