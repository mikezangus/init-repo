<!-- This README explains how to establish, write, and review requirements in this directory. Use it when a decision changes what someone can rely on. -->

# Specifications

Each specification records what the project has committed to and how someone can tell whether it meets that commitment.

## How to establish a requirement

1. Start with one concrete case. Who relies on the result? What request or event starts it? What should that person be able to observe afterward? Read the existing requirements that cover the case.
2. Trace each proposed obligation to a project decision, a requirement that entails it, or an external rule that applies. For an external rule, read the issuing body's text. Link the edition and passage, identify whom it governs and under what conditions, and explain why those conditions hold here. Distinguish what the source requires, what it permits, and what the project chooses. An example can illustrate an option. A recommendation becomes a project commitment when the project adopts it. [W3C Specification Guidelines, Good Practice 8](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#ref-define-practice)
3. If two outcomes still fit the wording, describe the smallest case in which someone can tell them apart. Apply the project's purpose and existing promises to both outcomes. Investigate any fact that would settle the choice. If the choice is yours to make, choose the outcome and explain why it serves the recipient. If the project permits either outcome, state the limits of that freedom. If a decision belongs to someone else, keep the open question with the task and identify who can settle it. [W3C Specification Guidelines, §2.4.2](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#option)

## Where and how to write the rule

Put the settled rule and its basis in the specification that governs the behavior. Write it once at the narrowest scope that covers every case it applies to, and link to it where other specifications depend on it. Keep instructions specific to the current task with that task.

Name the conditions and the observable result, including what someone can still rely on after a failure when that matters. Define terms whose meaning changes the answer. Keep implementation choices open when several approaches meet the requirement. When an existing promise changes, update its specification in the same change and explain the old result, the new result, and the reason. [NASA Systems Engineering Handbook, Appendix C.4](https://www.nasa.gov/reference/system-engineering-handbook-appendix/#hds-sidebar-nav-7)

## How to review a requirement

Give an independent reviewer the case, the specification revision, and its sources. Have them derive the result before seeing the author's answer. Change one relevant fact and derive the result again. Look for a case where the wording permits a result the project meant to exclude, or excludes one it meant to permit. For each finding, identify the facts, the deciding passages, and the outcomes they support. [W3C Specification Guidelines, Good Practice 12](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#write-assertion-gp)

Resolve each counterexample by checking the basis for the rule. After a revision, have an independent reviewer retry the disputed case and a nearby case whose result should stay the same. Record the basis for the decision, the cases checked, what the reviewer could conclude, and any question still open.
