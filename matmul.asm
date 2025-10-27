section .text
global mm

mm:
    xor r10,r10
    
row_loop:
    cmp r10,rcx
    jae done
    xor r11,r11
    
col_loop:
    cmp r11,r8
    jae next_row
    vpxor ymm0,ymm0,ymm0
    xor r12,r12
    
k_loop:
    cmp r12,r9
    jae col_continue
    vmovdqu16 ymm4,[rdi+r10*STRIDE_A+r12*2]
    vmovdqu16 ymm5,[rsi+r12*STRIDE_B+r11*2]
    vpmovzxwd ymm4,ymm4
    vpmovzxwd ymm5,ymm5
    vpmaddwd ymm4,ymm4,ymm5
    vpaddd ymm0,ymm0,ymm4
    add r12,BLOCK_SIZE
    jmp k_loop
    
col_continue:
    vextracti128 xmm1,ymm0,1
    vpaddd xmm0,xmm0,xmm1
    vmovdqu [rdx+r10*STRIDE_C+r11*4],xmm0
    add r11,BLOCK_SIZE
    jmp col_loop
    
next_row:
    add r10,BLOCK_SIZE
    jmp row_loop
    
done:
    vzeroupper
    ret
