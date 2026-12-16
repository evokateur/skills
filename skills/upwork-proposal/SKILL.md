---
name: upwork-proposal
description: >-
  Evaluate the user's fit for an Upwork job. Use when deciding whether to
  apply, identifying relevant experience, or planning what the freelancer
  should write for a cv-joint posting in the Obsidian vault.
---

# Upwork Proposal

The user is the freelancer considering the job and the developer whose
experience the knowledge base (KB) documents. Address them directly in
the assessment and proposal notes.

## Open the posting in Obsidian

Use the Obsidian connector for all vault reads and writes. The `cv-joint`
data directory is `areas/job-search/cv-joint/`. Resolve the supplied posting
URI relative to that directory. For example, `job-postings/<identifier>`
maps to `areas/job-search/cv-joint/job-postings/<identifier>/`. Preserve
any location segment in the URI, such as `applied/` or `archived/`.

1. Use `list_directory` on the posting directory.
2. Use `read_note` to read `job-posting.md` first. It is cv-joint's Markdown
   rendering of the structured record an agent extracted from the client's
   original posting. If it is missing, verify the directory and report the
   missing record before relying on other material.
3. Always check the directory listing for the original posting. Read likely
   notes and verify from their contents that they reproduce the client's
   posting for this job. The filename is arbitrary. If you cannot identify
   the original, proceed with `job-posting.md` alone.

If the connector is unavailable, report the access problem. Do not use
direct filesystem access or the cv-joint CLI as a fallback.

## Understand the job

When the original is available, read it in full and compare it with
`job-posting.md` before searching the KB. Look for omitted deliverables,
misread constraints, preferences treated as mandatory, and application
instructions or screening questions the analysis missed.

Give the client's words priority. Flag material differences in the assessment
and explain how they affect the recommendation or proposal.

## Find evidence

1. Read a base CV through Obsidian when available: the `curriculum-vitae.md`
   note of a CV under `areas/job-search/cv-joint/cvs/`. Ask which one if the
   conversation doesn't already name it, and use the same CV for tailoring.
2. Use the RAG tool to search the freelancer's KB even when the available
   background looks sufficient. Follow the [KB search guide](references/kb-search-guide.md).
3. Combine both sources. For each material requirement, identify what the
   freelancer personally did and the result where known. Keep relevant
   experience supplied in context even if the KB omits it. Flag conflicts
   between sources as questions, and keep disputed claims out of the
   proposal notes' recommended evidence and the tailored CV until resolved.

If there's no attributable background, describe what the job requires and
ask for a source of experience before judging fit.

## Assess fit

Lead with a recommendation to apply, clarify first, or pass. Explain what
drives it and what could change it. Prioritize the client's essential needs
over the number of matching keywords.

- Map each decisive requirement to **direct experience**, **transferable
  experience**, a **confirmed gap**, or **unknown**. For transferable work,
  explain both the overlap and what remains unproven. Cite the relevant
  source briefly, such as a project note, CV entry, or user statement.
- Ask focused questions when an answer could change the decision or
  support a material claim.
- Separate ability to deliver from whether the terms suit the freelancer.
  Compare the posting with known rates, availability, and preferences only
  where supplied. Flag unclear scope or budget assumptions.

For a fit check, stop here.

## Plan the proposal when requested

The freelancer writes the **cover letter**, their message to the client. Your
deliverable is **proposal notes** with a detailed writing assignment. Do not
write the cover letter, sample sentences, or fill-in-the-blank copy.

- Use the [proposal notes template](references/proposal-notes-template.md)
  and the Obsidian connector to create or update `proposal-notes.md` in
  the resolved posting directory. Update existing notes in place and
  preserve the user's edits. Leave the freelancer's `cover-letter.md` and
  cv-joint's posting records untouched.
- Follow the [cover letter guide](references/cover-letter-guide.md) to plan each
  paragraph's purpose, content, and supporting evidence. If the freelancer
  shares their own text, give specific feedback without rewriting it.
- For a tailored YAML CV, follow the [CV tailoring guide](references/yaml-cv-tailoring-guide.md).
