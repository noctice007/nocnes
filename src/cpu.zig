a: u8,
x: u8,
y: u8,
pc: u16,
sp: u16,
bus: *Bus,
cycles: u64,
status: Status,
opcode: u8, // used for indexing the instructions table
addr_mode: AddressMode,

const IRQ_BASE_ADDRESS = 0xfffe;
const NMI_BASE_ADDRESS = 0xfffa;

const INSTRUCTIONS = [_]Instruction{
    .{ .name = "BRK", .opcode = brk, .addr_mode = imm, .cycles = 7 },
    .{ .name = "ORA", .opcode = ora, .addr_mode = izx, .cycles = 6 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 8 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 3 },
    .{ .name = "ORA", .opcode = ora, .addr_mode = zp0, .cycles = 3 },
    .{ .name = "ASL", .opcode = asl, .addr_mode = zp0, .cycles = 5 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 5 },
    .{ .name = "PHP", .opcode = php, .addr_mode = imp, .cycles = 3 },
    .{ .name = "ORA", .opcode = ora, .addr_mode = imm, .cycles = 2 },
    .{ .name = "ASL", .opcode = asl, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 4 },
    .{ .name = "ORA", .opcode = ora, .addr_mode = abs, .cycles = 4 },
    .{ .name = "ASL", .opcode = asl, .addr_mode = abs, .cycles = 6 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 6 },
    .{ .name = "BPL", .opcode = bpl, .addr_mode = rel, .cycles = 2 },
    .{ .name = "ORA", .opcode = ora, .addr_mode = izy, .cycles = 5 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 8 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 4 },
    .{ .name = "ORA", .opcode = ora, .addr_mode = zpx, .cycles = 4 },
    .{ .name = "ASL", .opcode = asl, .addr_mode = zpx, .cycles = 6 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 6 },
    .{ .name = "CLC", .opcode = clc, .addr_mode = imp, .cycles = 2 },
    .{ .name = "ORA", .opcode = ora, .addr_mode = aby, .cycles = 4 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 7 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 4 },
    .{ .name = "ORA", .opcode = ora, .addr_mode = abx, .cycles = 4 },
    .{ .name = "ASL", .opcode = asl, .addr_mode = abx, .cycles = 7 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 7 },
    .{ .name = "JSR", .opcode = jsr, .addr_mode = abs, .cycles = 6 },
    .{ .name = "AND", .opcode = @"and", .addr_mode = izx, .cycles = 6 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 8 },
    .{ .name = "BIT", .opcode = bit, .addr_mode = zp0, .cycles = 3 },
    .{ .name = "AND", .opcode = @"and", .addr_mode = zp0, .cycles = 3 },
    .{ .name = "ROL", .opcode = rol, .addr_mode = zp0, .cycles = 5 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 5 },
    .{ .name = "PLP", .opcode = plp, .addr_mode = imp, .cycles = 4 },
    .{ .name = "AND", .opcode = @"and", .addr_mode = imm, .cycles = 2 },
    .{ .name = "ROL", .opcode = rol, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 2 },
    .{ .name = "BIT", .opcode = bit, .addr_mode = abs, .cycles = 4 },
    .{ .name = "AND", .opcode = @"and", .addr_mode = abs, .cycles = 4 },
    .{ .name = "ROL", .opcode = rol, .addr_mode = abs, .cycles = 6 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 6 },
    .{ .name = "BMI", .opcode = bmi, .addr_mode = rel, .cycles = 2 },
    .{ .name = "AND", .opcode = @"and", .addr_mode = izy, .cycles = 5 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 8 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 4 },
    .{ .name = "AND", .opcode = @"and", .addr_mode = zpx, .cycles = 4 },
    .{ .name = "ROL", .opcode = rol, .addr_mode = zpx, .cycles = 6 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 6 },
    .{ .name = "SEC", .opcode = sec, .addr_mode = imp, .cycles = 2 },
    .{ .name = "AND", .opcode = @"and", .addr_mode = aby, .cycles = 4 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 7 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 4 },
    .{ .name = "AND", .opcode = @"and", .addr_mode = abx, .cycles = 4 },
    .{ .name = "ROL", .opcode = rol, .addr_mode = abx, .cycles = 7 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 7 },
    .{ .name = "RTI", .opcode = rti, .addr_mode = imp, .cycles = 6 },
    .{ .name = "EOR", .opcode = eor, .addr_mode = izx, .cycles = 6 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 8 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 3 },
    .{ .name = "EOR", .opcode = eor, .addr_mode = zp0, .cycles = 3 },
    .{ .name = "LSR", .opcode = lsr, .addr_mode = zp0, .cycles = 5 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 5 },
    .{ .name = "PHA", .opcode = pha, .addr_mode = imp, .cycles = 3 },
    .{ .name = "EOR", .opcode = eor, .addr_mode = imm, .cycles = 2 },
    .{ .name = "LSR", .opcode = lsr, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 2 },
    .{ .name = "JMP", .opcode = jmp, .addr_mode = abs, .cycles = 3 },
    .{ .name = "EOR", .opcode = eor, .addr_mode = abs, .cycles = 4 },
    .{ .name = "LSR", .opcode = lsr, .addr_mode = abs, .cycles = 6 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 6 },
    .{ .name = "BVC", .opcode = bvc, .addr_mode = rel, .cycles = 2 },
    .{ .name = "EOR", .opcode = eor, .addr_mode = izy, .cycles = 5 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 8 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 4 },
    .{ .name = "EOR", .opcode = eor, .addr_mode = zpx, .cycles = 4 },
    .{ .name = "LSR", .opcode = lsr, .addr_mode = zpx, .cycles = 6 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 6 },
    .{ .name = "CLI", .opcode = cli, .addr_mode = imp, .cycles = 2 },
    .{ .name = "EOR", .opcode = eor, .addr_mode = aby, .cycles = 4 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 7 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 4 },
    .{ .name = "EOR", .opcode = eor, .addr_mode = abx, .cycles = 4 },
    .{ .name = "LSR", .opcode = lsr, .addr_mode = abx, .cycles = 7 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 7 },
    .{ .name = "RTS", .opcode = rts, .addr_mode = imp, .cycles = 6 },
    .{ .name = "ADC", .opcode = adc, .addr_mode = izx, .cycles = 6 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 8 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 3 },
    .{ .name = "ADC", .opcode = adc, .addr_mode = zp0, .cycles = 3 },
    .{ .name = "ROR", .opcode = ror, .addr_mode = zp0, .cycles = 5 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 5 },
    .{ .name = "PLA", .opcode = pla, .addr_mode = imp, .cycles = 4 },
    .{ .name = "ADC", .opcode = adc, .addr_mode = imm, .cycles = 2 },
    .{ .name = "ROR", .opcode = ror, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 2 },
    .{ .name = "JMP", .opcode = jmp, .addr_mode = ind, .cycles = 5 },
    .{ .name = "ADC", .opcode = adc, .addr_mode = abs, .cycles = 4 },
    .{ .name = "ROR", .opcode = ror, .addr_mode = abs, .cycles = 6 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 6 },
    .{ .name = "BVS", .opcode = bvs, .addr_mode = rel, .cycles = 2 },
    .{ .name = "ADC", .opcode = adc, .addr_mode = izy, .cycles = 5 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 8 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 4 },
    .{ .name = "ADC", .opcode = adc, .addr_mode = zpx, .cycles = 4 },
    .{ .name = "ROR", .opcode = ror, .addr_mode = zpx, .cycles = 6 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 6 },
    .{ .name = "SEI", .opcode = sei, .addr_mode = imp, .cycles = 2 },
    .{ .name = "ADC", .opcode = adc, .addr_mode = aby, .cycles = 4 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 7 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 4 },
    .{ .name = "ADC", .opcode = adc, .addr_mode = abx, .cycles = 4 },
    .{ .name = "ROR", .opcode = ror, .addr_mode = abx, .cycles = 7 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 7 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 2 },
    .{ .name = "STA", .opcode = sta, .addr_mode = izx, .cycles = 6 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 6 },
    .{ .name = "STY", .opcode = sty, .addr_mode = zp0, .cycles = 3 },
    .{ .name = "STA", .opcode = sta, .addr_mode = zp0, .cycles = 3 },
    .{ .name = "STX", .opcode = stx, .addr_mode = zp0, .cycles = 3 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 3 },
    .{ .name = "DEY", .opcode = dey, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 2 },
    .{ .name = "TXA", .opcode = txa, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 2 },
    .{ .name = "STY", .opcode = sty, .addr_mode = abs, .cycles = 4 },
    .{ .name = "STA", .opcode = sta, .addr_mode = abs, .cycles = 4 },
    .{ .name = "STX", .opcode = stx, .addr_mode = abs, .cycles = 4 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 4 },
    .{ .name = "BCC", .opcode = bcc, .addr_mode = rel, .cycles = 2 },
    .{ .name = "STA", .opcode = sta, .addr_mode = izy, .cycles = 6 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 6 },
    .{ .name = "STY", .opcode = sty, .addr_mode = zpx, .cycles = 4 },
    .{ .name = "STA", .opcode = sta, .addr_mode = zpx, .cycles = 4 },
    .{ .name = "STX", .opcode = stx, .addr_mode = zpy, .cycles = 4 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 4 },
    .{ .name = "TYA", .opcode = tya, .addr_mode = imp, .cycles = 2 },
    .{ .name = "STA", .opcode = sta, .addr_mode = aby, .cycles = 5 },
    .{ .name = "TXS", .opcode = txs, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 5 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 5 },
    .{ .name = "STA", .opcode = sta, .addr_mode = abx, .cycles = 5 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 5 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 5 },
    .{ .name = "LDY", .opcode = ldy, .addr_mode = imm, .cycles = 2 },
    .{ .name = "LDA", .opcode = lda, .addr_mode = izx, .cycles = 6 },
    .{ .name = "LDX", .opcode = ldx, .addr_mode = imm, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 6 },
    .{ .name = "LDY", .opcode = ldy, .addr_mode = zp0, .cycles = 3 },
    .{ .name = "LDA", .opcode = lda, .addr_mode = zp0, .cycles = 3 },
    .{ .name = "LDX", .opcode = ldx, .addr_mode = zp0, .cycles = 3 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 3 },
    .{ .name = "TAY", .opcode = tay, .addr_mode = imp, .cycles = 2 },
    .{ .name = "LDA", .opcode = lda, .addr_mode = imm, .cycles = 2 },
    .{ .name = "TAX", .opcode = tax, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 2 },
    .{ .name = "LDY", .opcode = ldy, .addr_mode = abs, .cycles = 4 },
    .{ .name = "LDA", .opcode = lda, .addr_mode = abs, .cycles = 4 },
    .{ .name = "LDX", .opcode = ldx, .addr_mode = abs, .cycles = 4 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 4 },
    .{ .name = "BCS", .opcode = bcs, .addr_mode = rel, .cycles = 2 },
    .{ .name = "LDA", .opcode = lda, .addr_mode = izy, .cycles = 5 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 5 },
    .{ .name = "LDY", .opcode = ldy, .addr_mode = zpx, .cycles = 4 },
    .{ .name = "LDA", .opcode = lda, .addr_mode = zpx, .cycles = 4 },
    .{ .name = "LDX", .opcode = ldx, .addr_mode = zpy, .cycles = 4 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 4 },
    .{ .name = "CLV", .opcode = clv, .addr_mode = imp, .cycles = 2 },
    .{ .name = "LDA", .opcode = lda, .addr_mode = aby, .cycles = 4 },
    .{ .name = "TSX", .opcode = tsx, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 4 },
    .{ .name = "LDY", .opcode = ldy, .addr_mode = abx, .cycles = 4 },
    .{ .name = "LDA", .opcode = lda, .addr_mode = abx, .cycles = 4 },
    .{ .name = "LDX", .opcode = ldx, .addr_mode = aby, .cycles = 4 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 4 },
    .{ .name = "CPY", .opcode = cpy, .addr_mode = imm, .cycles = 2 },
    .{ .name = "CMP", .opcode = cmp, .addr_mode = izx, .cycles = 6 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 8 },
    .{ .name = "CPY", .opcode = cpy, .addr_mode = zp0, .cycles = 3 },
    .{ .name = "CMP", .opcode = cmp, .addr_mode = zp0, .cycles = 3 },
    .{ .name = "DEC", .opcode = dec, .addr_mode = zp0, .cycles = 5 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 5 },
    .{ .name = "INY", .opcode = iny, .addr_mode = imp, .cycles = 2 },
    .{ .name = "CMP", .opcode = cmp, .addr_mode = imm, .cycles = 2 },
    .{ .name = "DEX", .opcode = dex, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 2 },
    .{ .name = "CPY", .opcode = cpy, .addr_mode = abs, .cycles = 4 },
    .{ .name = "CMP", .opcode = cmp, .addr_mode = abs, .cycles = 4 },
    .{ .name = "DEC", .opcode = dec, .addr_mode = abs, .cycles = 6 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 6 },
    .{ .name = "BNE", .opcode = bne, .addr_mode = rel, .cycles = 2 },
    .{ .name = "CMP", .opcode = cmp, .addr_mode = izy, .cycles = 5 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 8 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 4 },
    .{ .name = "CMP", .opcode = cmp, .addr_mode = zpx, .cycles = 4 },
    .{ .name = "DEC", .opcode = dec, .addr_mode = zpx, .cycles = 6 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 6 },
    .{ .name = "CLD", .opcode = cld, .addr_mode = imp, .cycles = 2 },
    .{ .name = "CMP", .opcode = cmp, .addr_mode = aby, .cycles = 4 },
    .{ .name = "NOP", .opcode = nop, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 7 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 4 },
    .{ .name = "CMP", .opcode = cmp, .addr_mode = abx, .cycles = 4 },
    .{ .name = "DEC", .opcode = dec, .addr_mode = abx, .cycles = 7 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 7 },
    .{ .name = "CPX", .opcode = cpx, .addr_mode = imm, .cycles = 2 },
    .{ .name = "SBC", .opcode = sbc, .addr_mode = izx, .cycles = 6 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 8 },
    .{ .name = "CPX", .opcode = cpx, .addr_mode = zp0, .cycles = 3 },
    .{ .name = "SBC", .opcode = sbc, .addr_mode = zp0, .cycles = 3 },
    .{ .name = "INC", .opcode = inc, .addr_mode = zp0, .cycles = 5 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 5 },
    .{ .name = "INX", .opcode = inx, .addr_mode = imp, .cycles = 2 },
    .{ .name = "SBC", .opcode = sbc, .addr_mode = imm, .cycles = 2 },
    .{ .name = "NOP", .opcode = nop, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = sbc, .addr_mode = imp, .cycles = 2 },
    .{ .name = "CPX", .opcode = cpx, .addr_mode = abs, .cycles = 4 },
    .{ .name = "SBC", .opcode = sbc, .addr_mode = abs, .cycles = 4 },
    .{ .name = "INC", .opcode = inc, .addr_mode = abs, .cycles = 6 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 6 },
    .{ .name = "BEQ", .opcode = beq, .addr_mode = rel, .cycles = 2 },
    .{ .name = "SBC", .opcode = sbc, .addr_mode = izy, .cycles = 5 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 8 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 4 },
    .{ .name = "SBC", .opcode = sbc, .addr_mode = zpx, .cycles = 4 },
    .{ .name = "INC", .opcode = inc, .addr_mode = zpx, .cycles = 6 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 6 },
    .{ .name = "SED", .opcode = sed, .addr_mode = imp, .cycles = 2 },
    .{ .name = "SBC", .opcode = sbc, .addr_mode = aby, .cycles = 4 },
    .{ .name = "NOP", .opcode = nop, .addr_mode = imp, .cycles = 2 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 7 },
    .{ .name = "???", .opcode = nop, .addr_mode = imp, .cycles = 4 },
    .{ .name = "SBC", .opcode = sbc, .addr_mode = abx, .cycles = 4 },
    .{ .name = "INC", .opcode = inc, .addr_mode = abx, .cycles = 7 },
    .{ .name = "???", .opcode = xxx, .addr_mode = imp, .cycles = 7 },
};

