<!-- https://google.github.io/styleguide/docguide/READMEs.html -->

# Specifications

This directory holds the project's requirements. A person implementing a change and a person reviewing it should be able to tell which outcomes the project requires and which it permits. Record a requirement when a stakeholder need, an applicable rule, or a project decision establishes a behavior or property the system must have. [ISO/IEC/IEEE 29148:2018, scope](https://www.iso.org/standard/72089.html) · [NASA Systems Engineering Handbook, §4.2.1.2](https://www.nasa.gov/reference/4-2-technical-requirements-definition/#hds-sidebar-nav-3) · [W3C on specifying conformance](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#specifying-conformance)

## How to establish a requirement

State what the specification covers. Identify the boundary when it changes which products, users, or situations a requirement applies to. [W3C on defining scope](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#define-scope-principle)

When someone needs a document or other deliverable, state who will use it and what they must be able to do with it. Use an existing artifact when it meets that need. Require a separate one when the intended use or an adopted agreement calls for it. [ISO/IEC/IEEE 15289:2019 on combining or subdividing project information](https://www.iso.org/standard/74909.html) · [NASA on stakeholder use and expectations](https://www.nasa.gov/reference/4-1-stakeholder-expectations-definition/)

Identify whose need the requirement serves. Trace it to an existing requirement, an applicable external rule, or a decision by someone authorized to make it. If the sources disagree or leave it unclear which outcomes are acceptable, describe a case that distinguishes the possible readings. Ask the person responsible to settle any remaining disagreement or gap before writing the requirement. [NASA on requirement sources, concurrence, and changes, §6.2.1.2.3–4](https://www.nasa.gov/reference/6-2-requirements-management/#hds-sidebar-nav-4) · [Shull, Rus, and Basili on conflicting interpretations, tester procedure](https://www.cs.umd.edu/~basili/publications/journals/J79.pdf#page=5)

When using an existing test as a source, find out who chose its expected result and why. An agreed acceptance test can establish the required outcome. If the test merely records what the implementation returned, establish whether any part of that result must be preserved. [Bjarnason et al. on how teams choose expected results, §§5.1 and 5.2.4](https://mrksbrg.com/wp-content/uploads/preprints/2016_IST_TCsasReqts.pdf#page=9)

When replacing a workflow whose purpose is unclear from the records, walk through a real case with someone who does or relies on the work. Identify what they accomplish or catch along the way and which outcomes the replacement must preserve. [Sommerville et al. on observing how people check flight information, p. 4](https://archive.cs.st-andrews.ac.uk/STSE-Handbook/Papers/IntegratingEthnographyintotheRequirementsEngineeringProcess-Sommerville.pdf#page=4)

Give the basis for each claim where it is made. For an external rule, cite the issuing body's applicable edition and passage. Explain why it applies here. Preserve its conditions and exceptions, including whether the behavior is required, recommended, or optional. [W3C on citing specific provisions](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#ref-define-practice) · [W3C on degrees of obligation](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#req-opt-conf-principle)

If the project adopts a recommendation or promises more than the source requires, cite the project decision and give its reason. [NASA on requirement rationale](https://www.nasa.gov/reference/4-2-technical-requirements-definition/#hds-sidebar-nav-5)

For a claim that a practice improves an outcome, cite research or project measurements that assessed that outcome. Check whether the tasks and conditions apply here, whether the results support the claim, and whether other findings disagree. Narrow or omit a claim the evidence cannot support. [Dybå, Kitchenham, and Jørgensen on appraising evidence, Table 2](https://web-backend.simula.no/sites/default/files/publications/Dyba.2005.1.pdf#page=7)

## How to write a requirement

For a behavior, name what must act and state its required response. Include the triggering event or the state in which the rule applies when either changes the answer. Give independently verifiable obligations separate statements. [EARS requirements patterns](https://alistairmavin.com/ears/) · [INCOSE Guide to Writing Requirements, rule R18](https://www.incose.org/wp-content/uploads/legacy/working-groups/requirements-wg/guidetowritingrequirements/incose_rwg_gtwr_v4_summary_sheet.pdf#page=3)

State the rule once, in the specification for the behavior or property it governs. Link other specifications to that rule where they depend on it. [NASA on removing redundant requirements, §4.2.1.2.4](https://www.nasa.gov/reference/4-2-technical-requirements-definition/#hds-sidebar-nav-3) · [NASA on tracing related requirements, §6.2.1.2.3](https://www.nasa.gov/reference/6-2-requirements-management/#hds-sidebar-nav-4)

When an adopted document, schema, grammar, or set of test cases defines part of the contract, link to the applicable version and state what it decides. Put constraints in the definition that governs them. Use prose for required behavior it cannot express. When two sources cover the same case, identify which governs and correct any disagreement in the project's own material. [W3C on formal definitions](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#formal-language-gp) · [OpenAPI 3.1.2 on the authority of its prose](https://spec.openapis.org/oas/v3.1.2.html#schema) · [Unicode 17.0 on its required normalization tests](https://www.unicode.org/reports/tr44/tr44-36.html#NormalizationTest_txt)

When an example or explanation could be read as a requirement, say which details determine acceptance and which may vary. [W3C on distinguishing requirements from illustrations](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#norm-informative-gp)

Define terms that affect the result. Specify permitted outcomes, including what must hold after a failure where relevant. [W3C on terminology](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#define-terms-principle) · [W3C on permitted values](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#constraints-gp) · [W3C on error handling](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#error-handling-gp)

For a measurable property, state the conditions, what is measured, and the result the project commits to. If the commitment is to report a measurement, specify the report. Explain the basis for each numerical limit, including any threshold the result must meet. [SEI on refining quality scenarios, §3.8](https://www.sei.cmu.edu/documents/716/2003_005_001_14249.pdf#page=23) · [NASA requirements checklist, Appendix C.4](https://www.nasa.gov/reference/system-engineering-handbook-appendix/#hds-sidebar-nav-7)

Leave the choice of implementation open wherever several methods satisfy the requirement. If the project requires a particular method, give the reason. [NASA on design constraints](https://www.nasa.gov/reference/4-2-technical-requirements-definition/#hds-sidebar-nav-5)

If the specification already gives the correct result, fix the code to match it. When the project adopts a new or revised requirement, update the specification before implementing it or in the same change. [NASA on verifying implementation against requirements, §5.3](https://www.nasa.gov/reference/5-3-product-verification/) · [Google on updating documentation with code](https://google.github.io/styleguide/docguide/best_practices.html#update-docs-with-code)

## How to review a requirement

Have a reviewer read the requirement and its sources independently. Check that the cited passage or decision supports the whole claim, including its scope. [ISTQB on individual review, §3.2.2](https://istqb.org/wp-content/uploads/2024/11/ISTQB_CTFL_Syllabus_v4.0.1.pdf#page=35) · [W3C on the scope of a reference](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#ref-define-practice)

Derive a case and its acceptable results from the requirement or its source before comparing them with the implementation. Include a case that distinguishes the required behavior from a plausible wrong result. If several results are permitted, the check must accept each of them. [W3C on test assertions](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#write-assertion-gp) · [Shull, Rus, and Basili on alternative interpretations](https://www.cs.umd.edu/~basili/publications/journals/J79.pdf#page=5) · [W3C on permitted values](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#constraints-gp)

Check boundaries and interactions between conditions. Use a decision table when the acceptable result depends on a combination of conditions that prose leaves unclear. [ISTQB on boundary values and decision tables, §§4.2.2–3](https://istqb.org/wp-content/uploads/2024/11/ISTQB_CTFL_Syllabus_v4.0.1.pdf#page=40)

Identify how to verify the requirement by test, inspection, analysis, or demonstration. If the outcome depends on a capability outside the system, state that assumption and check it against the intended environment. [NASA on verification methods, §5.3.1.2](https://www.nasa.gov/reference/5-3-product-verification/#hds-sidebar-nav-6) · [Gunter et al. on environmental assumptions, §§3–4](https://egunter.cs.illinois.edu/papers/ICRE2000.pdf#page=3)

If reasonable readings produce incompatible results, record the case and what settles it. Correct the wording or expected result as warranted. When a requirement changes, review the affected requirements and checks, and record the outcome. [ISTQB on resolving review findings, §3.2.2](https://istqb.org/wp-content/uploads/2024/11/ISTQB_CTFL_Syllabus_v4.0.1.pdf#page=35) · [NASA on the impact and disposition of changes, §6.2.1.2.4–6](https://www.nasa.gov/reference/6-2-requirements-management/#hds-sidebar-nav-4)

## How to review the requirements together

Start from the approved needs in scope and find the requirements that cover each one. Walk through a representative task from the user's starting conditions to the result they need. For each promised outcome, locate the requirement that establishes it and identify what would show it was met. Where rules overlap, check that one implementation can satisfy them together. Take any uncovered need, conflicting outcome, or unresolved assumption that affects acceptance to the person responsible for that need. [NASA on operational scenarios and requirements validation, §4.2.1.2](https://www.nasa.gov/reference/4-2-technical-requirements-definition/#hds-sidebar-nav-3) · [INCOSE on completeness, consistency, and feasibility of a set, C10–C12](https://www.incose.org/wp-content/uploads/legacy/working-groups/requirements-wg/guidetowritingrequirements/incose_rwg_gtwr_v4_summary_sheet.pdf#page=2)
