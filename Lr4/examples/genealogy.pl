% Genealogy example for LR4 tests and demo (adapted from LR1 idea).

parent(ivan, maria).
parent(elena, maria).
parent(ivan, pavel).
parent(elena, pavel).
parent(maria, olga).
parent(alexey, olga).
parent(maria, nikita).
parent(alexey, nikita).
parent(pavel, roman).
parent(svetlana, roman).

male(ivan).
male(pavel).
male(alexey).
male(nikita).
male(roman).

female(elena).
female(maria).
female(olga).
female(svetlana).

mother(X, Y) :- parent(X, Y), female(X).
father(X, Y) :- parent(X, Y), male(X).
grandparent(X, Y) :- parent(X, Z), parent(Z, Y).

ancestor(X, Y) :- parent(X, Y).
ancestor(X, Y) :- parent(X, Z), ancestor(Z, Y).

sibling(X, Y) :- parent(P, X), parent(P, Y), X \= Y.

other_child(P, X) :- parent(P, Y), Y \= X.
only_child(X) :- parent(P, X), \+ other_child(P, X).

% Cut example: preferred parent relation returns mother first, then father.
preferred_parent(X, Y) :- mother(X, Y), !.
preferred_parent(X, Y) :- father(X, Y).
