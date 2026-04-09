"""Unification and substitution primitives."""

from __future__ import annotations

from typing import Optional

from .terms import Atom, Compound, Number, Term, Variable

Substitution = dict[Variable, Term]


def walk(term: Term, subst: Substitution) -> Term:
    """Dereferences a variable through substitution links."""

    while isinstance(term, Variable) and term in subst:
        nxt = subst[term]
        if nxt == term:
            break
        term = nxt
    return term


def apply_substitution(term: Term, subst: Substitution) -> Term:
    """Recursively applies substitution to a term."""

    term = walk(term, subst)
    if isinstance(term, Compound):
        return Compound(term.functor, tuple(apply_substitution(a, subst) for a in term.args))
    return term


def occurs_in(var: Variable, term: Term, subst: Substitution) -> bool:
    """Checks whether var occurs in term under substitution."""

    term = walk(term, subst)
    if term == var:
        return True
    if isinstance(term, Compound):
        return any(occurs_in(var, arg, subst) for arg in term.args)
    return False


def unify(
    left: Term, right: Term, subst: Substitution, occur_check: bool = False
) -> Optional[Substitution]:
    """Attempts to unify two terms; returns extended substitution or None."""

    left = walk(left, subst)
    right = walk(right, subst)

    if left == right:
        return subst
    if isinstance(left, Variable):
        if occur_check and occurs_in(left, right, subst):
            return None
        new_subst = dict(subst)
        new_subst[left] = right
        return new_subst
    if isinstance(right, Variable):
        if occur_check and occurs_in(right, left, subst):
            return None
        new_subst = dict(subst)
        new_subst[right] = left
        return new_subst
    if isinstance(left, Atom) and isinstance(right, Atom):
        return subst if left.name == right.name else None
    if isinstance(left, Number) and isinstance(right, Number):
        return subst if left.value == right.value else None
    if isinstance(left, Compound) and isinstance(right, Compound):
        if left.functor != right.functor or len(left.args) != len(right.args):
            return None
        current = dict(subst)
        for a, b in zip(left.args, right.args):
            current = unify(a, b, current, occur_check=occur_check)
            if current is None:
                return None
        return current
    return None
