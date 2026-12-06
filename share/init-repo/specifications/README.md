<!-- https://google.github.io/styleguide/docguide/READMEs.html -->

# Specifications

This directory holds the project's requirements. Add a requirement when a stakeholder need, an applicable rule, or a project decision establishes a behavior or property the system must have. State when it must hold and how to verify it. [NASA Systems Engineering Handbook, §4.2.1.2](https://www.nasa.gov/reference/4-2-technical-requirements-definition/#hds-sidebar-nav-3)

## How to establish a requirement

Identify whose need the requirement serves. Trace it to an existing requirement, an applicable external rule, or a decision by someone authorized to make it. If the sources disagree or leave it unclear which outcomes are acceptable, describe a case that distinguishes the possible readings. Ask the person responsible to settle any remaining disagreement or gap before writing the requirement. [NASA on requirement sources, concurrence, and changes, §6.2.1.2.3–4](https://www.nasa.gov/reference/6-2-requirements-management/#hds-sidebar-nav-4) · [Shull, Rus, and Basili on conflicting interpretations, tester procedure](https://www.cs.umd.edu/~basili/publications/journals/J79.pdf#page=5)

Give the basis for each claim where it is made. For an external rule, cite the issuing body's applicable edition and passage. Explain why it applies here. Preserve its conditions and exceptions, including whether the behavior is required, recommended, or optional. [W3C on citing specific provisions](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#ref-define-practice) · [W3C on degrees of obligation](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#req-opt-conf-principle)

If the project adopts a recommendation or promises more than the source requires, cite the project decision and give its reason. [NASA on requirement rationale](https://www.nasa.gov/reference/4-2-technical-requirements-definition/#hds-sidebar-nav-5)

For a claim that a practice improves an outcome, cite research or project measurements that assessed that outcome. Check whether the tasks and conditions apply here, whether the results support the claim, and whether other findings disagree. Narrow or omit a claim the evidence cannot support. [Dybå, Kitchenham, and Jørgensen on appraising evidence, Table 2](https://web-backend.simula.no/sites/default/files/publications/Dyba.2005.1.pdf#page=7)

## How to write a requirement

State the rule once, in the specification for the behavior or property it governs. Link other specifications to that rule where they depend on it. [NASA on removing redundant requirements, §4.2.1.2.4](https://www.nasa.gov/reference/4-2-technical-requirements-definition/#hds-sidebar-nav-3) · [NASA on tracing related requirements, §6.2.1.2.3](https://www.nasa.gov/reference/6-2-requirements-management/#hds-sidebar-nav-4)

Define terms that affect the result. Specify permitted outcomes, including what must hold after a failure where relevant. [W3C on terminology](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#define-terms-principle) · [W3C on permitted values](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#constraints-gp) · [W3C on error handling](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#error-handling-gp)

Explain the basis for numerical limits. Leave the choice of implementation open wherever several methods satisfy the requirement. If the project requires a particular method, give the reason. [NASA requirements checklist, Appendix C.4](https://www.nasa.gov/reference/system-engineering-handbook-appendix/#hds-sidebar-nav-7) · [NASA on design constraints](https://www.nasa.gov/reference/4-2-technical-requirements-definition/#hds-sidebar-nav-5)

If the specification already gives the correct result, fix the code to match it. When the project adopts a new or revised requirement, update the specification before implementing it or in the same change. [NASA on verifying implementation against requirements, §5.3](https://www.nasa.gov/reference/5-3-product-verification/) · [Google on updating documentation with code](https://google.github.io/styleguide/docguide/best_practices.html#update-docs-with-code)

## How to review a requirement

Have a reviewer read the requirement and its sources independently. Check that the cited passage or decision supports the whole claim, including its scope. [ISTQB on individual review, §3.2.2](https://istqb.org/wp-content/uploads/2024/11/ISTQB_CTFL_Syllabus_v4.0.1.pdf#page=35) · [W3C on the scope of a reference](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#ref-define-practice)

Derive a case and its acceptable results from the wording. Check boundaries and combinations of conditions that change the answer. [W3C on test assertions](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#write-assertion-gp) · [Shull, Rus, and Basili on reviewing from a tester's perspective](https://www.cs.umd.edu/~basili/publications/journals/J79.pdf#page=5) · [ISTQB on combinations of conditions, §4.2.3](https://istqb.org/wp-content/uploads/2024/11/ISTQB_CTFL_Syllabus_v4.0.1.pdf#page=41)

Identify how to verify the requirement by test, inspection, analysis, or demonstration. [NASA on verification methods, §5.3.1.2](https://www.nasa.gov/reference/5-3-product-verification/#hds-sidebar-nav-6)

If reasonable readings produce incompatible results, record the case and what settles it. Correct the wording or expected result as warranted. When a requirement changes, review the affected requirements and checks, and record the outcome. [ISTQB on resolving review findings, §3.2.2](https://istqb.org/wp-content/uploads/2024/11/ISTQB_CTFL_Syllabus_v4.0.1.pdf#page=35) · [NASA on the impact and disposition of changes, §6.2.1.2.4–6](https://www.nasa.gov/reference/6-2-requirements-management/#hds-sidebar-nav-4)
