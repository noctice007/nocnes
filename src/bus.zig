const RAM_SIZE: usize = 1024 * 2;
const PPU_REG_SIZE: usize = 0x8;
const APU_REG_SIZE: usize = 0x18;
const CART_SIZE: usize = 0xbfe0;

ram: [RAM_SIZE]u8 = [_]u8{0} ** RAM_SIZE,
ppu: [PPU_REG_SIZE]u8 = [_]u8{0} ** PPU_REG_SIZE,
apu: [APU_REG_SIZE]u8 = [_]u8{0} ** APU_REG_SIZE,
cart: [CART_SIZE]u8 = [_]u8{0} ** CART_SIZE,

pub fn read(self: Self, addr: u16) u8 {
    return switch (addr) {
        0x0000...0x1fff => self.ram[addr % RAM_SIZE], //For RAM
        0x2000...0x3fff => self.ppu[(addr - 0x2000) % PPU_REG_SIZE], //For PPU
        0x4000...0x4017 => self.apu[(addr - 0x4000) % APU_REG_SIZE], //For APU
        0x4018...0x401f => unreachable, //Disabled
        0x4020...0xffff => unreachable, //For cart
    };
}

pub fn write(self: *Self, addr: u16, value: u8) void {
    switch (addr) {
        0x0000...0x1fff => self.ram[addr % RAM_SIZE] = value,
        0x2000...0x3fff => self.ppu[(addr - 0x2000) % PPU_REG_SIZE] = value,
        0x4000...0x4017 => self.apu[(addr - 0x4000) % APU_REG_SIZE] = value,
        0x4018...0x401f => unreachable, //Disabled
        0x4020...0xffff => unreachable, //For cart
    }
}

pub fn ptr(self: *Self, addr: u16) *u8 {
    switch (addr) {
        0x0000...0x1fff => &self.ram[addr % RAM_SIZE],
        0x2000...0x3fff => &self.ppu[(addr - 0x2000) % PPU_REG_SIZE],
        0x4000...0x4017 => &self.apu[(addr - 0x4000) % APU_REG_SIZE],
        0x4018...0x401f => unreachable, //Disabled
        0x4020...0xffff => unreachable, //For cart
    }
}

const Self = @This();

const std = @import("std");
