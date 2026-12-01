# Exercise 12 - BNE Directed Test

main:
    addi $2, $0, 5
    addi $3, $0, 5

    # Test 1: BNE not taken
    bne $2, $3, after_not_taken
    addi $4, $0, 1

after_not_taken:
    addi $3, $0, 6

    # Test 2: BNE taken
    bne $2, $3, after_taken
    addi $4, $0, 99

after_taken:
    addi $5, $0, 0
    addi $6, $0, 3

    # Test 3: Backward BNE loop
loop:
    addi $5, $5, 1
    bne $5, $6, loop

    # Final result
    addi $2, $0, 7
    sw $2, 84($0)

halt:
    j halt