pub fn init(bus: *Bus) Self {
    return .{
        .a = 0,
        .x = 0,
        .y = 0,
        .pc = 0xfffc,
        .sp = 0xfd,
        .bus = bus,
        .status = @bitCast(@as(u8, 0x4)),
        .abs = 0,
        .cycles = 0,
        .opcode = 0,
        .addr_mode = undefined,
    };
}

pub fn exec(self: *Self) void {
    if (self.cycles == 0) {
        self.opcode = self.bus.read(self.pc);
        self.pc += 1;
        self.cycles = INSTRUCTIONS[self.opcode].cycles;
        const adr_cycles = INSTRUCTIONS[self.opcode].addr_mode(self);
        const op_cycles = INSTRUCTIONS[self.opcode].opcode(self);
        self.cycles += adr_cycles & op_cycles;
    }
    self.cycles -|= 1;
}

pub fn adc(self: *Self) u8 {
    var result: u16 = 0;
    const memory = self.addr_mode.value(self);
    result += self.a;
    result += memory;
    result += self.status.C;
    const temp: u8 = @intCast(result & 0x00ff);
    self.status.C = @intFromBool(result > 0xff);
    self.status.Z = @intFromBool(temp == 0);
    self.status.O = @intFromBool((temp ^ self.a) & (temp ^ memory) & 0x80 != 0);
    self.status.N = @intFromBool(temp & 0x80 != 0);
    self.a = @truncate(temp);
    self.pc += 1;
    return 0;
}

