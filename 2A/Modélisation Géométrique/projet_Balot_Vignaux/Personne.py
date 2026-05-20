import pygame
import numpy as np

DENSITE = 1/7
MAX_SPEED = 4
MAX_FORCE = 0.1

def limiter(vecteur, max_val):
    norme = np.linalg.norm(vecteur)
    if norme > max_val and norme > 0:
        return (vecteur / norme) * max_val
    return vecteur


class Personne:
    def __init__(self, x, y, num_boite_x, num_boite_y, label = "PRUDENT", masse = 70, couleur = (0, 150, 255)):
        self.pos = np.array([float(x), float(y)])
        self.v = (np.random.rand(2)-0.5)*2 #Vitesse aléatoire de départ
        self.a = np.array([0.0, 0.0])

        self.label = label

        self.masse = masse
        self.rayon = DENSITE * masse
        self.couleur = couleur
        self.num_boite_x = num_boite_x
        self.num_boite_y = num_boite_y

    def calculer_voisinage(self, espace):
        voisinage = []
        for dx in [-1, 0, 1]:
            for dy in [-1, 0, 1]:
                num_boite_x = self.num_boite_x + dx
                num_boite_y = self.num_boite_y + dy
                if 0 <= num_boite_x < len(espace.octree) and 0 <= num_boite_y < len(espace.octree[0]):
                    voisinage += espace.octree[num_boite_x][num_boite_y]
        return voisinage

    def separation(self, espace):
        distance_evitement = self.rayon * 2.5
        force_repulsion = np.array([0.0, 0.0])
        total = 0
        
        voisinage = self.calculer_voisinage(espace)

        for autre in voisinage:
            dist = np.linalg.norm(self.pos - autre.pos)

            if 0 < dist < distance_evitement:
                diff = self.pos - autre.pos
                diff = diff/dist
                force_repulsion += diff
                total += 1
        
        if total > 0:
            force_repulsion = force_repulsion/total
            if np.linalg.norm(force_repulsion) > 0:
                v_desiree = limiter(force_repulsion, MAX_SPEED)
                
                force_pilotage = v_desiree - self.v
                force_repulsion = limiter(force_pilotage, MAX_FORCE)
                    
        return force_repulsion


    def update(self, espace, hauteur, largeur, dt=1):
        self.v += self.a * dt
        self.v *= 0.98
        self.v = limiter(self.v, MAX_SPEED)
        self.a *= 0
        futur_pos = self.pos + self.v * dt

        voisinage = self.calculer_voisinage(espace)

        for p in voisinage:
            if p != self and np.linalg.norm(futur_pos-p.pos)<(p.rayon + self.rayon) :
                futur_pos = self.pos

        if futur_pos[0]<0:
            futur_pos[0] = 0
        if futur_pos[0]>largeur:
            futur_pos[0] = largeur

        if futur_pos[1]<0:
            futur_pos[1] = 0
        if futur_pos[1]>hauteur:
            futur_pos[1] = hauteur

        self.pos = futur_pos
        
        
    def appliquer_force(self, force):
        # deuxième loi de Newton : a = F / m
        self.a += force / self.masse

    def aller_vers(self, cible):
        # Force qui pousse l'homme vers un point précis
        desir = cible - self.pos
        dist = np.linalg.norm(desir)
        if dist > 0:
            desir = (desir / dist) * MAX_SPEED
            force_pilotage = desir - self.v
            return limiter(force_pilotage, MAX_FORCE)
        return np.array([0.0, 0.0])

    def show(self, screen):
        pygame.draw.circle(screen, (0, 150, 255), self.pos.astype(int), self.rayon)


# Séparation : Éviter de marcher sur les autres (force répulsive si trop proche).

# Cible (Sortie) : Une force qui tire tout le monde vers un point (x,y). 
