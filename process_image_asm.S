/*  process_image_asm.S
 
    MI01 - TP Assembleur 2 à 5

    Réalise le traitement d'une image bitmap 32 bits par pixel.
*/

.file "process_image_asm.S"
.intel_syntax noprefix

.section .note.GNU-stack,"",@progbits
.text

/***********************************************************************
  Sous-programme process_image_asm 
    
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

.global process_image_asm
process_image_asm:
            push    rbp
            mov     rbp, rsp


            /***********************************************************
              Conversion en niveaux de gris
             **********************************************************/ 

            # Calcul du nombre de pixels de l'image dans rdi.
            push    rdi           # Sauvegarde de la largeur de l'image
            imul    rdi, rsi      # rdi <- largeur x hauteur



            /* On itère sur chaque pixel en partant du dernier pixel
            jusqu'au premier pixel. rdi contient en fait le nombre de 
            pixels restants à traiter. */
loop_gs:

            /***********************************************************
              Ajoutez votre code pour la partie 1 (niveaux de gris) ici
             **********************************************************/
			#mov dword ptr [rcx + rdi*4-4],0xFFFF00FF

			movzx 	eax, BYTE PTR [rdx+rdi*4-4]
			movzx 	r10d, BYTE PTR [rdx+rdi*4-3]
			movzx 	r11d, BYTE PTR [rdx+rdi*4-2]


			imul eax, 54
			imul r10d, 183
			imul r11d, 18

			add eax, r10d
			add eax, r11d

			shr eax, 8

			or eax, 0xFF000000
			mov dword ptr [rcx + rdi*4-4], eax

            sub     rdi, 1        # Un pixel de moins à traiter
            ja      loop_gs


            pop     rdi           # rdi <- largeur de l'image en pixels

            jmp     epilogue      # Supprimer ce saut pour activer le détecteur de contours


            /***********************************************************
              Détecteur de contours de Sobel

              Ajoutez votre code pour la partie 2 (Sobel) ici
             **********************************************************/ 
			cmp		rdi, 3
			jb 		epilogue
			cmp		rsi, 3
			jb 		epilogue

			mov 	rdx, rdi
			mov 	r10, rcx
			lea 	r11, [r8+rdx*4+4]
			sub 	rsi, 2

loop_lines:
			lea 	rdi, [rdx - 2]

loop_cols:
			#mov dword ptr [r10], 0xff00ff00
			#mov dword ptr [r11], 0xff00ff00

			#a11
			movzx eax, byte ptr [r10]
			mov ecx, eax
			neg eax

			#a12
			movzx r8d, byte ptr [r10+4]
			add ecx, r8d
			add ecx, r8d

			#a13
			movzx r8d, byte ptr [r10+8]
			add eax, r8d
			add ecx, r8d

			#a21
			movzx r8d, byte ptr [r10+rdx*4]
			sub eax, r8d
			sub eax, r8d

			#a23
			movzx r8d, byte ptr [r10+rdx*4+8]
			add eax, r8d
			add eax, r8d

			#a31
			movzx r8d, byte ptr [r10+rdx*8]
			sub eax, r8d
			sub ecx, r8d

			#a32
			movzx r8d, byte ptr [r10+rdx*8+4]
			sub ecx, r8d
			sub ecx, r8d

			#a33
			movzx r8d, byte ptr [r10+rdx*8+8]
			add eax, r8d
			sub ecx, r8d

			#Gx absolu
			mov r8d,eax
			sar r8d,31
			xor eax,r8d
			sub eax,r8d
			#Gy ab
			mov r8d,ecx
			sar r8d,31
			xor ecx,r8d
			sub ecx,r8d

			#calcul de Gradient
			add eax,ecx
			mov ecx,255
			sub ecx,eax
			cmp ecx,0
			jge sobel_store
			mov ecx,0

sobel_store:
			#or ecx,0xff000000
			#mov dword ptr[r11],ecx

			#decaler
			mov eax, ecx
			shl eax, 8
			or ecx, eax
			shl eax, 8
			or ecx, eax

			or ecx, 0xff000000
			mov dword ptr [r11], ecx


			add	r10, 4
			add r11, 4
			sub rdi, 1
			ja loop_cols

			add r10, 8
			add r11, 8
			sub rsi, 1
			ja loop_lines


epilogue:   pop     rbp           # Dépiler le pointeur de cadre de pile sauvegardé
            ret                   # Retour à l'appelant
