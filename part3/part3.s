.globl _start
_start:

    li s0, 0xFF200000 #* LED address
    li s1, 0xFF200050 #* Button address
    li s2, 0 #* Current number (s2=0)
    li s3, 0 #* Start/Stop flag (s3=0)
    li s6, 255 #* Max value for s2
    li s7, 0xFF20005C #* Edgecapture register address
    li s8, 0xFF202000 #* Timer base address

    sw  s2, 0(s0) #* write initial value to LED

#! One time hardware clock setup
    li t1, 0xFF202000    #!Timer base address
    li t2, 0x7840
    sw t2, 8(t1)         #!Low 16 bits
    li t2, 0x017D
    sw t2, 12(t1)        #!High 16 bits
    sw zero, 0(t1)       #!Clear any old timeout
    li t2, 0b0110       #!START = 1, CONT = 1
    sw t2, 4(t1)         #!Start the timer in continuous mode


LOOP:
    lw   t0, 0(s7)           #* Read edge capture at 0xFF20005C
    andi t0, t0, 0xF         #* Keep all four KEY bits
    beqz t0, CHECK_TIMER     #* No new key event
    sw   t0, 0(s7)           #* Clear the bits we just read
    xori s3, s3, 1           #* Toggle running/paused
CHECK_TIMER:
    lw   t1, 0(s8)           #* Read the timer status register
    andi t1, t1, 1           #* Keep only bit 0 (TO)
    beqz t1, LOOP            #* If TO is 0, go check the keys again
    sw   zero, 0(s8)         #* Acknowledge the timeout by clearing TO
    beqz s3, LOOP            #* While paused, keep polling
    addi  s2, s2, 1
    andi s2, s2, 0xFF
    sw s2, 0(s0)
    j LOOP
    
END: j END
    