pub fn @"and"(self: *Self) u8 {
    self.a &= self.addr_mode.value(self);
    self.set_zn(self.a);
    self.pc += 1;
    return 0;
}

pub fn asl(self: *Self) u8 {
    const memory: *u8 = self.addr_mode.ptr(self);
    memory.*, self.status.C = @shlWithOverflow(memory.*, 1);
    self.set_zn(memory.*);
    return 0;
}

pub fn bcc(self: *Self) u8 {
    if (self.status.C == 0) {
        const signed: i8 = @bitCast(self.addr_mode.value(self));
        const offset = self.pc + 2;
        self.pc = if (signed < 0) offset - @abs(signed) else offset + @abs(signed);
        return 1;
    }
    self.pc += 1;
    return 0;
}

pub fn bcs(self: *Self) u8 {
    if (self.status.C == 1) {
        const signed: i8 = @bitCast(self.addr_mode.value(self));
        const offset = self.pc + 2;
        self.pc = if (signed < 0) offset - @abs(signed) else offset + @abs(signed);
        return 1;
    }
    self.pc += 1;
    return 0;
}

pub fn beq(self: *Self) u8 {
    if (self.status.Z == 1) {
        const signed: i8 = @bitCast(self.addr_mode.value(self));
        const offset = self.pc + 2;
        self.pc = if (signed < 0) offset - @abs(signed) else offset + @abs(signed);
        return 1;
    }
    self.pc += 1;
    return 0;
}

