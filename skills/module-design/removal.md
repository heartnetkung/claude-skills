# Cutting a contract back

Run on **every edit to a `contract.md`, over the clauses the diff touches**; once the prose passes
~180 lines (clauses only, not `Sites:` lines), over the whole file. A clause that is a borderline
call, or a cut you cannot place: read `removal-why.md`, next to this file, for the reasoning.

**The warning goes next to the dangerous site.** A fact belongs wherever someone could break it,
even in two places: two contracts carrying one cross-module rule both bind. What goes is the copy
where nothing dangerous happens. A module that only *obeys* a rule names it in a line and stops.

Clause by clause, stop at the first yes:

0. **Does a design doc already say it?** → cite its heading; keep only the enforcing function,
   the direction that hurts and the gaps accepted.
1. **Does the code already say it?** Grep for the clause's pointers, read its `Sites:` line and the
   symbols it names → delete it here.
2. **Do the code and the contract cite each other?** The contract keeps the caller's assumption,
   the site keeps the mechanism; each side cuts to a pointer at the other.
3. **Does another clause in this file say it?** → delete the second copy.
4. **Is it a number your own run measured?** → delete it. A vendor's cap, a retention window or a
   protocol limit is the rule itself, and stays.
5. **Has the consumer it was written for landed?** → it now repeats that consumer's contract.
6. **Is it a rejected alternative, or a "don't fix this"?** → a comment at that line.
7. **Does every citation and `Sites:` entry still resolve?** The project's check holds the pointers;
   fix a rename here; a consumer gone
   is question 5.

**Compress what survives.** Past two paragraphs a clause is arguing, not binding: keep the rule and
the direction of error it guards, and cut the case made for it.

**Move rather than drop**, except numbers: confirm the fact sits at its site before deleting it here;
with no such site it stays, however long the file. Grep for the contract and the removed heading to
fix what pointed at it. The outcome is which facts moved, never a line count.
