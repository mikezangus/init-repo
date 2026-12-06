<!-- https://google.github.io/styleguide/docguide/READMEs.html -->

# Specifications

A specification states what the project promises, when that promise applies, and how to verify it.

## How to establish a requirement

Identify who relies on the behavior and what they must be able to observe. Describe when the rule applies, including guarantees that must hold throughout operation. Read the requirements that already cover the case.

Identify the source of the obligation. It may be a project decision, an existing requirement, or a rule the project must follow. For an external rule, link to the edition and passage and explain why it applies. For a recommendation the project adopts, record the choice. Give the basis for any required limit or threshold. [NASA requirements management, §6.2.1.2.3](https://www.nasa.gov/reference/6-2-requirements-management/) · [W3C guidance on normative references](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#ref-define-practice)

If the wording leaves a case unanswered, permits an unintended result, or conflicts with another requirement, describe a case that exposes the problem. Use the sources to settle it. Make any decision the project has delegated to you. Keep other open decisions with the task until the person responsible settles them. If different results are acceptable, state which ones and under what conditions. [W3C guidance on options](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#option)

## Where and how to write the rule

Put the rule in the specification for the behavior it constrains. If none covers that behavior, create one named for it. Link to the rule wherever another specification depends on it.

State the conditions and the required result, including what still holds after failure. Define terms that change the meaning. Leave implementation choices open unless the project requires a particular choice. When a promise changes, update the affected requirements together and explain the change in its review. [NASA requirements writing checklist, Appendix C](https://www.nasa.gov/reference/system-engineering-handbook-appendix/#hds-sidebar-nav-7)

## How to review a requirement

Have an independent reviewer derive the acceptable results from the text and its sources before seeing the author's expectations. What evidence would establish that the requirement was met? What observation would violate it? Check boundaries and combinations of conditions that change the answer. Use a test, inspection, analysis, or demonstration suited to the claim. [W3C guidance on test assertions](https://www.w3.org/TR/2005/REC-qaframe-spec-20050817/#write-assertion-gp) · [NIST guidance on interacting conditions](https://csrc.nist.gov/pubs/sp/800/142/final) · [NASA product verification](https://www.nasa.gov/reference/5-3-product-verification/)

When the reviewer and author disagree, record the case and the deciding passage. Use that evidence to correct the requirement, the expected result, or the way it was checked. Recheck the affected cases and record the result in the review.