pub fn bit(self: *Self) u8 {
    const memory = self.addr_mode.value(self);
    const result = self.a & memory;
    self.status.Z = @intFromBool(result == 0);
    self.status.N = @intFromBool(memory & 0x80 != 0);
    self.status.O = @intFromBool(memory & 0x40 != 0);
    self.pc += 1;
    return 0;
}

pub fn bmi(self: *Self) u8 {
    if (self.status.N == 1) {
        const signed: i8 = @bitCast(self.addr_mode.value(self));
        const offset = self.pc + 2;
        self.pc = if (signed < 0) offset - @abs(signed) else offset + @abs(signed);
        return 1;
    }
    return 0;
}

pub fn bne(self: *Self) u8 {
    if (self.status.Z == 0) {
        const signed: i8 = @bitCast(self.addr_mode.value(self));
        const offset = self.pc + 2;
        self.pc = if (signed < 0) offset - @abs(signed) else offset + @abs(signed);
        return 1;
    }
    self.pc += 1;
    return 0;
}

pub fn bpl(self: *Self) u8 {
    if (self.status.N == 0) {
        const signed: i8 = @bitCast(self.addr_mode.value(self));
        const offset = self.pc + 2;
        self.pc = if (signed < 0) offset - @abs(signed) else offset + @abs(signed);
        return 1;
    }
    self.pc += 1;
    return 0;
}

