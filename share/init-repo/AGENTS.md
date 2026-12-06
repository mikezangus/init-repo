<!-- https://agents.md/#why -->

# Repository instructions

Write setup and usage instructions in the project README. Use `AGENTS.md` to tell agents how to work in this repository. Put the remedy for a failed check in its error message. When readers need the same instructions, write them once and link to them. [Google guidance on duplicate documentation](https://google.github.io/styleguide/docguide/best_practices.html#duplication-is-evil)

Read the [specifications](specifications/) before changing behavior. If a case has no clear answer, use the [specification-writing rules](specifications/README.md#how-to-establish-a-requirement). Update the specification in the same change as the behavior.

Start a new README or `AGENTS.md` with an HTML comment linking to its writing guide.

If a configuration file accepts comments, start it with a link to the manual for the tool that reads it. For an environment file, cite the loader's rules for quotes and variable expansion. Use values safe to publish in a tracked example.
