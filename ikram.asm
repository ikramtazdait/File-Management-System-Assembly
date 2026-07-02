data segment
   id_fic     dw 0
   taille_fic dw 0
   opt        db 0

   menu_txt   db 10,13,'--- MENU DES FICHIERS ---',10,13
              db '1 : Creer Fichier',10,13
              db '2 : Ouvrir Fichier',10,13
              db '3 : Lire Fichier',10,13
              db '4 : Ecrire Fichier',10,13
              db '5 : Trier Contenu',10,13
              db '6 : Quitter',10,13
              db 'Choix : $'

   msg_nom    db 10,13,'Saisir le nom du fichier : $'
   fichier_nom db 13
               db 13 dup(0)

   msg_succes db 10,13,'Operation reussie !$'
   msg_erreur db 10,13,'Erreur : Impossible de trouver le fichier.$'
   msg_ferme  db 10,13,'Le fichier est ferme.$'
   msg_tri_ok db 10,13,'Tri alphabetique termine.$'

   msg_texte  db 10,13,'Texte a inserer (finir par $) : $'
   zone_texte db 200 dup(0)
data ends

assume cs:code, ds:data
code segment
debut:
   mov ax, data
   mov ds, ax

boucle_app:
   mov ah, 09h
   mov dx, offset menu_txt
   int 21h

   mov ah, 01h
   int 21h
   mov opt, al

   mov ah, 02h
   mov dl, 10
   int 21h

   cmp opt, '1'
   jne verif_2
   jmp f_creer
verif_2:
   cmp opt, '2'
   jne verif_3
   jmp f_ouvrir
verif_3:
   cmp opt, '3'
   jne verif_4
   jmp f_lire
verif_4:
   cmp opt, '4'
   jne verif_5
   jmp f_ecrire
verif_5:
   cmp opt, '5'
   jne verif_6
   jmp f_trier
verif_6:
   cmp opt, '6'
   jne refaire_boucle
   jmp f_quitter
refaire_boucle:
   jmp boucle_app

f_creer:
   call demander_nom
   mov ah, 3Ch
   mov cx, 0
   mov dx, offset fichier_nom+2
   int 21h
   jnc creer_reussi
   jmp erreur_fichier
creer_reussi:
   mov id_fic, ax
   mov ah, 3Eh
   mov bx, id_fic
   int 21h
   mov ah, 09h
   mov dx, offset msg_succes
   int 21h
   jmp boucle_app

f_ouvrir:
   call demander_nom
   mov ah, 3Dh
   mov al, 2
   mov dx, offset fichier_nom+2
   int 21h
   jnc ouvrir_reussi
   jmp erreur_fichier
ouvrir_reussi:
   mov id_fic, ax
   mov ah, 09h
   mov dx, offset msg_succes
   int 21h
   mov ah, 3Eh
   mov bx, id_fic
   int 21h
   mov ah, 09h
   mov dx, offset msg_ferme
   int 21h
   jmp boucle_app

f_lire:
   call demander_nom
   mov ah, 3Dh
   mov al, 0
   mov dx, offset fichier_nom+2
   int 21h
   jnc lire_reussi
   jmp erreur_fichier
lire_reussi:
   mov id_fic, ax

   mov ah, 3Fh
   mov bx, id_fic
   mov cx, 199
   mov dx, offset zone_texte
   int 21h
   mov bx, ax
   mov byte ptr [zone_texte+bx], '$'

   mov ah, 3Eh
   mov bx, id_fic
   int 21h

   mov ah, 02h
   mov dl, 10
   int 21h
   mov dl, 13
   int 21h

   mov ah, 09h
   mov dx, offset zone_texte
   int 21h
   jmp boucle_app

f_ecrire:
   call demander_nom
   mov ah, 3Dh
   mov al, 1
   mov dx, offset fichier_nom+2
   int 21h
   jnc ecrire_reussi
   jmp erreur_fichier
ecrire_reussi:
   mov id_fic, ax

   mov ah, 42h
   mov al, 2
   mov bx, id_fic
   mov cx, 0
   mov dx, 0
   int 21h

   mov ah, 09h
   mov dx, offset msg_texte
   int 21h

   mov ah, 0Ah
   mov dx, offset zone_texte
   mov byte ptr [zone_texte], 198
   int 21h

   mov bx, offset zone_texte+1
   mov cl, [bx]
   mov ch, 0
   mov si, cx

   mov ah, 40h
   mov bx, id_fic
   mov cx, si
   mov dx, offset zone_texte+2
   int 21h

   mov ah, 3Eh
   mov bx, id_fic
   int 21h

   mov ah, 09h
   mov dx, offset msg_succes
   int 21h
   jmp boucle_app

f_trier:
   call demander_nom
   mov ah, 3Dh
   mov al, 2
   mov dx, offset fichier_nom+2
   int 21h
   jnc tri_reussi
   jmp erreur_fichier
tri_reussi:
   mov id_fic, ax

   mov ah, 3Fh
   mov bx, id_fic
   mov cx, 199
   mov dx, offset zone_texte
   int 21h
   mov taille_fic, ax

   mov cx, taille_fic
   cmp cx, 1
   jg prep_tri
   jmp ecriture_finale
prep_tri:
   dec cx

ext_tri:
   mov si, 0
   mov di, cx
   xor bp, bp

int_tri:
   cmp si, di
   jl test_elem
   jmp fin_int_tri
test_elem:
   mov al, [zone_texte+si]
   mov ah, [zone_texte+si+1]
   cmp al, ah
   jg echange_elem
   jmp pas_echange_elem
echange_elem:
   mov [zone_texte+si], ah
   mov [zone_texte+si+1], al
   mov bp, 1
pas_echange_elem:
   inc si
   jmp int_tri
fin_int_tri:
   cmp bp, 0
   jne relance_ext
   jmp ecriture_finale
relance_ext:
   dec cx
   cmp cx, 0
   jg ext_tri

ecriture_finale:
   mov ah, 42h
   mov al, 0
   mov bx, id_fic
   mov cx, 0
   mov dx, 0
   int 21h

   mov ah, 40h
   mov bx, id_fic
   mov cx, taille_fic
   mov dx, offset zone_texte
   int 21h

   mov ah, 3Eh
   mov bx, id_fic
   int 21h

   mov ah, 09h
   mov dx, offset msg_tri_ok
   int 21h
   jmp boucle_app

erreur_fichier:
   mov ah, 09h
   mov dx, offset msg_erreur
   int 21h
   jmp boucle_app

demander_nom proc
   mov ah, 09h
   mov dx, offset msg_nom
   int 21h

   mov ah, 0Ah
   mov dx, offset fichier_nom
   mov byte ptr [fichier_nom], 12
   int 21h

   mov bx, offset fichier_nom+1
   mov cl, [bx]
   mov ch, 0
   mov bx, offset fichier_nom+2
   add bx, cx
   mov byte ptr [bx], 0
   ret
demander_nom endp

f_quitter:
   mov ah, 4Ch
   int 21h

code ends
end debut