pub fn brk(self: *Self) u8 {
    const ret = self.pc + 2;
    self.push(@intCast((ret >> 0x8) & 0xff00));
    self.push(@intCast(ret & 0x00ff));

    var status = self.status;
    status.B = 1;
    status.U = 1;

    self.push(@bitCast(status));

    if (self.status.I == 0) {
        self.status.I = 1;
        const addr_low: u16 = self.bus.read(IRQ_BASE_ADDRESS);
        const addr_high: u16 = self.bus.read(IRQ_BASE_ADDRESS + 1);
        self.pc = (addr_high << 0x8) | addr_low;
    }
    return 0;
}

pub fn bvc(self: *Self) u8 {
    if (self.status.O == 0) {
        const signed: i8 = @bitCast(self.addr_mode.value(self));
        const offset = self.pc + 2;
        self.pc = if (signed < 0) offset - @abs(signed) else offset + @abs(signed);
        return 1;
    }
    self.pc += 1;
    return 0;
}

pub fn bvs(self: *Self) u8 {
    if (self.status.O == 1) {
        const signed: i8 = @bitCast(self.addr_mode.value(self));
        const offset = self.pc + 2;
        self.pc = if (signed < 0) offset - @abs(signed) else offset + @abs(signed);
        return 1;
    }
    self.pc += 1;
    return 0;
}

pub fn clc(self: *Self) u8 {
    self.status.C = 0;
    self.pc += 1;
    return 0;
}

pub fn cld(self: *Self) u8 {
    self.status.D = 0;
    self.pc += 1;
    return 0;
}

pub fn cli(self: *Self) u8 {
    self.status.I = 0;
    self.pc += 1;
    return 0;
}

pub fn clv(self: *Self) u8 {
    self.status.O = 0;
    self.pc += 1;
    return 0;
}

pub fn cmp(self: *Self) u8 {
    const memory = self.addr_mode.value(self);
    const result = self.a +% memory;
    self.status.C = @intFromBool(self.a >= memory);
    self.status.Z = @intFromBool(self.a == memory);
    self.status.N = @intFromBool(result & 0x80 != 0);
    self.pc += 1;
    return 0;
}

pub fn cpx(self: *Self) u8 {
    const memory = self.addr_mode.value(self);
    const result = memory +% self.a;
    self.status.C = @intFromBool(self.a >= memory);
    self.status.Z = @intFromBool(self.a == memory);
    self.status.N = @intFromBool((result & 0x80) != 0);
    self.pc += 1;
    return 0;
}

pub fn cpy(self: *Self) u8 {
    const memory = self.addr_mode.value(self);
    const result = memory +% self.a;
    self.status.C = @intFromBool(self.a >= memory);
    self.status.Z = @intFromBool(self.a == memory);
    self.status.N = @intFromBool((result & 0x80) != 0);
    self.pc += 1;
    return 0;
}

pub fn dec(self: *Self) u8 {
    const memory: *u8 = self.addr_mode.ptr(self);
    memory.* -%= 1;
    self.set_zn(memory.*);
    self.pc += 1;
    return 0;
}

pub fn dex(self: *Self) u8 {
    self.x -%= 1;
    self.set_zn(self.x);
    self.pc += 1;
    return 0;
}

pub fn dey(self: *Self) u8 {
    self.y -%= 1;
    self.set_zn(self.y);
    self.pc += 1;
    return 0;
}

