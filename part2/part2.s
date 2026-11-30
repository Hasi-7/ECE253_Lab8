.globl _start
_start:

    li s0, 0xFF200000 #* LED address
    li s1, 0xFF200050 #* Button address
    li s2, 0 #* Current number (s2=0)
    li s3, 0 #* Start/Stop flag (s3=0)
    li s4, 500000 #* Delay counter (s4=500000)
    li s6, 255 #* Max value for s2
    li s7, 0xFF20005C #* Edgecapture register address

    sw  s2, 0(s0) #* write initial value to LED

LOOP:
    lw   t0, 0(s7)           #* Read edge capture at 0xFF20005C
    andi t0, t0, 0xF         #* Keep all four KEY bits
    beqz t0, CHECK_RUNNING   #* No new key event
    sw   t0, 0(s7)           #* Clear the bits we just read
    xori s3, s3, 1           #* Toggle running/paused
CHECK_RUNNING:
    beqz s3, LOOP            #* While paused, keep polling
    bne  s2, s6, INCREMENT   #* if s2 is NOT 255, skip the reset
    li   s2, -1              #* s2 was 255: set to -1 so the next line makes it 0
INCREMENT:
    addi s2, s2, 1           #* increment (255 → -1 → 0 wraps here)
    sw   s2, 0(s0)           #* show on LEDs
    mv   s5, s4              #* load delay count (500000)
SUB_LOOP:
    addi s5, s5, -1          #* count down
    bnez s5, SUB_LOOP        #* keep counting until 0
    j    LOOP
END: j END
    