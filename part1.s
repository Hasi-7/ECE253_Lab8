    .globl _start
    _start:
        
        li s0, 0xFF200000 #*LED address
        li s1, 0xFF200050 #*Button address
        li s2, 0 #*Current number (s2=0)
        
        sw  s2, 0(s0)
        
        
        POLL: lw   s3, 0(s1) #*read keys
            beqz s3, POLL #*nothing pressed → keep asking

        WAIT: lw   s4, 0(s1) #*read keys again
            bnez s4, WAIT #*still held down → wait for release

        beqz s2, key0
        
                li   s4, 1             #*0b0001 = KEY0's bit
                andi s5, s3, 0x1       #*isolate bit 0
                bne  s5, s4, check_1   #*not KEY0 → try next
        key0:   li   s2, 1              
                j    update_led
        check_1: li  s4, 2             #*0b0010 = KEY1's bit
                and  s5, s3, s4        #* Isolate bit 1, so that we can ignore all other simultaneous key presses
                bne  s5, s4, check_2
                li   s4, 15
                beq  s2, s4, update_led #*if s2=15, do not increment
                addi s2, s2, 1 
                j    update_led
        check_2: li  s4, 4             #*0b0100 = KEY2's bit
                and  s5, s3, s4
                bne  s5, s4, check_3
                li   s4, 1
                beq  s2, s4, update_led
                addi s2, s2, -1 
                j    update_led
        check_3: li s2, 0             #*must be KEY3 → 0b0111
        update_led:
            sw   s2, 0(s0)         #*★ the actual LED I/O
            j    POLL