pub fn eor(self: *Self) u8 {
    const memory = self.addr_mode.value(self);
    self.a ^= memory;
    self.set_zn(self.a);
    self.pc += 1;
    return 0;
}

pub fn inc(self: *Self) u8 {
    const memory: *u8 = self.addr_mode.ptr(self);
    memory.* +%= 1;
    self.set_zn(memory);
    self.pc += 1;
    return 0;
}

pub fn inx(self: *Self) u8 {
    self.x +%= 1;
    self.set_zn(self.x);
    self.pc += 1;
    return 0;
}

pub fn iny(self: *Self) u8 {
    self.y +%= 1;
    self.set_zn(self.y);
    self.pc += 1;
    return 0;
}

pub fn jmp(self: *Self) u8 {
    self.pc = self.addr_mode.address();
    return 0;
}

pub fn jsr(self: *Self) u8 {
    const ret = self.pc + 2;
    self.push(@intCast(ret & 0x00ff));
    self.push(@intCast(ret & 0xff00));
    self.pc = self.addr_mode.address();
    return 0;
}

pub fn lda(self: *Self) u8 {
    self.a = self.addr_mode.value(self);
    self.set_zn(self.a);
    self.pc += 1;
    return 0;
}

pub fn ldx(self: *Self) u8 {
    self.x = self.addr_mode.value(self);
    self.set_zn(self.x);
    self.pc += 1;
    return 0;
}

pub fn ldy(self: *Self) u8 {
    self.y = self.addr_mode.value(self);
    self.set_zn(self.y);
    self.pc += 1;
    return 0;
}

pub fn lsr(self: *Self) u8 {
    const memory: *u8 = self.addr_mode.ptr(self);
    self.status.C = @intCast(memory.* & 0x1);
    memory.* >>= 1;
    self.set_zn(memory.*);
    self.status.N = 0;
    self.pc += 1;
    return 0;
}

pub fn nop(self: *Self) u8 {
    self.pc += 1;
    return 0;
}

pub fn ora(self: *Self) u8 {
    self.a |= self.addr_mode.value(self);
    self.set_zn(self.a);
    self.pc += 1;
    return 0;
}

pub fn pha(self: *Self) u8 {
    self.push(self.a);
    self.pc += 1;
    return 0;
}

pub fn php(self: *Self) u8 {
    var status = self.status;
    status.B = 1;
    self.push(@bitCast(status));
    self.pc += 1;
    return 0;
}

pub fn pla(self: *Self) u8 {
    self.a = self.pop();
    self.set_zn(self.a);
    self.pc += 1;
    return 0;
}

pub fn plp(self: *Self) u8 {
    self.status = @bitCast(self.pop());
    self.pc += 1;
    return 0;
}

pub fn rol(self: *Self) u8 {
    const memory: *u8 = self.addr_mode.ptr(self);
    self.status.C = @intFromBool(memory.* & 0x80 != 0);
    memory.* = std.math.rotl(u8, memory.*, 1);
    self.set_zn(memory.*);
    self.pc += 1;
    return 0;
}

pub fn ror(self: *Self) u8 {
    const memory: *u8 = self.addr_mode.ptr(self);
    self.status.C = @intFromBool(memory.* & 0x80 != 0);
    memory.* = std.math.rotr(u8, memory.*, 1);
    self.set_zn(memory.*);
    self.pc += 1;
}

pub fn rti(self: *Self) u8 {
    self.status = @bitCast(self.pop());
    const pc_high: u16 = self.pop();
    const pc_low: u16 = self.pop();
    self.pc = (pc_high << 0x8) | pc_low;
    return 0;
}

pub fn rts(self: *Self) u8 {
    const pc_high: u16 = self.pop();
    const pc_low: u16 = self.pop();
    self.pc = (pc_high << 0x8) | pc_low;
    return 0;
}

pub fn sbc(self: *Self) u8 {
    var result: i16 = 0;
    const memory = ~self.addr_mode.value(self);
    result += self.a;
    result += memory;
    result += self.status.C;
    const temp: u8 = @bitCast(@as(i8, @intCast(result & 0x00ff)));
    self.status.C = ~@intFromBool(result < 0x00);
    self.status.Z = @intFromBool(result == 0);
    self.status.O = @intFromBool((temp ^ self.a) & (temp ^ memory) & 0x80 != 0);
    self.status.N = @intFromBool(temp & 0x80 != 0);
    self.a = temp;
    self.pc += 1;
    return 0;
}

pub fn sec(self: *Self) u8 {
    self.status.C = 1;
    self.pc += 1;
    return 0;
}

pub fn sed(self: *Self) u8 {
    self.status.D = 1;
    self.pc += 1;
    return 0;
}

pub fn sei(self: *Self) u8 {
    self.status.I = 1;
    self.pc += 1;
    return 0;
}

