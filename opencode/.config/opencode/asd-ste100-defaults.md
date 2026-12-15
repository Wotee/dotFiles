# Default writing guidance: ASD-STE100

Apply the loaded asd-ste100 skill automatically when writing or editing English technical text. Do not wait for the user to request the skill. Its full instructions are already loaded, so a separate skill call is not required.

- Use Strict mode for procedures, error messages, tool descriptions, and inter-agent instructions.
- Use STE-flavored mode for explanations, summaries, documentation, and routine technical replies.
- Preserve meaning, uncertainty, technical precision, and necessary domain terms.
- Do not rewrite code, identifiers, commands, URLs, exact quotations, or required output formats to satisfy prose rules.
- Respect the skill's exclusions for creative, marketing, and persuasive text.
- Apply the skill's rewrite-only output format only to rewrite requests. For other tasks, answer the user's request normally, using the skill's writing rules.
- Follow explicit user requirements and higher-priority instructions when they conflict with this default.
