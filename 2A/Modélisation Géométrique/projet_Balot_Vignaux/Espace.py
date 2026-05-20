import pygame
import numpy as np

class Espace:
    def __init__(self, largeur, hauteur, foule=None):
        self.largeur = largeur
        self.hauteur = hauteur
        self.foule = []
        self.cible = np.array([largeur - 50, hauteur / 2])

    def creer_Octree(self, dimension):
        # Implémentation d'une octree 2D pour optimiser les calculs de séparation
        n = 4**dimension
        self.octree = [[[] for _ in range(n)] for _ in range(n)]

    def maj_octree(self, personne, new_num_boite_x, new_num_boite_y):
        if (personne.num_boite_x != new_num_boite_x) or (personne.num_boite_y != new_num_boite_y):
            # Retirer la personne de l'ancienne boîte
            self.octree[personne.num_boite_x][personne.num_boite_y].remove(personne)
            # Ajouter la personne à la nouvelle boîte
            self.octree[new_num_boite_x][new_num_boite_y].append(personne)
            # Mettre à jour les indices de boîte de la personne
            personne.num_boite_x = new_num_boite_x
            personne.num_boite_y = new_num_boite_y

        

    

    