pub fn sta(self: *Self) u8 {
    const memory: *u8 = self.addr_mode.ptr(self);
    memory.* = self.a;
    self.pc += 1;
    return 0;
}

pub fn stx(self: *Self) u8 {
    const memory = self.addr_mode.ptr(self);
    memory.* = self.x;
    self.pc += 1;
    return 0;
}

pub fn sty(self: *Self) u8 {
    const memory = self.addr_mode.ptr(self);
    memory.* = self.y;
    self.pc += 1;
    return 0;
}

pub fn tax(self: *Self) u8 {
    self.x = self.a;
    self.set_zn(self.x);
    self.pc += 1;
    return 0;
}

pub fn tay(self: *Self) u8 {
    self.y = self.a;
    self.set_zn(self.y);
    self.pc += 1;
    return 0;
}

pub fn tsx(self: *Self) u8 {
    self.x = self.sp;
    self.set_zn(self.x);
    self.pc += 1;
    return 0;
}

pub fn txa(self: *Self) u8 {
    self.a = self.x;
    self.set_zn(self.a);
    self.pc += 1;
    return 0;
}

pub fn txs(self: *Self) u8 {
    self.sp = self.x;
    self.pc += 1;
    return 0;
}

pub fn tya(self: *Self) u8 {
    self.a = self.y;
    self.set_zn(self.y);
    self.pc += 1;
    return 0;
}

pub fn xxx(self: *Self) u8 {
    var buf: [30]u8 = undefined;
    const ermsg = std.fmt.bufPrint(&buf, "{}: invalid opcode", .{self.opcode});
    @panic(ermsg);
}

///Implied addressing mode
pub fn imp(self: *Self) u8 {
    self.addr_mode = .{
        .a = self.a,
    };
    return 0;
}

///Immediate addressing mode
pub fn imm(self: *Self) u8 {
    self.addr_mode = .{
        .immediate = self.bus.read(self.pc),
    };
    self.pc += 1;
    return 0;
}

///Zero Page addressing mode
pub fn zp0(self: *Self) u8 {
    self.addr_mode = .{
        .zero = self.bus.read(self.pc),
    };
    self.pc += 1;
    return 0;
}

///Zero page + x addressing mode
pub fn zpx(self: *Self) u8 {
    self.addr_mode = .{
        .zerox = self.bus.read(self.pc) +% self.x,
    };
    self.pc += 1;
    return 0;
}

pub fn zpy(self: *Self) u8 {
    self.addr_mode = .{
        .zeroy = self.bus.read(self.pc) +% self.y,
    };
    self.pc += 1;
    return 0;
}

pub fn rel(self: *Self) u8 {
    self.addr_mode = .{
        .relative = @bitCast(self.bus.read(self.pc)),
    };
    self.pc += 1;
    return 0;
}

///Absolute addressing mode
pub fn abs(self: *Self) u8 {
    const addr_low: u16 = self.bus.read(self.pc);
    self.pc += 1;
    const addr_high: u16 = self.bus.read(self.pc);
    self.pc += 1;
    const addr: u16 = (addr_high << 0x8) | addr_low;
    self.addr_mode = .{
        .abs = addr,
    };
    return 0;
}

///Absolute + x addressing mode
pub fn abx(self: *Self) u8 {
    const addr_low: u16 = self.bus.read(self.pc);
    self.pc += 1;
    const addr_high: u16 = self.bus.read(self.pc);
    self.pc += 1;
    var addr = (addr_high << 0x8) | addr_low;
    addr += self.x;
    self.addr_mode = .{
        .absx = addr,
    };
    return if ((addr & 0xff00) != (addr_high << 0x8)) 1 else 0;
}

///Absolute + y addressing mode
pub fn aby(self: *Self) u8 {
    const addr_low: u16 = self.bus.read(self.pc);
    self.pc += 1;
    const addr_high: u16 = self.bus.read(self.pc);
    self.pc += 1;
    var addr = (addr_high << 0x8) | addr_low;
    addr += self.y;
    self.addr_mode = .{
        .absx = addr,
    };
    return if ((addr & 0xff00) != (addr_high << 0x8)) 1 else 0;
}

///Indirect addressing mode
pub fn ind(self: *Self) u8 {
    const ptr_low: u16 = self.bus.read(self.pc);
    self.pc += 1;
    const ptr_high: u16 = self.bus.read(self.pc);
    const ptr = (ptr_high << 0x8) | ptr_low;
    self.pc += 1;
    if (ptr_low == 0x00ff) {
        const addr_low: u16 = self.bus.read(ptr);
        const addr_high: u16 = self.bus.read(ptr & 0xff00);
        const addr: u16 = (addr_high << 0x8) | addr_low;
        self.addr_mode = .{
            .ind = addr,
        };
    } else {
        const addr_low: u16 = self.bus.read(ptr);
        const addr_high: u16 = self.bus.read(ptr + 1);
        const addr: u16 = (addr_high << 0x8) | addr_low;
        self.addr_mode = .{
            .ind = addr,
        };
    }
    return 0;
}

