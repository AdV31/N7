import pygame
import numpy as np
from Personne import *
from Espace import *

def main():
    pygame.quit()
    pygame.init()
    largeur = 1024
    hauteur = 512
    screen = pygame.display.set_mode((largeur, hauteur))
    clock = pygame.time.Clock()
    dt = clock.tick(60) / 1000.0
    LABELS = ["PRESSE", "PRUDENT"]
    d = {"PRESSE": ((255,0,0), 8.0, 14.0), "PRUDENT": ((0,0,255), 14.0, 8.0), "NORMAL":((150,150,150), 14.0, 10.0)}

    PROFONDEUR_ESPACE=3
    NB_BOITE_PAR_DIM = 2**PROFONDEUR_ESPACE
    LARGEUR_BOITE = largeur // NB_BOITE_PAR_DIM
    HAUTEUR_BOITE = hauteur // NB_BOITE_PAR_DIM
    TAILLE_POPULATION = 100

    # génération aléatoire
    foule = []
    espace = Espace(largeur, hauteur, foule)
    espace.creer_Octree(PROFONDEUR_ESPACE)
    for _ in range (TAILLE_POPULATION):
        masse = np.random.randint(40, 100)
        rayon = DENSITE * masse
        abs = np.random.randint(0, largeur)
        ord = np.random.randint(0, hauteur)

        label = np.random.choice(LABELS)
        #label = "NORMAL"
        couleur = d[label][0]
        verifie = False
        while not verifie:
            empieter = False
            for p in foule:
                if np.linalg.norm([abs, ord] - p.pos)< rayon+p.rayon:
                    abs = np.random.randint(0, largeur)
                    ord = np.random.randint(0, hauteur)
                    empieter = True
                    break
            if not empieter:
                verifie = True
        num_boite_x = abs // LARGEUR_BOITE
        num_boite_y = ord // HAUTEUR_BOITE
        p = Personne(abs, ord, num_boite_x, num_boite_y, label, masse, couleur)
        espace.octree[num_boite_x][num_boite_y].append(p)
        foule.append(p)

    cible = np.array([750, 300])

    running = True
    while running:
        screen.fill((30, 30, 30)) 

        # Dessiner Octree
        for i in range (NB_BOITE_PAR_DIM):
            x = LARGEUR_BOITE*(i)
            pygame.draw.line(screen, (50,50,50), (x, 0), (x, hauteur))

            y= HAUTEUR_BOITE*(i)
            pygame.draw.line(screen, (50,50,50), (0, y), (largeur, y))
        
        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                running = False
            # déplace la cible en cliquant
            if event.type == pygame.MOUSEBUTTONDOWN:
                cible = np.array(pygame.mouse.get_pos())

        for p in foule:
            f_sep = p.separation(espace)
            f_but = p.aller_vers(cible)

            p.appliquer_force(f_sep * d[p.label][1])
            p.appliquer_force(f_but * d[p.label][2])
            
            p.update(espace, hauteur, largeur)
                
            new_num_boite_x = int(p.pos[0]) // LARGEUR_BOITE
            new_num_boite_y = int(p.pos[1]) // HAUTEUR_BOITE
            espace.maj_octree(p, new_num_boite_x, new_num_boite_y)
            
            pygame.draw.circle(screen, p.couleur, p.pos.astype(int), p.rayon)

        # cible
        pygame.draw.circle(screen, (0, 255, 0), cible.astype(int), 5)
        
        pygame.display.flip()
        clock.tick(60)

    pygame.quit()

if __name__ == "__main__":
    main()