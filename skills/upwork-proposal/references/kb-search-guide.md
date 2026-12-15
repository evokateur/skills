# Searching the freelancer's knowledge base

## Get oriented before searching

Use `rag_list_documents` with `limit=100` and follow any `next_offset`.
Use the returned source paths and document IDs as a working project list.

- Read the profile in `developers/*.md` for the freelancer's specializations
  and employment history.
- `companies/*.md` describes roles, progression, and key projects at each
  employer.
- `projects/*.md` includes personal projects, work for employers, and
  open-source contributions. Scan the full listing for leads, including
  projects absent from company summaries.

## Build queries from the posting

Run two to four focused `rag_search_knowledge` queries to start.

1. Combine the core deliverable with its domain or constraints. For example,
   a posting for a bilingual annual report might suggest `annual report
   bilingual layout print production`.
2. Search separately for a decisive requirement that could get lost in
   the broader query, such as `accessible PDF tagging reading order`.
3. Follow leads from the user's context, such as a project name paired
   with the relevant task. Check for concrete responsibilities and outcomes.

## Check each promising result

A high relevance score alone says nothing about the freelancer's role,
proficiency, or results.

Read the project frontmatter and contribution details to establish context.

- `is_personal: true` identifies personal work. Check what the freelancer
  built and how it was used before claiming solo ownership or production use.
- For work with an `employer_id`, match it to `company_id` in the company
  note. Check the freelancer's role at the time and distinguish their
  contribution from the team's deliverable.
- `is_oss_contribution: true` identifies open-source contributions. Describe
  the contributed work without implying ownership of the whole project.

Missing employer information alone does not establish personal work.
Evaluate each example against the requirement. A personal project can
demonstrate a skill directly, while a requirement for paid experience
needs evidence of paid work.
