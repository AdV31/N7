

Au vu de l'instabilité des machines, il est possible que vous ayez des problèmes à la compilation ou à l'exécution des codes sur GPU

Problème 1 : 
------------

**compilation** - les outils CUDA ne sont pas bien installés sur votre machine

gemm_collection.c:3:10: erreur fatale: cublas_v2.h : Aucun fichier ou dossier de ce nom
    3 | #include <cublas_v2.h>
      |          ^~~~~~~~~~~~~

Problème 2
----------

**exécution** - GPU mal configuré ? trop occupé ?

./testing 2 10000
5025 milliseconds elapsed in sequential

libgomp: nvptx_alloc error: out of memory

libgomp: device memory allocation fail

Solution rustine aux problèmes
------------------------------

Se connecter sur une autre machine (possiblement d'une autre salle) via ssh pour compiler et exécuter.
Vous pouvez continuer à éditer à partir de la machine sur laquelle vous êtes connecté physiquement.

rappel : Les machines peuvent être nommées via leur salle : exemple C201-01, le second nombre variant suivant le nombre de machine de la salle.

rappel : 

- commande pour identifier le GPU


    nvidia-smi -L 

- commande pour voir l'occupation (dynamique)

    nvidia-smi -l