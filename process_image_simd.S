/*  process_image_simd.S
 
    MI01 - TP Assembleur 2 à 5

    Réalise le traitement d'une image bitmap 32 bits par pixel.
    Implémentation SIMD
*/

.file "process_image_simd.S"
.intel_syntax noprefix
.section .note.GNU-stack,"",@progbits


.text

/***********************************************************************
  Sous-programme process_image_simd
    
  Réalise le traitement d'une image 32 bits.
  
  Le passage des paramètres respecte les conventions x64 sous Linux
  
  Par registres :
            Largeur de l'image : rdi
            Hauteur de l'image : rsi
            Pointeur sur l'image source : rdx
            Pointeur sur l'image tampon 1 : rcx
            Pointeur sur l'image tampon 2 : r8
            Pointeur sur l'image finale : r9  
  
  Les registes rbx, rbp, r12, r13, r14, et r15 doivent être sauvegardés
  si vous les utilisez (sauvegarde par l'appelé). Les autres registres 
  peuvent être modifiés sans risque (sauvegardés par l'appelant).
***********************************************************************/

.global process_image_simd
process_image_simd:  
            push    rbp
            mov     rbp, rsp

			imul rdi, rsi
			test rdi, rdi
			jz epilogue


            /***********************************************************
              Ajoutez votre code ici
            ***********************************************************/
            //vecteur 1
            mov eax, 0x00095C1B
            movd xmm1, eax
            pshufd xmm1, xmm1, 0

            pcmpeqw xmm2, xmm2
			psrlw xmm2, 15 # 0x0001

			pcmpeqd xmm3, xmm3
			pslld xmm3, 24


loop_simd:
			movdqa xmm0, [rdx + rdi*4 - 16]
			pmaddubsw xmm0, xmm1
			pmaddwd xmm0, xmm2
			psrld xmm0, 7 //diviser par 128
			por xmm0, xmm3

			movdqa [rcx + rdi*4 - 16], xmm0
			sub rdi, 4
			ja loop_simd

epilogue:
            pop     rbp
            ret