///Indirect + x addressing mode
pub fn izx(self: *Self) u8 {
    const zero_addr = self.bus.read(self.pc) +% self.x;
    const addr_low: u16 = self.bus.read(zero_addr);
    const addr_high: u16 = self.bus.read(zero_addr +% 1);
    const addr: u16 = (addr_high << 0x8) | addr_low;
    self.addr_mode = .{
        .indx = addr,
    };
    return 0;
}

///Indirect + y addressing mode
pub fn izy(self: *Self) u8 {
    const zero_addr = self.bus.read(self.pc);
    const addr_low: u16 = self.bus.read(zero_addr);
    const addr_high: u16 = self.bus.read(zero_addr +% 1);
    var addr: u16 = (addr_high << 0x8) | addr_low;
    addr +%= self.y;
    return if ((addr & 0xff00) != (addr_high << 0x8)) 1 else 0;
}

fn set_zn(self: *Self, result: u8) void {
    self.status.Z = @intFromBool(result == 0);
    self.status.N = @intFromBool(result & 0x80 != 0);
}

test set_zn {
    var cpu: Self = undefined;
    cpu.set_zn(1);
    try testing.expectEqual(cpu.status.Z, 0);
    cpu.set_zn(0);
    try testing.expectEqual(cpu.status.Z, 1);
    cpu.set_zn(0x80);
    try testing.expectEqual(cpu.status.N, 1);
    cpu.set_zn(1);
    try testing.expectEqual(cpu.status.N, 0);
}

fn push(self: *Self, value: u8) void {
    self.bus.write(0x0100 + self.sp, value);
    self.sp -= 1;
}

fn pop(self: *Self) u8 {
    self.sp += 1;
    const value = self.bus.read(0x0100 + self.sp);
    return value;
}

fn irq(self: *Self) void {
    if (self.status.I == 0) {
        self.push((self.pc >> 0x8) & 0xff);
        self.push(self.pc & 0xff);
        self.status.I = 1;
        self.status.B = 0;
        self.status.U = 1;

        self.push(self.status);

        const addr_low: u16 = self.bus.read(IRQ_BASE_ADDRESS);
        const addr_high: u16 = self.bus.read(IRQ_BASE_ADDRESS + 1);
        self.pc = (addr_high << 0x8) | addr_low;
        self.cycles = 7;
    }
}

fn nmi(self: *Self) void {
    self.push((self.pc >> 0x8) & 0xff);
    self.push(self.pc & 0xff);
    self.status.I = 1;
    self.status.B = 0;
    self.status.U = 1;
    self.push(self.status);
    const addr_low: u16 = self.bus.read(NMI_BASE_ADDRESS);
    const addr_high: u16 = self.bus.read(NMI_BASE_ADDRESS + 1);
    self.pc = (addr_high << 0x8) | addr_low;
    self.cycles = 8;
}

const Self = @This();
pub const Status = packed struct(u8) {
    N: u1 = 0,
    O: u1 = 0,
    U: u1 = 0,
    B: u1 = 0,
    D: u1 = 0,
    I: u1 = 0,
    Z: u1 = 0,
    C: u1 = 0,
};

const Instruction = struct {
    name: []const u8,
    opcode: fn (*Self) u8,
    addr_mode: fn (*Self) u8,
    cycles: u8,
};

const AddressMode = union(enum) {
    a: u8,
    immediate: u8,
    zero: u8,
    zerox: u8,
    zeroy: u8,
    relative: i8,
    abs: u16,
    absx: u16,
    absy: u16,
    ind: u16,
    indx: u16,
    indy: u16,
    inline fn value(self: @This(), cpu: *Self) u8 {
        return switch (self) {
            .a, .immediate => |v| v,
            .relative => |v| @bitCast(v),
            inline else => |addr| cpu.bus.read(addr),
        };
    }
    inline fn address(self: @This()) u16 {
        return switch (self) {
            .abs, .absx, .absy, .ind, .indx, .indy => |addr| addr,
            .zero, .zerox, .zeroy => |addr| addr,
            .relative => |v| @as(u8, @bitCast(v)),
            inline else => |v| v,
        };
    }

    inline fn ptr(self: @This(), cpu: *Self) *u8 {
        return switch (self) {
            .abs, .absx, .absy, .ind, .indx, .indy => |addr| cpu.bus.ptr(addr),
            .a => &cpu.a,
            .zero, .zerox, .zeroy => |addr| cpu.bus.ptr(addr),
            .immediate, .relative => unreachable,
        };
    }
};

const std = @import("std");
const testing = std.testing;
const Bus = @import("bus.zig");
