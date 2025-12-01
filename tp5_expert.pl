% ========================================
% TP5 : Système expert medical en Prolog
% ========================================

% ------------------------------
% Partie 1 : Base de connaissances
% ------------------------------

% Symptômes caractéristiques de chaque maladie
symptomes(grippe, [fievre, courbatures, fatigue, toux]).
symptomes(angine, [mal_gorge, fievre]).
symptomes(covid, [fievre, toux, fatigue]).
symptomes(allergie, [eternuements, nez_qui_coule]).

% ------------------------------
% Partie 2 : Interaction avec l'utilisateur
% ------------------------------
:- dynamic reponse/2.  % permet de memoriser les reponses utilisateur
% prédicat pour demander à l'utilisateur
a_symptome(S) :-
    reponse(S, oui), !. % si déjà répondu "oui"
a_symptome(S) :-
    reponse(S, non), !, fail. % si déjà répondu "non"
a_symptome(S) :-
    \+ reponse(S, _), % si jamais posé
    format("Avez-vous ~w ? (o/n) : ", [S]),
    read(R),
    traiter_reponse(S, R).

% memoriser la reponse
traiter_reponse(S, o) :- assert(reponse(S, oui)).
traiter_reponse(S, n) :- assert(reponse(S, non)), fail.

% règles des maladies basées sur les réponses utilisateur
maladie(grippe) :-
    a_symptome(fievre),
    a_symptome(courbatures),
    a_symptome(fatigue).

maladie(angine) :-
    a_symptome(mal_gorge),
    a_symptome(fievre).

maladie(covid) :-
    a_symptome(fievre),
    a_symptome(toux),
    a_symptome(fatigue).

maladie(allergie) :-
    a_symptome(eternuements),
    a_symptome(nez_qui_coule),
    \+ a_symptome(fievre). % pas de fièvre

% trouver toutes les maladies compatibles
trouver_maladies(L) :-
    findall(M, maladie(M), L).

% ------------------------------
% Partie 3 : Explication du diagnostic
% ------------------------------

explication(Maladie) :-
    symptomes(Maladie, Liste),
    findall(S, (member(S, Liste), reponse(S, oui)), Confirmes),
    format("  Symptômes confirmés pour ~w : ~w~n", [Maladie, Confirmes]).

% afficher résultats
afficher_resultats([]) :-
    write("Aucune maladie trouvée."), nl.
afficher_resultats(L) :-
    write("Diagnostics possibles :"), nl,
    forall(member(M, L), (
        write("- "), write(M), nl,
        explication(M)
    )).

% ------------------------------
% Prédicat principal
% ------------------------------
expert :-
    retractall(reponse(_, _)),      % effacer les anciennes réponses
    trouver_maladies(L),
    afficher_resultats(L).
